# Frequently asked questions

## How do I make Claude Code use cheaper models for simple tasks?

Install Dynamic Task Router (DTR) and register it as an MCP server:

```bash
npm install -g dynamic-task-router
claude mcp add -s user dynamic-task-router -- dtr-mcp
```

When Claude Code delegates a task through DTR, DTR works out the task's role,
difficulty and risk, and sends it to the cheapest model and reasoning effort
that can handle it safely. A lookup such as "which function formats currency"
goes to a fast model like Claude Haiku at low effort; a security review gets a
stronger model at high effort. See the [example in the README](../README.md#example).

## Can Claude Code subagents run on a cheaper model?

Yes. A subagent can be pinned to one model, but that choice is made in advance
for every task the subagent gets. DTR chooses per task instead: routine work
goes to a cheap model, and risky or difficult work is never routed below the
tier it needs. DTR can also use models from other providers, such as Codex or
a local Ollama model.

## How do I stop subagents filling my context window?

Delegate through DTR. The worker reads the files itself and returns a short
structured handoff (STATUS, PATHS, CHECK, RISK; at most 1,200 characters)
instead of its whole transcript. In benchmark runs, 81–91% of the tokens stayed
out of the calling chat.

## Can Codex hand tasks to Claude, or Claude Code hand tasks to Codex?

Yes. DTR runs each task through whichever signed-in CLI hosts the chosen model:
Claude Code, Codex, Google Antigravity or OpenCode. Register DTR in Codex with
`codex mcp add dynamic-task-router -- dtr-mcp`, and Codex can route a task to a
Claude model, and the other way round. To restrict a task to particular
providers, pass `allowedProviders`.

## Can I choose which model DTR uses?

Yes. DTR picks the model by default, but you can name one: pass `model` to
`dtr_run` or `dtr_dispatch` (for example `codex-terra` or `sonnet`), use
`implementationModel` and `reviewModel` in a pipeline, or run
`dtr route --model <id>` on the command line. In the terminal UI, `/model`
sets it for the session and `/route --model <id>` for one task. A chosen model
still has to pass the same safety rules; if it cannot handle the task, DTR
says why rather than using another model. An unknown name gets suggestions,
such as `claude-haiku` for `hiaku`. `dtr models` lists every model ID.

## Can I use free or local models for coding tasks?

Yes. DTR can route to OpenCode's free models, OpenRouter's free models (with an
`OPENROUTER_API_KEY`), and local models through Ollama. New free models are
added automatically as provisional profiles by `dtr update-models`. A new model
starts with neutral scores, so it is not given high-risk work until its scores
are proven. To compare free models on real coding tasks at no cost, run
`dtr benchmark --free`. See [free cloud options](free-cloud.md).

## Does it need API keys?

Not for Claude Code, Codex, Antigravity or OpenCode: DTR uses the CLIs you are
already signed in to. Only the optional OpenRouter and Featherless routes need
an API key in your environment. DTR never stores keys and never reads `.env`
files.

## Will it change my code?

Not unless you ask it to. Every route runs read-only by default. If a provider
CLI lacks a safety flag DTR relies on, DTR refuses to run it rather than assume
it is safe. Writes happen only in the `implement-review` pipeline with
`write: true`, can be limited to the paths you list, and can run in an isolated
git worktree. See [write modes and worktrees](worktrees.md).

## How much does it save?

It depends on your models and tasks, so DTR includes a benchmark to measure it
on your own setup. In a small initial benchmark (3 cases, one run each),
routed tasks matched always using the strongest model on 3 of 3 cases, at about
80% lower cost. Run `dtr benchmark --dry-run` to see which model each case
would use, and see [benchmark](evals.md#benchmark).

## Which assistants does it work with?

Any client that supports local (STDIO) MCP servers, including Claude Code and
Codex. It also has a command-line interface (`dtr route`) and an interactive
terminal UI (`dtr`). See [MCP server](mcp.md).

## How is it different from an API model router?

API routers choose a model for a single prompt sent to an API. DTR delegates
whole coding tasks to the coding assistants you are signed in to, read-only,
returns a compact handoff, and grades each model from real outcomes over time.

## Is it free?

Yes, including at work, under the PolyForm Shield License 1.0.0. The one
restriction is that it may not be used to build a product that competes with
DTR. See the [license](../LICENSE).
