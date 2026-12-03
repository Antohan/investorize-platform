---
description: Закрыть задачу, которую владелец сделал руками — проверка, журнал, handoff
agent: implementer
---

The owner has closed the task $ARGUMENTS by hand (a simple endpoint, a widget's
layout). Your job is to verify it against the spec and close it properly. This
is not a working session: fix nothing unless the check is red; a real defect
goes to the report, and the task stays open.

1. Preconditions: `docs/CURRENT` names an active plan; the branch is `dev`; the
   task ID has exactly one spec in the plan. Read that spec and
   `docs/HANDOFF.md` — nothing else from the docs.
2. Verify against the spec with a narrow `grep` in the package: the files and
   symbols the spec names exist and behave as described; the tests the spec
   names are present. Missing or divergent → report the list and stop.
3. Run `/check` (`./scripts/check.sh`). Red → report the failing step and stop.
4. If the code is not committed: commit it as `<iter>:<ID>: <what was done>`
   (prefix from the plan). Uncommitted changes outside the task's spec → stop
   and report.
5. If `CHANGELOG.md` has no entry for the ID, add it at the top (format: the
   plan, «Журнал решений») with «Сделано: … — вручную, владельцем» and
   «Решения: нет», «Отклонения от плана: <what differs from the spec, or нет>».
6. Rewrite `docs/HANDOFF.md` (≤25 lines, «Дальше» = the next task) and run
   `./scripts/close-task.sh <ID>`.
7. Report in at most five lines: what was verified, what differs from the spec,
   what is next. Then stop.
