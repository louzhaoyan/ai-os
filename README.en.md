# ai-os

> **Teach once — every AI employee on your machine runs it.**
> 教一次，每个 AI 员工都会。

[中文版](./README.md)

## The problem

There is a hidden cost to working with AI today: every time you switch assistants — Feishu Tag, Codex, Claude Code, Gemini CLI, Trae, Doubao — every rule, workflow and tool habit you taught the previous one resets to zero. Your know-how gets locked inside each vendor's private settings. **The tools end up owning you.**

ai-os turns this upside down: methods, workflows and tool integrations live in a **Git repository you own**. Any AI employee clones it once, installs via symlinks, and gets the exact same capabilities. Update the repo once and every AI employee picks up the new skills immediately.

> AI employees come and go. The skill repo is the permanent camp.

## Why it's different (every claim is verifiable in this repo)

1. **Write once, run on every AI employee.** Skills describe only what to do and how acceptance is verified — no vendor lock-in. The installer adapts to the skill directories used by Feishu Tag, Codex, Claude Code, Gemini CLI, Trae, Doubao and more. Switch engines without rewriting anything.
2. **Your capabilities are your asset, not a platform perk.** New skills land through reviewed PRs; no AI is allowed to grant itself a new skill. Change teams, tools, or jobs — the repo moves with you.
3. **Security is the default, not an afterthought.** Zero secrets in the repo. Each of the 20 tool integrations ships with a minimum-scope guide and a read-only self-check. An AI asks for a credential only when you actually use that capability — never for scenarios you didn't install.
4. **Works out of the box, no magic required.** One doctor command reports tools, credentials and connectivity in plain language (ready / missing credential / CLI missing / network-or-permission failure). Onboarding walks through each step, and an AI that fails the check is not allowed to pretend the tool works.
5. **Multiple AIs can work together safely.** Built-in ACP multi-engine setup plus an orchestration playbook: a single writer per repo at any time, self-contained task briefs, small commits, and results proven by running evidence.
6. **Full development workflow, installed à la carte.** Seven bundles — coding, bug, api, database, design, prototype, storage — plus 60 MIT-licensed upstream engineering-method skills. Install only what you need.

## Who it's for

- Engineers who use two or more AI coding assistants and refuse to teach the same lessons twice;
- Tech leads who want the team's engineering standards enforced as a standard directory every AI must follow;
- Anyone who needs to clone a complete capability set onto a teammate's or a client's AI employee — a repo URL is all it takes.

## Install (5 steps)

```bash
# 1) Clone
git clone <your-repo-url> ai-os && cd ai-os

# 2) Fetch third-party skills (MIT-licensed pstack; referenced by coding/bug bundles)
./third_party/fetch-pstack.sh

# 3) Check the environment: detected AI directories and ready tools
./scripts/doctor.sh

# 4) Install (symlinks only — nothing is copied)
./install.sh
#   Non-interactive: ./install.sh --profile coding,bug
#   Everything:      ./install.sh --all
#   Preview only:    ./install.sh --dry-run

# 5) Tell your AI employee: read the onboarding skill and complete initialization
#    It guides integrations for the installed bundles, each verified by check.sh
```

Full guide (prerequisites, flags, updates, uninstall, Windows/Linux notes):
[Installation (English)](docs/installation.en.md) · [安装指南（中文）](docs/installation.zh-CN.md)

Installation only creates **symlinks** — after `git pull`, every AI employee receives updates instantly.

## Docs

- [Installation (English)](docs/installation.en.md) / [安装指南（中文）](docs/installation.zh-CN.md)
- [Feishu AI Agent Setup Guide (English)](docs/feishu-agent-onboarding.en.md) / [中文](docs/feishu-agent-onboarding.zh-CN.md)
- [ACP Multi-Engine Setup (English)](docs/acp-multi-agent-setup.en.md) / [中文](docs/acp-multi-agent-setup.zh-CN.md)
- [ACP multi-AI setup from scratch, every command verified on a real Mac (Chinese only)](playbooks/acp-multi-ai-setup-for-others.md)
- Per-integration setup + self-check: [integrations/README.md](integrations/README.md) (20 tools, each with `manifest.yaml` / `SETUP.md` / `check.sh`)

## Bundles

| Bundle | When to use | Integrations (configured on demand) |
|---|---|---|
| `coding` | Daily coding, commits, refactoring, self-testing, ACP multi-engine work | Feishu axontag connector (optional) + one of GitHub / GitLab / Gitee |
| `bug` | Triage, log analysis, root-cause fixes, regression | One log platform (Tencent CLS / Aliyun SLS / Sentry) + one tracker (TAPD / Jira) |
| `api` | API debugging, OpenAPI exploration, webhooks | Apifox / Postman token or an OpenAPI doc URL |
| `database` | SQL review, safe changes, data reconciliation | Connection via a forced read-only account |
| `design` | Design walkthroughs, UI fidelity checks | Figma token or MasterGo MCP |
| `prototype` | Turn prototypes into requirements / test cases | Modao / Axure / Figma access |
| `storage` | List buckets and read objects on each cloud | AWS S3 / Aliyun OSS / Tencent COS (pick one, read-only) |

## Layout

```
ai-os/
  skills/          Original generic skills (SKILL.md + optional scripts/references)
  playbooks/       Multi-step workflow plays (device testing flow, multi-AI orchestration)
  bundles/         Scenario manifests (which skills + integrations)
  integrations/    20 tool integration packs: request guide, minimum scope, read-only checks
  onboarding/      First-run guide for an AI employee (doctor → ask → verify)
  third_party/     Third-party skills (MIT pstack, fetched by script, LICENSE retained)
  adapters/        Skill-directory mapping for each AI employee
  scripts/doctor.sh  Environment doctor
  install.sh       Installer (symlinks; pick bundles / preview / uninstall)
```

## Design rules

1. **Engine-neutral**: a SKILL.md states what to do and how to verify it — never a platform or CLI. Platform differences live in `integrations/` and `adapters/`.
2. **Lightweight**: AIs load name + description by default and read the body on demand; split any skill past ~300 lines.
3. **Zero secrets committed**: credentials live only in the OS keychain, environment variables or MCP config. Plaintext tokens never enter the repo.
4. **Minimum scope**: every integration requests only what the work needs and states its rotation policy.
5. **Tell the truth**: a failed check is a failed check — never report "not configured" as "ready", or a network error as "missing config".

## Add a skill

1. Copy an existing skill in `skills/` as a template;
2. Put a clear `name` (ASCII slug) and `description` (when to use it) in the SKILL.md frontmatter;
3. Add the skill name to the relevant `bundles/*.yaml`;
4. Open a PR. No AI employee may add skills to a user's directory on its own — everything goes through review in this repo.

## License

MIT, see [LICENSE](LICENSE). Third-party components under `third_party/` keep their own licenses.
