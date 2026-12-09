# Installation Guide (zero to working)

[中文版](./installation.zh-CN.md)

This repository is an engine-neutral capability pack for AI employees. Installation works by **symlinking** skill folders from the repo into the skill directories each AI employee reads, then configuring only the tool integrations your work scenarios need.

## 1. Prerequisites

- macOS (scripts verified on the system bash 3.2; Linux works the same way; on Windows use WSL2);
- `git`, `python3` (used for the install record), `curl`;
- at least one AI employee installed, with its skill directory. The installer auto-detects:

| AI employee | Skill directory |
|---|---|
| Generic / Feishu Tag | `~/.agents/skills` |
| Codex | `~/.codex/skills` |
| Claude Code | `~/.claude/skills` |
| Gemini CLI | `~/.gemini/skills` |
| Trae | `~/.trae/skills` |

If a directory does not exist, pass `--create` to create it, or use `--target <dir>` to specify one manually.

## 2. Install steps

```bash
# ① Clone
git clone <your-repo-url> ai-os
cd ai-os

# ② Fetch third-party skills (MIT-licensed pstack; referenced by the coding and bug bundles)
./third_party/fetch-pstack.sh

# ③ Environment check: detected AI directories, base tools and integration status
./scripts/doctor.sh

# ④ Install (symlinks only — files are never copied)
./install.sh                # interactive: pick bundles, install into every detected directory
```

Non-interactive and common flags:

```bash
./install.sh --profile coding,bug        # choose bundles
./install.sh --all                       # install all seven bundles
./install.sh --target ~/.codex/skills    # install only into a directory (repeatable)
./install.sh --create                    # create the target directory if missing
./install.sh --dry-run                   # print actions without changing anything
```

Bundles: `coding`, `bug`, `api`, `database`, `design`, `prototype`, `storage`.

## 3. First-time initialization

After installation, tell your AI employee:

> Read the onboarding skill and complete initialization.

It will: run the environment check → list the integrations required by the bundles **you actually installed** → guide configuration one by one → verify with the self-check scripts. Bundles you did not install trigger no credential requests.

## 4. Configure tool integrations (as needed)

Each integration under `integrations/<name>/` contains:

- `SETUP.md`: where to request access, minimum scopes, storage commands;
- `manifest.yaml`: credential list (environment variables map 1:1 to macOS Keychain services);
- `check.sh`: read-only self-check.

Credentials are stored, in order of preference: CLI login → macOS Keychain → environment variables. The documentation, manifest and self-check use the **same Keychain service name**, so anything configured per SETUP is found by the check. Example:

```bash
security add-generic-password -a "$USER" -s ai-os.github-token -w
./integrations/github/check.sh
```

Exit codes: `0` ready; `2` missing/invalid credential or read-only policy violated; `3` CLI missing (safe to skip); `4` network or permission failure (**do not** mistake this for "not configured").

Tools without a personal API (Modao, Axure) work via share links + browser and need no credentials.

## 5. Update and uninstall

```bash
git pull                    # symlinks pick up changes immediately; re-run fetch for third-party updates
./third_party/fetch-pstack.sh

./install.sh --uninstall    # remove symlinks this repo created, based on the install record
```

## 6. Troubleshooting

- **Installer says some skills are missing**: run step ② first, then install again.
- **Check exits 4 (detection failed)**: usually network, IP allowlist or account permissions — distinct from "no credential".
- **Adding another AI employee**: ensure its skill directory exists, then run `./install.sh --target <dir>` again.
- **ACP multi-engine (Claude Code / Codex / Trae / Kiro / Doubao CLI)**: see [acp-multi-agent-setup.en.md](./acp-multi-agent-setup.en.md).
