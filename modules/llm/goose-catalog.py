import concurrent.futures
import json
import os
import select
import shutil
import subprocess
import sys
import time
from pathlib import Path

import yaml

CACHE_TTL_SECS = 24 * 60 * 60
PROBE_TIMEOUT_SECS = 12

BUILTIN_ACP_AGENTS = {
    "claude-acp": {
        "command": "claude-agent-acp",
        "args": [],
        "env_remove": ["CLAUDECODE"],
    },
    "codex-acp": {
        "command": "codex-acp",
        "args": [],
        "env_remove": [],
    },
}


def xdg_config_home() -> Path:
    return Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")


def xdg_cache_home() -> Path:
    return Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")


def cache_path() -> Path:
    return xdg_cache_home() / "goose-launcher" / "catalog.json"


def deep_merge(base: dict, override: dict) -> dict:
    merged = dict(base)
    for key, value in override.items():
        if isinstance(value, dict) and isinstance(merged.get(key), dict):
            merged[key] = deep_merge(merged[key], value)
        else:
            merged[key] = value
    return merged


def load_goose_config() -> dict:
    goose_dir = xdg_config_home() / "goose"
    paths: list[Path] = []

    additional = os.environ.get("GOOSE_ADDITIONAL_CONFIG_FILES", "")
    if additional:
        for raw in additional.split(os.pathsep):
            if raw.strip():
                paths.append(Path(raw.strip()).expanduser())
    else:
        nix_cfg = goose_dir / "nix-config.yaml"
        if nix_cfg.is_file():
            paths.append(nix_cfg)

    user_cfg = goose_dir / "config.yaml"
    if user_cfg.is_file():
        paths.append(user_cfg)

    merged: dict = {}
    for path in paths:
        try:
            data = yaml.safe_load(path.read_text(encoding="utf-8"))
            if isinstance(data, dict):
                merged = deep_merge(merged, data)
        except Exception:
            continue
    return merged


def discover_acp_agents(cfg: dict) -> dict[str, dict]:
    agents: dict[str, dict] = {}
    providers_cfg = cfg.get("providers") or {}
    acp_cfg = cfg.get("acp_agents") or {}

    if isinstance(acp_cfg, dict):
        for name, entry in acp_cfg.items():
            if not isinstance(entry, dict):
                continue
            cmd = str(entry.get("command") or "").strip()
            if not cmd:
                continue
            p_entry = providers_cfg.get(name)
            if isinstance(p_entry, dict) and p_entry.get("enabled") is False:
                continue
            agents[name] = {
                "command": cmd,
                "args": [str(a) for a in (entry.get("args") or [])],
                "env_remove": [str(e) for e in (entry.get("env_remove") or [])],
            }

    if isinstance(providers_cfg, dict):
        for name, entry in providers_cfg.items():
            if name in agents or name not in BUILTIN_ACP_AGENTS:
                continue
            if isinstance(entry, dict) and entry.get("enabled") is False:
                continue
            agents[name] = dict(BUILTIN_ACP_AGENTS[name])

    return agents


def probe_acp_agent(name: str, spec: dict) -> dict:
    cmd = spec["command"]
    resolved = cmd if os.path.isabs(cmd) else shutil.which(cmd)
    if not resolved or not os.path.exists(resolved):
        return {"models": [{"id": "current", "name": "Current (agent default)"}], "efforts": []}

    env = os.environ.copy()
    for key in spec.get("env_remove", []):
        env.pop(key, None)

    proc = subprocess.Popen(
        [resolved, *spec.get("args", [])],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        bufsize=1,
        env=env,
    )

    def send(payload: dict) -> None:
        assert proc.stdin is not None
        proc.stdin.write(json.dumps(payload) + "\n")
        proc.stdin.flush()

    def read_response(target_id: int, deadline: float) -> dict | None:
        assert proc.stdout is not None
        while time.monotonic() < deadline:
            remaining = max(0.05, min(0.25, deadline - time.monotonic()))
            ready, _, _ = select.select([proc.stdout], [], [], remaining)
            if not ready:
                if proc.poll() is not None:
                    return None
                continue
            line = proc.stdout.readline()
            if not line:
                return None
            line = line.strip()
            if not line:
                continue
            try:
                msg = json.loads(line)
            except json.JSONDecodeError:
                continue
            if isinstance(msg, dict) and msg.get("id") == target_id:
                return msg
        return None

    models = [{"id": "current", "name": "Current (agent default)"}]
    efforts: list[dict] = []

    try:
        deadline = time.monotonic() + PROBE_TIMEOUT_SECS
        send(
            {
                "jsonrpc": "2.0",
                "id": 1,
                "method": "initialize",
                "params": {
                    "protocolVersion": 1,
                    "clientCapabilities": {},
                    "clientInfo": {"name": "goose-catalog", "version": "0.1"},
                },
            }
        )
        if read_response(1, deadline) is None:
            return {"models": models, "efforts": efforts}

        send(
            {
                "jsonrpc": "2.0",
                "id": 2,
                "method": "session/new",
                "params": {"cwd": os.getcwd(), "mcpServers": []},
            }
        )
        resp = read_response(2, deadline)
        result = (resp or {}).get("result") or {}
        config_options = result.get("configOptions") or []

        for opt in config_options:
            if not isinstance(opt, dict):
                continue
            category = opt.get("category")
            opt_id = opt.get("id")
            options = opt.get("options") or []
            if category == "model" or opt_id == "model":
                for item in options:
                    val = item.get("value")
                    if val and not any(m["id"] == val for m in models):
                        models.append({"id": val, "name": item.get("name") or val})
            elif category == "thought_level" or opt_id in ("thought_level", "effort"):
                for item in options:
                    val = item.get("value")
                    if val and not any(e["id"] == val for e in efforts):
                        efforts.append({"id": val, "name": item.get("name") or val})
    except Exception:
        pass
    finally:
        try:
            proc.terminate()
            proc.wait(timeout=1.5)
        except Exception:
            try:
                proc.kill()
            except Exception:
                pass

    return {"models": models, "efforts": efforts}


