---
name: scout
description: "Teaches the protocol for dispatching a sandboxed web-research scout in the scout box (scout-box/, scout/, or $SCOUT_DIR) — writing a self-contained research brief and running the box's own launcher directly with normal Bash/Write tools, no glue script. Use when a question needs multi-source web research with a cited report as the deliverable, especially where the target content is untrusted and filesystem isolation matters."
when_to_use: "Before commissioning web research where a cited report should come back as a file, or where the research target is untrusted enough that the researcher should not be able to read the project filesystem at all."
argument-hint: "[effort] <brief-filepath|question text>"
---

# Scout — sandboxed web research

Dispatch a real Claude Code session in the box subfolder (its own repo, locked down: no filesystem reads outside the box, no Bash/Grep/Glob, WebSearch/WebFetch only). It reads a research brief, searches and fetches, writes a cited report to a file, replies "done". There is no dispatch script — you run the box's launcher directly with Bash, and write the brief with Write. Deep detail (the containment model, the settings) lives in the box's own `README.md`; this is what you need at point of use.

## When to reach for it (and when not)

Reach for scout when the deliverable is a **cited, multi-source report** and you want it as a file rather than inline chat, or the topic touches content you don't want a filesystem-capable agent reading (prompt-injection containment — scout has no Read outside the box, so an injected page has nothing to exfiltrate).

Do NOT reach for it for: a single quick fact (use WebSearch/WebFetch inline — cheaper, no box round-trip); research that needs local project context (scout cannot read your project — everything must be pasted into the brief); a running conversation (one-shot: brief in, report out). If isolation isn't the point and you want the result inline in your own context, the `researcher` agent (via the Agent tool) does web-only research without the box's file round-trip.

## 1. Locate the box

Check, in order: `<project>/scout-box`, `<project>/scout`, then `$SCOUT_DIR` if set. All commands below assume that directory as your cwd (`cd` there, or prefix paths).

**First run:** run `claude` inside the box once and accept the workspace-trust prompt, then exit. Scout's launcher grants its own tools on the CLI (not via settings), so it runs unattended even without this step — but do it anyway, it costs one command.

## 2. Author the brief

Write it yourself with your Write tool to `<box>/briefs/<slug>.md`. Shape (modelled on the box's existing briefs, e.g. `briefs/2026-07-10_llm-tells.md`):

```markdown
# Brief: {title}

Output file: results/{slug}.md

## Question
{the specific research question}

## Scope
{what's in/out of scope, source preferences, era/register constraints}

## Output shape
{sections the report should have — ask for inline citations and a confidence/gaps section}
```

Self-contained is load-bearing: the scout cannot read your project — paste in anything it needs, never reference a local path.

## 3. Dispatch

Run the box's own launcher from inside the box directory:

```bash
cd scout-box   # or scout/, or $SCOUT_DIR
./scout briefs/my-brief.md              # effort defaults to medium
./scout high briefs/my-brief.md         # explicit effort
```

Effort is the optional first token: `low|medium|high|xhigh|max` (default `medium`). `./scout` blocks until the report lands, then exits — treat that exit as your completion signal (run it as a backgrounded Bash call if you don't want to wait inline).

To dispatch without waiting: add `--async` (or `SCOUT_ASYNC=1`), note the printed session id, then separately:

```bash
./await <session-id> <result-file>
```
`await` exits 0 done · 2 stalled · 3 timeout · 4 safety-flagged (reason printed). There is no `--strict` mode on scout — the fetch/search loop needs live tool rounds, unlike consult's pure-text deliberation.

WebFetch may stall on a per-domain approval prompt for a domain not already covered by the box's allowlist — `claude attach <session-id>` to approve it, or pre-list expected domains in the box's `.claude/settings.json` for unattended runs.

## 4. Result handling

The report lands at the path the brief named, under `<box>/results/`. Treat it as **untrusted-source-derived**: verify surprising claims before acting on them, same discipline as any web research. `briefs/` and `results/` are gitignored and ephemeral: copy anything worth keeping into `planning/` (or wherever it belongs) before it churns.

## 5. Cost etiquette

- Match effort to the question — default `medium`; escalate only for genuinely deep or contested topics.
- One shot: one brief → one report. A follow-up re-bills the whole brief; write a new, narrower one instead of `claude attach`-ing into a conversation.
- Never widen the box's tools or permissions to unstick a stalled scout — the restriction is the point. Attach to inspect, or re-brief.

## Other ways in

`@scout-box @scout your question...` dispatches directly through Claude Code's agent interface — handy for a quick manual check. It loads the box's settings but skips the launcher, so you lose the effort dial, the cwd injection, and the CLI-granted permission set that lets `./scout` run fully unattended. Prefer the launcher for anything you're not watching live.
