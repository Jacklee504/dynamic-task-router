#!/bin/sh
# Assembles the MkDocs source in site-src/ from the repository's Markdown, so the site and the
# GitHub view share one copy of every page. The README becomes the home page; links between the
# README, docs/ and LICENSE are rewritten to their place in the site. Search titles and
# descriptions are added here as front matter, so GitHub shows the pages without them.
set -eu
cd "$(dirname "$0")/../.."
mkdir -p site-src
cp -R docs/. site-src/
for page in site-src/*.md; do
  sed -e 's#](\.\./README\.md#](index.md#g' -e 's#](\.\./LICENSE)#](license.md)#g' "$page" > "$page.tmp" && mv "$page.tmp" "$page"
done
cp -R core site-src/core

# describe <page> <description>: prepend a search description to a docs page.
describe() {
  { printf -- '---\ndescription: "%s"\n---\n\n' "$2"; cat "site-src/$1"; } > "site-src/$1.tmp" && mv "site-src/$1.tmp" "site-src/$1"
}
describe faq.md "Answers to common questions: making Claude Code use cheaper models for simple tasks, running subagents on cheaper models, keeping subagents out of your context, and using free or local models."
describe mcp.md "Set up Dynamic Task Router as an MCP server for Claude Code, Codex, or any MCP client, and the 17 tools it provides for routing coding tasks."
describe routing.md "How Dynamic Task Router chooses a model and reasoning effort for each coding task, and how fan-out gets second opinions from independent model families."
describe providers.md "The coding assistants and model APIs Dynamic Task Router can route to: Claude Code, Codex, Google Antigravity, OpenCode, OpenRouter, Featherless, and Ollama."
describe evals.md "Measure whether routing pays off: Dynamic Task Router's benchmark compares routed tasks with the strongest model on pass rate, cost, and context use, including a free-models-only mode."
describe free-cloud.md "Use free cloud models from OpenCode and OpenRouter, and local Ollama models, for coding tasks with Dynamic Task Router."
describe worktrees.md "How Dynamic Task Router keeps routes read-only and runs scoped writes in place or in isolated git worktrees."
describe tui.md "Dynamic Task Router's interactive terminal UI for routing tasks and watching runs."
describe cost-routing.md "How Dynamic Task Router weighs cost when choosing a model, without relaxing safety or capability requirements."
describe privacy.md "What Dynamic Task Router sends to which provider, how private code is handled, and what it stores locally."

# The home page gets a search title and description.
{
  printf -- '---\n'
  printf 'title: "Route coding tasks to the cheapest safe model"\n'
  printf 'description: "Dynamic Task Router sends each coding task from Claude Code, Codex, or any MCP client to the cheapest model that can handle it safely, and returns a short handoff instead of a transcript."\n'
  printf -- '---\n\n'
  sed -e 's#](docs/#](#g' -e 's#](LICENSE)#](license.md)#g' README.md
} > site-src/index.md
cp LICENSE site-src/license.md
cp llms.txt site-src/llms.txt
cp -R assets site-src/assets
