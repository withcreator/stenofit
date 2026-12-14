# AutoGuide development instructions

## VS Code change review

- For every task that edits workspace files, apply the actual changes with `apply_patch` from the main conversation so the Codex VS Code extension can show its **View changes** card. For delegated edits, have the coder prepare the patch and have the main conversation apply it.
- When handing back the work, point to the **View changes** card and link to each edited file. If the card cannot be surfaced, say so and include the actual diff in a fenced `diff` block in the final reply.

## Dart and Flutter changes

- Use the `dart-flutter-readable-code` skill for Dart and Flutter changes. Run `dart analyze` after changing Dart code.
- Follow [the testing policy](.agents/rules/no-tests-by-default.md). Add, suggest, or run automated tests only when the user explicitly requests them. Use static analysis and code review for routine validation.
- For behavior changes to Dart files under `lib/`, follow [the Flutter hot reload rule](.agents/rules/flutter-hot-reload.md). If an app instance is running, hot reload widget or simple method changes and hot restart changes to initialization, global or static state, `main()`, or fundamental logic. Skip reload and restart for comment, documentation, and whitespace changes.

## Code changes with subagents

The main Codex conversation coordinates this workflow. Subagents carry out their assigned roles and report back to the main conversation.

1. For a change that spans components or requires investigation, delegate planning to `plan` before implementation. For a small, well-scoped change, start with `coder`.
2. Delegate implementation and applicable checks to `coder`. Give it the user request, the scope, and any plan. Keep one agent responsible for preparing the patch for the affected files.
3. Give `code-skeptic` the user request and the resulting diff for independent review. Follow [the skeptic review workflow](.agents/rules/auto-skeptic-validation.md). Send actionable findings back to `coder` and have `code-skeptic` review the revised diff, up to three review rounds. Report any findings that remain unresolved.

If the session supports delegation but cannot select a named role, give a separate subagent the instructions from the matching `.codex/agents/<name>.toml` file. If delegation is unavailable, the main conversation handles that step. For a self-review, check edge cases, failure handling, Flutter architecture, and regressions, and mention the self-review in the final response.
