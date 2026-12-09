# Feishu AI Agent Setup Guide

> Turn your Feishu AI agent from a chatbot into a development teammate in 3 minutes: it writes code, fights production fires, runs device regression, queries databases, and reviews design handoffs.

[中文版](./feishu-agent-onboarding.zh-CN.md)

---

## Why it's powerful

Most AI assistants stop at "ask a question, get an answer". With ai-os, your Feishu AI agent gets a full set of **reusable workflows**:

- **Skills are not prompts — they are executable SOPs.** Every skill ships with explicit steps, acceptance criteria, and bundled scripts, so the agent follows a process instead of improvising.
- **Seven scenario packs, installed on demand**: coding, bug maintenance, APIs, databases, design, prototyping, and object storage. Install only what you use; nothing bloats the agent's context.
- **It asks for credentials on first run.** The agent tells you exactly where to request credentials, which minimum scopes to select, how to store them safely, and verifies the connection immediately. Configure once, use forever.
- **One skill set for every AI agent.** Skills are decoupled from any specific model or vendor. The Feishu agent today, and Codex / Claude / Gemini on the command line tomorrow, read the same repository — one update upgrades everyone.
- **Secure by default.** Zero secrets in the repository, read-only scopes by default, credentials live only in your system keychain or official OAuth flows — never in chats or code.

### A day after installation

| You say in Feishu | What the agent does |
|---|---|
| "A user reports the app won't open, phone 138xxxx — take a look" | Resolves the phone number to a user ID, pulls log-platform records for the relevant time window, checks response codes request by request, and returns an evidence-based conclusion plus a ready-to-send user reply |
| "Open an MR for this fix" | Analyzes the blast radius, runs self-verification, writes a standards-compliant commit message, pushes and opens a merge request with the verification notes |
| "Regression this build using the device testing flow" | Runs readiness checks, installs the build, captures screenshots/recordings/device logs, aligns client and server logs, and issues a PASS / CONDITIONAL PASS / FAIL report |
| "Review this SQL before release" | Checks the affected scope first, enforces read-only verification, and blocks any UPDATE/DELETE without a WHERE clause |

---

## How it works (30 seconds)

```
The ai-os repository (maintained with git; one update reaches every agent)
   │  install.sh installs via symlinks — no copying
   ▼
The AI agent's own skills directory (Feishu / Codex / Claude / Gemini, …)
   │  The agent normally reads only each skill's name and description
   ▼
You give a task → the agent loads the relevant skill on demand → executes via tools
```

Credentials stay on your machine (system keychain / environment variables / official OAuth). The skill repository itself never contains a secret.

---

## Install in three steps

### 1. Clone the repository

```bash
git clone <repo-url> ai-os
cd ai-os
```

### 2. Find your Feishu agent's skills directory

Ask your AI agent directly in Feishu:

> What is the absolute path of your user skills directory?

Use the path it returns. It typically looks like `~/.doubao/agent_mode/workspace/.user_skills`, but **the path reported by your own agent is authoritative**.

### 3. Install the scenario packs you need

```bash
# Dry run first — prints what would happen, changes nothing
./install.sh --profile coding,bug --target "<skills-directory-from-step-2>" --dry-run

# Real install (add --create if the directory does not exist yet)
./install.sh --profile coding,bug --target "<skills-directory>" --create
```

Available packs: `coding`, `bug`, `api`, `database`, `design`, `prototype`. Use `--all` for everything, or run with no arguments for an interactive menu. Installs are recorded in `.ai-os-installed.json` inside the repository (git-ignored) for health checks and clean uninstallation.

---

## First launch: let the agent onboard itself

Tell your Feishu agent:

> Read the onboarding skill and set me up.

The agent will:

1. Run `./scripts/doctor.sh` to self-check which CLIs are installed and which credentials are missing;
2. Ask **only for the credentials required by the packs you installed** — when multiple platforms exist (e.g. Tencent CLS vs. Alibaba SLS vs. Sentry for logs), it asks which one you use instead of demanding all of them;
3. Provide the request URL, the **minimum scopes** (read-only by default), and the safe storage method;
4. Run the verification script the moment credentials are configured — it reports "activated" only on success and tells you honestly what failed otherwise.

You can also run the health check yourself any time:

```bash
./scripts/doctor.sh
```

Sample output:

```text
== Install records ==
  /Users/you/.doubao/agent_mode/workspace/.user_skills  (coding,bug, 2026-12-07 10:00:00 +0800)

== Integrations ==
  gitlab         ⏳ credential missing (see integrations/gitlab/SETUP.md)
  tencent-cls    ✅ ready (region=ap-beijing)
```

If you'd rather skip a tool, just say "later". The agent keeps it inactive and asks again only when a task actually needs it — **an inactive capability is never presented as available**.

---

## Providing credentials safely

The agent offers options in this order of preference:

1. **Official OAuth / MCP authorization** (preferred — no plaintext token ever appears);
2. **CLI login**, e.g. a cloud vendor CLI's `login` / `configure`, completed in your own terminal;
3. **System keychain or environment variables**, with ready-to-run commands you execute yourself;
4. **Pasting a token in chat** (last resort): rotate it in the admin console afterwards; the agent writes it only to the keychain, never to files, repositories, or memory.

---

## Verify it works

The skills directory should now contain symlinks such as `onboarding`. Then try a minimal task in Feishu:

> Use the git-commit skill to review my current changes and draft a commit message.

If the agent recognizes and applies the skill, the chain is working.

---

## Updating and uninstalling

```bash
git pull                    # skill update reaches every agent instantly (symlink install)
./install.sh --uninstall    # removes links from all recorded targets (or add --target <dir>)
```

---

## Private skills and company rules

The public ai-os repository stays engine-neutral and free of company internals. Keep private SOPs, internal domains, and business knowledge in a separate private directory, and install from that directory with the same `--target` mechanism — public and private content never mix.

---

## Security boundaries

- Read-only by default; any write action or production action requires your explicit approval;
- `.gitignore` excludes all credential files and the local install record — do not bypass it;
- Conclusions must be grounded in real logs, code, or tool output; without evidence, the agent says "not found within the current scope" — never a guess.
