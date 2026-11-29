# Evals and outcomes

Run the version-controlled routing fixtures without inference:

```sh
dtr evaluate
dtr stats
```

Fixtures assert routing properties such as local privacy handling, minimum
effort, independent review families, read-only constraints, tool access,
huge-context capability, private-code approval, and allowed provider/family
constraints. They do not invoke a model or depend on local CLI authentication.

Add a fixture whenever a policy change is proposed or a real task reveals a
misroute. Assert the necessary capability or safety property rather than a
particular model unless that exact choice is intentional; this lets model scores
evolve without turning the suite into an arbitrary model ranking.

Record a human review through `dtr outcome` after a run. After 20 reviewed
outcomes, stats may suggest inspecting routing priors. Outcomes never leave
the machine.

## Automatic outcomes

Most runs never get a recorded review, so DTR also infers weaker outcomes for
single routes from signals it already sees. `dtr update-models` blends them
into each model's role scores with these weights:

| Evidence | Score | Weight |
| --- | --- | --- |
| Outcome recorded with `dtr outcome` or by the benchmark | from the status | 1 |
| A similar task re-dispatched within 30 minutes to a stronger tier or an explicitly chosen different model | 0 (escalated) | 0.75 |
| Output that ignored the STATUS / PATHS / CHECK / RISK handoff | 0.5 | 0.5 |
| `STATUS: done`, contract followed, and nobody retried it within 30 minutes | 1 | 0.25 |

A recorded outcome always replaces the automatic one for that run. A
conversation follow-up is not treated as an escalation. To recognise a retry
without storing task text, each run record keeps a MinHash fingerprint of the
task's words; similar tasks share most of its 32 values.

## Benchmark

`dtr benchmark` measures whether routing pays off. It runs each case in
`evals/benchmark/` twice as a normal read-only route, once with DTR's own
model choice and once pinned to a baseline (by default the strongest enabled
model), then reports pass rate, cost and duration for each:

```sh
dtr benchmark --dry-run                       # which model each case would use; runs nothing
dtr benchmark                                 # every case, routed vs baseline
dtr benchmark --cases sql-injection,default-port --models codex-terra
```

Each case is a small fixture repository with a planted bug or a lookup with
one right answer, plus regular expressions the answer must match. Cases run
one at a time against a fresh copy under the system temporary directory.
Every scored run also records a `benchmark` outcome, so benchmarking feeds
the same grades as real use. Costs come from provider-reported usage when
available, otherwise from token counts and catalogue prices; runs with
neither are reported as unknown rather than guessed.

The benchmark invokes real models and spends real quota. Ten cases with two
strategies is twenty routes.

For free testing, `dtr benchmark --free` runs every case on each enabled,
available model that costs nothing: OpenCode free models, OpenRouter free
models once `OPENROUTER_API_KEY` is set, and an enabled local Ollama model.
There is no paid baseline in this mode, only each free model's pass rate, and
the results grade those models like any other benchmark. Free providers limit
how many requests you can make, so a full run can stop partway; repeat it later
or use `--cases`.

A pinned model that routing would never pick for a case is reported as
skipped and left out of its pass rate. For example, a high-risk case needs a
role score of at least 8, and newly added free models start with neutral
scores.

Small models often answer the same case differently from one run to the next,
so a single run is a noisy measure. `--repeat <n>` runs each case n times per
strategy (up to 20) and adds a pass count per case; each run is graded like any
other. It multiplies quota use, so it suits `--free` best. `--json` includes
each run's answer, so a failure can be read rather than guessed at. Answers
appear only in the report, never in run records.

Each summary also reports context: tokens the workers used against an estimate
of what the calling chat handled (the dispatched packet plus the returned
handoff), and the share kept out of the calling chat. It counts only runs whose
worker reported token use.
