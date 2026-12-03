# MCP server

Dynamic Task Router is host-neutral: Codex, Claude Code, or another MCP client
can lead and call the same local STDIO server.

Installing the npm package (`npm install -g dynamic-task-router`) provides the
server as the `dtr-mcp` command.

The server exposes only typed router tools: `dtr_health`, `dtr_models`,
`dtr_discover_models`, `dtr_update_models`, `dtr_start`, `dtr_doctor`, `dtr_usage`, `dtr_select`, `dtr_prepare`,
`dtr_run`, `dtr_dispatch`, `dtr_fanout`, `dtr_pipeline`, `dtr_status`,
`dtr_runs`, `dtr_abort`, and `dtr_outcome`. There is no shell passthrough, executable
override, environment-variable tool, or raw provider command.

## Codex lead

Add the server as an STDIO MCP server:

```sh
codex mcp add dynamic-task-router -- dtr-mcp
```

Codex desktop and the CLI share local MCP configuration. You can alternatively
add a STDIO command from the desktop app’s MCP Servers settings. Use tool
approval that prompts for writes: `dtr_pipeline` defaults to in-place write on the current checkout when `write: true`. Use `writeMode: "isolated"` for a temporary detached worktree or `branch: "<name>"` for a separate persistent branch worktree. See the [official Codex MCP guide](https://developers.openai.com/codex/mcp).

## Claude Code lead

```sh
claude mcp add -s user dynamic-task-router -- dtr-mcp
```

`-s user` makes DTR available in every project; without it, Claude Code adds
the server to the current project only.

Keep the DTR server local. It relies on each installed provider CLI’s existing
authentication and never receives or stores provider API keys.

MCP callers should use this progression: `dtr_start` once for the compact
contract when the caller lacks the DTR skill (installed skill hosts already
carry it); `dtr_doctor` when availability/auth needs checking; `dtr_prepare`
when the caller wants a route preview or an uncertain scope corrected. Then
`dtr_run` (or deliberately `dtr_dispatch` for long background work, `dtr_fanout`
for independent comparison, or a pipeline). After parent review, use
`dtr_outcome` to record whether the result was accepted, rejected, partial, or
escalated.

`dtr_dispatch` returns the run ID immediately and executes the single
read-only worker in the background; `dtr_status` polls it and `dtr_abort`
attempts to stop an in-flight run and is idempotent for unknown or finished
runs.

`dtr_run` and `dtr_dispatch` start a DTR conversation. After a successful run,
`dtr_status` returns a short `handoff` and `continueRunId`. Pass that ID as
`continueRunId` to either single-route tool for a follow-up. `dtr_runs` lists
recent run IDs and marks conversations that can be resumed. Continuity uses a
short DTR handoff and inherited file paths, not a provider-native session.

## Choosing the model yourself

`dtr_run`, `dtr_dispatch`, `dtr_prepare`, and `dtr_select` accept an optional
`model`: a model ID from `dtr_models` (for example `codex-terra`) or the
provider's own model name. DTR then uses that model instead of routing, so one
assistant can hand work to Codex, Antigravity, OpenCode or Ollama by name
without you opening each one. Safety rules still apply: if the model is not
allowed for the task, for example its role score is too low for a high-risk
task or it may not see private code, the call fails with the reason instead of
running a different model. `dtr_select` with `model` checks this without
running anything. The CLI equivalent is `dtr route --model <id>`.

`dtr_pipeline` takes `implementationModel` and `reviewModel` to choose the
model for each stage; the reviewer must come from a different model family.
A pipeline does not take a single `model`.

Single routes (`dtr_run`, `dtr_dispatch`) are read-only. For an implementation
task, their response includes a `note` saying so and pointing to
`dtr_pipeline` with `write: true`.

Assistants should call DTR through these MCP tools rather than running the
`dtr` CLI in their own shell. A sandboxed shell, such as Codex's, stops Claude
workers from running any command.

## Inputs

`dtr_prepare`, `dtr_run`, `dtr_fanout`, and `dtr_pipeline` accept an optional
`files` array of at most eight relative paths. It is a path list, never source
content. The schema validates the 100-word task limit and path boundary; the
application constructs the same compact task packet as the CLI and caps
returned results to 1,200 characters. `cwd` is the target repository for a
run; it is not an executable command. For single-route MCP conversations, DTR
persists up to 800 characters of a successful result as the follow-up handoff
in its private state directory. It does not persist the full prompt or result.
Other runs persist structured metadata (including write mode, branch, cwd, and
base HEAD) without a conversation handoff.