def load_cache() -> dict | None:
    path = cache_path()
    if not path.is_file():
        return None
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(data, dict) and isinstance(data.get("providers"), dict):
            return data
    except Exception:
        return None
    return None


def save_cache(data: dict) -> None:
    path = cache_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)


def refresh_catalog() -> dict:
    cfg = load_goose_config()
    agents = discover_acp_agents(cfg)
    providers: dict[str, dict] = {}

    if agents:
        with concurrent.futures.ThreadPoolExecutor(max_workers=len(agents)) as pool:
            futures = {
                pool.submit(probe_acp_agent, name, spec): name
                for name, spec in agents.items()
            }
            for fut in concurrent.futures.as_completed(futures):
                name = futures[fut]
                try:
                    providers[name] = fut.result()
                except Exception:
                    providers[name] = {
                        "models": [{"id": "current", "name": "Current (agent default)"}],
                        "efforts": [],
                    }

    ordered = {name: providers[name] for name in sorted(providers)}
    data = {"updated_at": int(time.time()), "providers": ordered}
    save_cache(data)
    return data


def get_catalog(allow_refresh: bool) -> dict:
    cached = load_cache()
    if cached is not None:
        age = time.time() - cached.get("updated_at", 0)
        if not allow_refresh or age < CACHE_TTL_SECS:
            return cached
    if allow_refresh:
        return refresh_catalog()
    return {"updated_at": 0, "providers": {}}


def print_items(items: list[dict], with_names: bool) -> None:
    for item in items:
        item_id = item.get("id", "")
        if not item_id:
            continue
        if with_names:
            name = item.get("name") or item_id
            print(f"{item_id}\t{name}")
        else:
            print(item_id)


def main() -> int:
    args = sys.argv[1:]
    with_names = "--with-names" in args
    no_refresh = "--no-refresh" in args
    pos = [a for a in args if not a.startswith("--")]

    if not pos:
        print(
            "Usage: goose-catalog <refresh|providers|models <provider>|efforts <provider>> [--with-names] [--no-refresh]",
            file=sys.stderr,
        )
        return 2

    cmd = pos[0]

    if cmd == "refresh":
        data = refresh_catalog()
        summary = ", ".join(
            f"{name} ({len(info['models'])} models, {len(info['efforts'])} efforts)"
            for name, info in data["providers"].items()
        )
        print(f"Refreshed {len(data['providers'])} providers: {summary}", file=sys.stderr)
        return 0

    if cmd == "providers":
        cfg = load_goose_config()
        agents = discover_acp_agents(cfg)
        for name in sorted(agents):
            print(name)
        return 0

    if cmd in ("models", "efforts"):
        if len(pos) < 2:
            return 2
        provider = pos[1]
        data = get_catalog(allow_refresh=not no_refresh)
        entry = data["providers"].get(provider)
        if entry is None and not no_refresh:
            data = refresh_catalog()
            entry = data["providers"].get(provider)
        if entry is None:
            return 0
        print_items(entry.get(cmd, []), with_names=with_names)
        return 0

    return 2


if __name__ == "__main__":
    raise SystemExit(main())
