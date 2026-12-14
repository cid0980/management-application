# Rules for Claude in this repository

- **Building UI never changes how a function works.** When building or
  restyling screens, change only how things look and where they sit. Keep
  every existing callback, save, validation, calculation, repository call and
  route as it is. If a UI change seems to need a behaviour change, or a bug
  turns up, stop and ask the owner first, and keep it as its own commit.
  (Owner, 2026-12-13. Details: `.claude/memory/ui-keep-behaviour.md`.)

The project's notes are in `.claude/memory/`. Read
`.claude/memory/MEMORY.md` first.

Read `NEXT_STEPS.md` first: it is what is left to build, and the
rules to follow while building it.
