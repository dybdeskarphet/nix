import json
import os
import signal
import subprocess
import sys
import tempfile
import threading
import time

FRAMES = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
COLOR_DIM = "\033[2m"
COLOR_RESET = "\033[0m"
HIDE_CURSOR = "\033[?25l"
SHOW_CURSOR = "\033[?25h"
CLEAR_LINE = "\r\033[K"

DENY_SETTINGS = json.dumps(
    {"permissions": {"deny": ["command(*)", "read_file(*)", "write_file(*)"]}}
)
JSON_SCHEMA = json.dumps(
    {
        "type": "object",
        "properties": {"command": {"type": "string"}},
        "required": ["command"],
    }
)
SAFE_STEP_TYPES = {
    "user_input",
    "agent_response",
    "finish",
    "thinking",
    "thought",
    "reasoning",
}


def get_primary_color() -> str:
    raw = os.environ.get("AGY_HOW_COLOR", "").strip()
    if raw:
        return f"\033[38;2;{raw}m"
    return "\033[36m"


def main() -> int:
    if len(sys.argv) < 3:
        sys.stderr.write("Usage: agy-how <low|medium|high> <query>\n")
        return 1

    effort = sys.argv[1]
    query = sys.argv[2]
    model = f"gemini-helium-{effort}"
    color_primary = get_primary_color()
    prompt = (
        "Provide a single raw Fish shell command for Linux/NixOS that does the "
        "following. Do not call any tools, run any commands, or read any files. "
        "No markdown, no backticks, no explanation. Put the command in the "
        f"`command` field of the JSON response: {query}"
    )

    cmd = [
        "agy",
        "--model",
        model,
        "--effort",
        effort,
        "--disable-slash-commands",
        "--print-timeout",
        "30s",
        "--settings",
        DENY_SETTINGS,
        "--json-schema",
        JSON_SCHEMA,
        "--output-format",
        "stream-json",
        "-p",
        prompt,
    ]

    is_tty = sys.stderr.isatty()
    start = time.monotonic()
    stop_event = threading.Event()
    state_lock = threading.Lock()
    state = {"label": "starting…"}

    def set_label(label: str) -> None:
        with state_lock:
            state["label"] = label

    def spin() -> None:
        if not is_tty:
            return
        idx = 0
        sys.stderr.write(HIDE_CURSOR)
        sys.stderr.flush()
        while not stop_event.is_set():
            with state_lock:
                label = state["label"]
            elapsed = time.monotonic() - start
            frame = FRAMES[idx % len(FRAMES)]
            sys.stderr.write(
                f"{CLEAR_LINE}{color_primary}{frame}{COLOR_RESET} "
                f"{label} {COLOR_DIM}{elapsed:.1f}s ({effort}){COLOR_RESET}"
            )
            sys.stderr.flush()
            idx += 1
            stop_event.wait(0.08)

    spinner = threading.Thread(target=spin, daemon=True)
    spinner.start()

    interrupted = False
    tool_attempt = None
    response = ""
    structured_cmd = ""
    deltas: list[str] = []
    result_status = None
    result_error = None
    stderr_text = ""
    returncode = 1
    init_tools: set[str] = set()

    with tempfile.TemporaryDirectory() as tmpdir:
        proc = subprocess.Popen(
            cmd,
            cwd=tmpdir,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            bufsize=1,
        )

        def handle_sigint(_sig, _frame) -> None:
            nonlocal interrupted
            interrupted = True
            proc.terminate()

        old_sigint = signal.signal(signal.SIGINT, handle_sigint)

        try:
            assert proc.stdout is not None
            for raw_line in proc.stdout:
                line = raw_line.strip()
                if not line:
                    continue
                try:
                    evt = json.loads(line)
                except json.JSONDecodeError:
                    continue

                kind = evt.get("event")
                if kind == "init":
                    init_tools = set((evt.get("init") or {}).get("tools") or [])
                    set_label("thinking…")
                elif kind == "step_update":
                    su = evt.get("step_update") or {}
                    step_type = su.get("step_type") or ""
                    step_state = su.get("state") or ""
                    delta = su.get("text_delta")
                    if step_type == "agent_response":
                        if delta:
                            deltas.append(delta)
                            set_label("generating…")
                        elif step_state == "ACTIVE":
                            set_label("thinking…")
                    elif step_type and step_type not in SAFE_STEP_TYPES:
                        lower = step_type.lower()
                        if (
                            step_type in init_tools
                            or "tool" in lower
                            or "function" in lower
                        ):
                            tool_attempt = step_type
                            proc.terminate()
                            break
                        set_label(f"{step_type.replace('_', ' ')}…")
                elif kind == "result":
                    res = evt.get("result") or {}
                    result_status = res.get("status")
                    result_error = res.get("error")
                    resp = res.get("response")
                    if isinstance(resp, str):
                        response = resp
                    so = res.get("structured_output")
                    if isinstance(so, dict) and isinstance(so.get("command"), str):
                        structured_cmd = so["command"]

            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()
        except KeyboardInterrupt:
            interrupted = True
            proc.terminate()
            try:
                proc.wait(timeout=2)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
        finally:
            signal.signal(signal.SIGINT, old_sigint)
            stop_event.set()
            spinner.join(timeout=1)
            if is_tty:
                sys.stderr.write(f"{CLEAR_LINE}{SHOW_CURSOR}")
                sys.stderr.flush()

        returncode = proc.returncode
        if proc.stderr:
            stderr_text = proc.stderr.read().strip()

    if interrupted or returncode == -signal.SIGINT:
        return 130

    if tool_attempt:
        sys.stderr.write(f"how: model attempted tool call ({tool_attempt})\n")
        return 1

    final_text = (structured_cmd or response or "".join(deltas)).strip()
    if returncode != 0 or (result_status and result_status != "SUCCESS"):
        err_msg = result_error or stderr_text
        if err_msg:
            sys.stderr.write(f"how: {err_msg}\n")
        else:
            sys.stderr.write(f"how: agy failed ({result_status or returncode})\n")
        return 1

    if not final_text:
        sys.stderr.write("how: empty response from agy\n")
        return 1

    sys.stdout.write(final_text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
