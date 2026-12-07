# Set Up Multi-Agent ACP Coding Engines

> How to connect multiple coding engines — Claude Code, Codex, Trae, Kiro (CodeM), Doubao CLI — through the Feishu axontag connector, so a Feishu AI agent can dispatch tasks to different engines on your machine.

[中文版](./acp-multi-agent-setup.zh-CN.md) · Connector install and day-to-day troubleshooting: [../integrations/acp-axontag/SETUP.md](../integrations/acp-axontag/SETUP.md)

---

## Architecture: one connector, many engines

```
Cloud AI agent in Feishu (orchestrator)
        │  ACP (Agent Client Protocol) persistent connection
        ▼
axontag connector on your machine (launchd service, single dispatch entry)
        │
        ├── Claude Code (adapter bundled; engine installed & logged in by you)
        ├── Codex (global npm install)
        ├── Trae CLI
        ├── Kiro / CodeM seat
        └── Doubao CLI (auto-detected and bridged after install)
```

The connector only handles the channel and dispatch. **Each engine is independent software logged in with your own account.** When an engine's login expires, fix it in that engine's client — restarting the connector will not help.

> This guide is verified on macOS. For Windows / Linux, follow the official installers and axontag documentation.

---

## Step 0 · Prerequisites

- axontag installed and authenticated (see the [connector setup guide](../integrations/acp-axontag/SETUP.md));
- a recent Node.js (the Claude Code adapter needs Node/npm; the detect command reports the exact requirement);
- accounts and quota for each engine you plan to use.

## Step 1 · Install the connector and confirm it is online

```bash
curl -fsSL https://ai.feishu.cn/client/install/axontag.sh | bash
axontag auth login        # browser authorization
axontag install           # install as a system service (auto-start, auto-restart)
axontag start
axontag status            # expect "running" and "persistent connection: online"
```

## Step 2 · Install coding engines (only what you need)

| Engine | Install | Required afterwards |
|---|---|---|
| **Claude Code** | `curl -fsSL https://claude.ai/install.sh \| bash` (default: `~/.local/bin/claude`) | Run `claude` once to log in |
| **Codex** | `npm install -g @openai/codex@latest` | Run `codex` once to log in / initialize |
| **Trae CLI** | Install per Trae official instructions | Run the CLI once to confirm the login is valid |
| **Kiro / CodeM** | Install the CLI per Kiro (or CodeM seat) instructions | Confirm the default model seat works |
| **Doubao CLI** | Install per Doubao official instructions | Run `axontag restart`; the connector auto-detects and bridges it — no manual config |

Notes:

- If Claude Code is installed to a non-default path, add `export CLAUDE_CODE_EXECUTABLE=/actual/path/claude` to your shell profile;
- Multiple engines can coexist. Pick by task; you do not have to use all of them.

## Step 3 · Verify with the official detect command

```bash
axontag local-agent detect
```

It reports the Node.js version, Claude adapter version, whether Claude Code is ready, and model detection for Codex / Trae CLI / Kiro. Healthy output shows each engine available with selectable models. If it ends with "items to fix", apply the suggested commands and run detect again.

Typical healthy output:

```text
  Node.js: v24
  claude adapter: 0.100.0
  traecli models: 1 available, current default
  kiro models: 1 available, current default
```

## Step 4 · Use it from Feishu

1. In your Feishu AI agent's "Add local agent" entry, select a detected engine;
2. Start a new session with a **minimal test task**, e.g. ask it to run `date && echo OK`;
3. Getting real local output back means the full chain (cloud AI → connector → engine) works. Only then send real development tasks.

For orchestration rules across engines (single writer, self-contained task briefs, small commits, parallel boundaries, handoff notes, mandatory verification), see [../playbooks/multi-agent-orchestration.md](../playbooks/multi-agent-orchestration.md).

---

## Troubleshooting (use detect output as the source of truth)

| detect output | Cause | Fix |
|---|---|---|
| `Claude Code: not installed` | Engine binary missing | `curl -fsSL https://claude.ai/install.sh \| bash`, then run `claude` to log in |
| Codex: `Missing optional dependency @openai/codex-darwin-arm64` | Incomplete global Codex install / missing arch package | `npm install -g @openai/codex@latest`, then detect again |
| traecli / kiro model detection failed | Engine logged out or seat invalid | Run the corresponding CLI to re-login / check the seat |
| Adapter version error | axontag outdated | `axontag update`, then detect again |
| Engine selectable but tasks fail with 401/403 | That engine's login expired | Re-login in the engine client (leave the connector alone) |
| Task fails mid-run with "client restarted" | Connector auto-updated / crashed and was relaunched | Wait ~30s and resend; `axontag restart` if it repeats |

## Maintenance commands

```bash
axontag status             # service and connection status
axontag local-agent detect # engine environment check
axontag logs               # persistent connection logs
axontag update             # update connector (briefly interrupts tasks)
axontag prevent-sleep on   # block idle sleep during long tasks
```

## Security

- Engines run under your own accounts and permissions; comply with each platform's terms;
- Never paste secrets into task briefs, commit messages, or logs;
- The connector runs locally under your user — lock the screen when away.
