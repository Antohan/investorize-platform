# AGENTS.md — instructions for the AI agent (investorize-platform)

You are building **Investorize** — a personal investment tracker: portfolio and
analytics screens fed by the T-Invest API (T-Bank, read-only token) and, for
what it lacks, the MOEX ISS API. Monorepo: `backend/` — Go (chi, pgx,
PostgreSQL), `frontend/` — Vue 3 + TypeScript, `docs/` — all documentation. It
runs locally as a web app on `127.0.0.1`. Work follows the tasks of the current
iteration plan — the path on the first non-comment line of `docs/CURRENT`
(`#` lines and blanks are skipped, as `close-task.sh` parses it). `none` there
means no active plan: say so and stop. Every other plan in `docs/` is finished
history — do not open or modify it.

**Language.** Everything the user sees is Russian: replies, UI strings, errors,
status lines. This file and the other agent files are written in English by
team choice — a measurement in the reference project did not confirm token
savings. That is not permission to answer in English.

## Where to look (one file at a time)

| File | What it gives you |
| --- | --- |
| `docs/HANDOFF.md` | **start here**: state after the last stage, next task, open items |
| `docs/CURRENT` | path of the active iteration plan (one line; `none` = no plan) |
| the plan it names | **current iteration**: tasks, DoD, commit prefix, the CHANGELOG rule |
| `docs/PLAN-TEMPLATE.md` | mandatory format for composing a new iteration plan |
| `docs/ARCHITECTURE.md` | decisions, repo layout, data, external API whitelist (§5.5), screen formulas (§5.7), agent practices (§8) |
| `docs/TINVEST-REFERENCE.md` | the only source of truth for the T-Invest API contracts |
| `docs/MOEX-REFERENCE.md` | the same for MOEX ISS (appears with the first endpoint) |
| `docs/SECURITY.md` | golden rules (§8) and the review checklist (§9) |
| `docs/TESTING.md` | what and how to test; manual smoke in §5 |
| `docs/GO-BEST-PRACTICES.md` | Go rules and what enforces each of them |
| `docs/UI-BRIEF.md` | the design brief of the current screen |
| `docs/UI-DESIGN.md` | registry of approved Figma files and frames |

## Golden rules (breaking one means rework)

Full text with "how it is checked": `docs/SECURITY.md`.

1. **Read-only.** Only the whitelisted T-Invest and MOEX methods
   (`ARCHITECTURE.md` §5.5), only as constants of the client package. Any
   trading, payment or modifying call — never.
2. **Token only from the environment.** `TINVEST_TOKEN` lives in `backend/.env`;
   you never open that file, and never `backend/testdata/live/` (real account
   data). The token appears nowhere: not in the database, logs, errors, API
   responses, fixtures.
3. **Money is decimal only.** `shopspring/decimal` in Go, strings in JSON. No
   `float64` next to money.
4. **External data is hostile.** Strings from external APIs are printed as
   text; `v-html` is banned.
5. **The service is local only.** It listens on `127.0.0.1`.
6. **Dependencies — approved list only** (`SECURITY.md` §8, rule 6). Anything
   else: ask first. No third-party SDKs or services: clients for external APIs
   are written here.
7. **Russian UI.**
8. **Scope is the current iteration plan.** One iteration — one screen; no
   "for later" features.
9. **Fixtures are anonymized.** No account numbers, owner's sums or tokens in
   the repository.
10. **A screen starts in Figma.** No layout code before the owner's «ок» on the
    mock-up of that screen.
11. **One migration.** Schema changes go into `backend/migrations/000001_init`
    until the project is published.

## Code minimalism

Write the smallest complete change (adopted from the ponytail ruleset, MIT):

- Ladder, in order: already in the codebase? → stdlib/platform feature? →
  installed dependency (approved list only, rule 6)? → minimum code that works.
  Never add a dependency for a few lines.
- No unrequested features, abstractions, wrappers, config or "for later" code —
  name what you skipped in one line instead.
