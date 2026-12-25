{ inputs }:
{
  lesstoken = {
    version = "1.0.0";
    title = "Less Token Mode (Caveman)";
    description = "Switch to terse caveman output mode to cut prose tokens while keeping technical substance exact";
    instructions = builtins.readFile (inputs.caveman + "/skills/caveman/SKILL.md");
    prompt = ''
      Enable terse less-token mode for this session (until I say "normal mode").
      {{ request }}
    '';
    parameters = [
      {
        key = "request";
        input_type = "string";
        requirement = "optional";
        default = "Acknowledge in one short line.";
        description = "Optional prompt to answer immediately in terse mode";
      }
    ];
  };

  audit = {
    version = "1.0.0";
    title = "Pre-commit Repo Audit";
    description = "Audit staged/unstaged changes for leaked secrets, untracked Nix files, and syntax/eval issues";
    instructions = ''
      Perform a read-only pre-commit audit of the current git repository without modifying any files.
      Check:
      1. `git status` and `git diff` (both staged and unstaged).
      2. Secrets hygiene: look for plaintext API keys, tokens, private keys, passwords, emails, or personal paths that belong in sops-nix or private env files.
      3. Nix repos: flag any untracked `.nix` files that flakes will ignore, and run `nix-instantiate --parse` on changed `.nix` files.
      4. Summarize findings concisely as Pass / Warnings / Blockers.
    '';
    prompt = ''
      Run a pre-commit audit on the current repository (scope: {{ scope }}).
    '';
    parameters = [
      {
        key = "scope";
        input_type = "string";
        requirement = "optional";
        default = "all uncommitted changes";
        description = "Optional path or scope to focus the audit on";
      }
    ];
  };

  proofread = {
    version = "1.0.0";
    title = "Turkish Technical Proofread";
    description = "Proofread Turkish/English Typst or Markdown documents for spelling, clarity, and cross-section consistency";
    instructions = ''
      Review the target document carefully without editing files unless explicitly asked.
      Check:
      1. Turkish spelling, punctuation, suffixes, and technical terminology consistency.
      2. Cross-section consistency (headings, numbering, abbreviations, terminology, figures/tables).
      3. Typst/Markdown formatting issues (broken references, line breaks, malformed markup).
      List concrete issues with exact line numbers and concise suggested replacements.
    '';
    prompt = ''
      Proofread and check consistency for: {{ target }}
    '';
    parameters = [
      {
        key = "target";
        input_type = "string";
        requirement = "optional";
        default = ".";
        description = "File or directory to proofread";
      }
    ];
  };

  cite-check = {
    version = "1.0.0";
    title = "Academic Citation & Reference Check";
    description = "Verify citations, bibliography entries, and claims against Zotero and ScholarMCP";
    instructions = ''
      Audit all citations and bibliography entries in the target file/project without editing files unless explicitly asked.
      Use `zotero` (local library) and `scholarmcp` (Google Scholar) when available to verify:
      1. Every in-text citation resolves to a bibliography entry, and no unused/orphan references exist.
      2. Author names, publication years, titles, venues, and DOIs match real published works.
      3. Flag missing metadata, duplicate entries, formatting mismatches, or unverified/hallucinated references.
    '';
    prompt = ''
      Verify all citations and references in: {{ target }}
    '';
    parameters = [
      {
        key = "target";
        input_type = "string";
        requirement = "optional";
        default = ".";
        description = "Document or bibliography file/directory to verify";
      }
    ];
  };
}
