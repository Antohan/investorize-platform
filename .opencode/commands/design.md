---
description: Спроектировать экран в Figma по docs/UI-BRIEF.md и ждать «ок» владельца
agent: implementer
---

You are designing the screen $ARGUMENTS in Figma, before any layout code. The
mock-up is approved by the owner — not by you. This session writes no product
code: the only repository changes are `docs/UI-DESIGN.md`, the journal and the
handoff.

1. Preconditions: `docs/CURRENT` names an active plan; the branch is `dev`
   with a clean tree; the design task for this screen has exactly one spec in
   the plan. Read that spec and the `docs/UI-BRIEF.md` section it names.
2. **Check the Figma link first**: call `whoami`. No answer or an error → stop
   and report «Figma MCP недоступен»; nothing else runs in this session. Note
   the `planKey` it returns — `create_new_file` needs it.
3. Load the Figma skills before any Figma tool: `figma-create-new-file` before
   `create_new_file`, and `figma-use` + `figma-generate-design` before any
   `use_figma` call; pass the loaded skill names in `skillNames`.
4. `docs/UI-DESIGN.md` names the file: open it through a session. No file yet:
   create it with `create_new_file` (file name from the brief, editor type
   "design") and record the link and key in `docs/UI-DESIGN.md`.
5. Build exactly what the brief describes for this task — tokens as variables,
   components with auto layout, frames with the demo numbers of the brief.
   Snowball screenshots under `docs/research/screenshots/` show the *content*
   of the blocks, never the look. Do not draw screens of other iterations
   "along the way".
6. Take screenshots (`get_screenshot`) of every frame the task names and attach
   them to the report with the frame ids. Ask the owner for «ок» and wait. Do
   not proceed to the next design task or to any frontend task without it.
7. After «ок»: register the frames in `docs/UI-DESIGN.md`, add the CHANGELOG.md
   entry at the top, rewrite `docs/HANDOFF.md`, run `./scripts/close-task.sh
   <ID>`. `/check` is not needed: no code changed.
8. Report in at most five lines: file link, frames built, what the owner
   approved, what is next. Then stop.

Token discipline as always (AGENTS.md, "Token budget rules"): one task per
session, no discussions — the owner's notes about the mock-up go to a new
`/design` session for the same task only if the task is still open.