- The shortest working diff wins, but it must be complete: update all callers,
  tests and fixtures the change touches; a bug fix goes to the root cause in
  shared code, not to each symptom.
- New non-trivial logic (branches, loops, parsers) needs one small test;
  trivial changes don't.
- A deliberate limitation gets a code comment: `shortcut: <the limit>, <when
  to upgrade>` — and one line in `HANDOFF.md → Открыто`.
- Never cut: validation, error handling against data loss, security,
  accessibility, anything the task explicitly asks for.

Go and frontend rules: `docs/GO-BEST-PRACTICES.md`. What a linter or a guard
test can check is enforced by `/check`; the rest (function size, goroutine
ownership, naming) is review material at release.

## Visual work: Figma first

A screen is designed in Figma before any layout code: command `/design <screen>`
follows `docs/UI-BRIEF.md`, creates or extends the file in Figma through MCP
and waits for the owner's «ок». A frontend task reads the approved file through
Figma MCP — layout, sizes and theme variables come from the mock-up, not from
the eye. No layout code for a screen whose mock-up is not approved.

## Work

1. Open a session with `/stage <task>` (e.g. `/stage C-1`). Entry checks, in
   this order: `docs/CURRENT` names an active plan, the branch is `dev` with a
   clean tree (`git status`), the task has exactly one spec — any failure stops
   the session without touching the tree.
2. The owner sometimes closes simple tasks by hand. Before working, check the
   spec against the code with a `grep` in the package: if the symbols the spec
   names already exist, the task may be done — verify it against the spec
   instead of redoing it.
3. T-Invest or MOEX contract work: consult the `tinvest-specialist` subagent
   before implementing. Implement, then run `/check` (`./scripts/check.sh`):
   gofmt, lint, vet, build, test. Red — fix the cause.
4. Security task (marked **[sec]** in the plan): `security-reviewer` reviews
   the task's own diff before the commit; fix the findings and re-run `/check`.
5. One task = one code commit (`<iter>:<ID>: short description`; the prefix
   is in the plan) plus a CHANGELOG.md entry. Then rewrite `docs/HANDOFF.md`
   and close the task with `./scripts/close-task.sh <ID>`: it ticks the
   checkbox in the plan and commits the journal, the plan and the handoff.
   Never tick the checkbox or commit these three by hand. A task the owner did
   by hand is closed with `/close <ID>`.
6. The order above is one sequence — entrance, consultation, implementation,
   `/check`, security review, code commit, journal, handoff, close — no step
   moves.
7. All work happens on the `dev` branch. `main` is release-only: it receives
   a finished iteration as a single merge commit — a release action performed
   on explicit user request, never inside a task session. Pushing is always
   the owner's action.
8. New tasks enter an iteration plan only as specs — touched files/symbols and
   expected behavior written BEFORE the coding session, in the fixed format of
   `docs/PLAN-TEMPLATE.md`. A task without pointers to code costs exploration
   tokens on every session that opens it.
9. Iteration finished and the user asks for a release → `/release`: it checks
   the DoD, runs the security review over the iteration range and merges
   `dev → main` only after the user explicitly confirms.

## Token budget rules (not optional)

**One session = one task.** After the commit, write a report of at most five
lines and say the task is closed: the next one starts in a new session. Do not
start a second task, do not fix unrelated things you noticed on the way.

**Circuit breaker.** If the same test, build error or command fails three
times in a row, stop: write the ≤5-line report (what you tried, what you
suspect), close the session, and leave the task in `HANDOFF.md → Дальше`
marked «застряло: …». The fourth attempt almost never fixes it but always
costs a window.

**One call instead of five.** Batch independent commands into a single shell
call; filter output (`2>&1 | tail -20`, `-q`, `--stat`). Run `git diff --stat`
first, then read the specific hunks. Never print a whole file.

