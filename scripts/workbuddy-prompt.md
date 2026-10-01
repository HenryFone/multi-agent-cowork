# Prompt for the document executor (WorkBuddy / CodeBuddy)

## Option 1 — manual (simplest)

Open WorkBuddy, create a task, and paste:

---

You act as **executor B** inside this workspace: `<absolute path to this repo>`

Read `AGENTS.md` and `cowork/board.md` first, then:

1. Open the task cards in `cowork/tasks/` whose status is `todo` and whose assignee is `workbuddy`
2. Set the status to `working` and do the work exactly as specified
3. Write deliverables into `cowork/output/<task-id>/`
4. Append your progress to "执行记录" and set the status to `review`

---

## Option 2 — automated (dispatch straight from the commander)

```powershell
.\scripts\cb.ps1 -Task "Read cowork/tasks/T-001-xx.md and execute it; write output to cowork/output/T-001-xx/"
```

Requires a one-time CLI login:

```powershell
# point it at your CodeBuddy CLI if it is not auto-detected
$env:CODEBUDDY_CLI = "<path to codebuddy>"
node $env:CODEBUDDY_CLI     # type /login, finish login, then quit
```