**Read narrowly.** Locate a symbol with `grep` instead of reading a file. Files
over ~150 lines: use `offset`/`limit`. Do not open `*_test.go` or `*.spec.ts`
files you are not editing. Docs: only the referenced section (`SECURITY.md §2`).
`TINVEST-REFERENCE.md` is long: open the one method's section, never the file.
While iterating use `go test -run <Test>`; the full suite runs once, in
`/check`.

**Do not restate.** No file contents, no doc summaries, no play-by-play of
commands. The report is: what changed, what was verified, what is next.

**Subagents.** Give them a pointer, not a dump («прочитай §2.2
TINVEST-REFERENCE»). Ask for a verdict of at most ten lines. A subagent that
reads everything costs more than doing the work yourself. Spawn one only if
the task touches API contracts (`tinvest-specialist`) or security
(`security-reviewer`) — never for routine edits. The security reviewer inherits
the session model: a security task's diff is reviewed before its commit, an
iteration gets one review of its commit range at release — not one per task;
`tinvest-specialist` stays on its pinned model.

**Stable prefix = cache hits.** Do not edit, in the middle of a coding
session, a file read at its start — `AGENTS.md`, `SECURITY.md`, references
included: an edit invalidates the cached prefix and the rest of the session
bills at full price; such edits go to a separate session. The plan and
`HANDOFF.md` are written once, at the close step. Open sessions identically
(HANDOFF first) and never paste large texts into coding-session prompts.

**No discussions in coding sessions.** Questions, ideas and planning go to a
separate conversation; a coding session receives a task and returns a report.
A ten-message discussion inside a session re-bills its whole context ten
times.

**Models.** GLM-5.3 Flash by default — pinned as
`zai-coding-plan/glm-5.3-flash` (Z.AI Coding Plan subscription; авторизуйте
`opencode auth login` → Z.AI Coding Plan до первой сессии). The provider
prefix is mandatory: a bare id does not resolve and the agent silently
disappears from lists — observed. `tinvest-specialist` is the only deliberate
exception: it pins the flagship `zai/glm-5.3`, because the API contracts and
the money formulas are the riskiest part of the project. Every other subagent
(`security-reviewer` included) inherits the session model — do not pin a
`model:` in its file (same silent-disappearance failure mode). Flagship in the
main session only on an explicit user decision (layout-heavy tasks).

## Handoff file

`docs/HANDOFF.md` is the next session's entry point: at most 25 lines, rewritten
(never appended), newest on top, finished lines deleted.

Fields: `Сделано` (commit hashes only) / `Дальше` (task and exactly what to
read) / `Открыто` (smoke checks and TODOs for the user) / `Не трогать`
(invariants of the current stage, in triplet form — see below).

The code is the truth, the handoff is navigation. When they disagree, trust the
code and delete the stale line — do not repair it.

## Environment (not fixable in code)

- PostgreSQL runs in Docker (`backend/docker-compose.yaml`, `make -C backend
  env-up`); migrations with `make -C backend migrate-up`.
- The agent has no T-Bank token: code against `httptest` and fixtures
  (`TESTING.md` §2–4) and mark live checks as TODO for the user
  (`TESTING.md` §5). The owner records live fixtures (scenario S-R1).
- `/design` needs the Figma MCP: its first step is `whoami`; without an answer
  it stops and reports.
- macOS: open files and links with `/usr/bin/open`.

The iteration is done when every DoD point of the current iteration plan is met.

## Decisions and invariants

A non-obvious choice gets recorded where the next person would try to "simplify"
it — an inline comment in the code, three lines:

```go
// WHY: a replaced bond's price may already be in rubles per unit.
// Why: a wrong formula here breaks the broker-total invariant by the USD rate.
// Not to do: apply price/100 × nominal before checking the R-1 decision.
```

A decision made during a stage also gets one line in `HANDOFF.md` → `Не трогать`.
Only what survives its stage moves into `docs/SECURITY.md`; the rest is
deleted. Never read the checklist or the handoff as prose — use them to check
the invariant you are about to break. Every finding from `security-reviewer`
becomes one such invariant line, otherwise the same mistake comes back next
stage.
