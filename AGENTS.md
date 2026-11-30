# BalletFlow agent and contributor rules

These rules apply to every change in this repository.

1. Implement only the approved stage. The approved roadmap is in `docs/project-plan.md`.
2. Preserve existing working functionality. A change that fixes one stage must still build, test, and launch what already worked.
3. Review the previous stage reports in `docs/stage-reports/` before editing the project.
4. Never fabricate test results. Record the command, the time, and the output that was actually produced.
5. Document failed tests and skipped tests. A green summary that hides a skip is not complete.
6. Never commit secrets. That includes passwords, connection strings, tokens, and private keys.
7. Preserve the original SQL assignment files `database/original/my_project.sql` and `database/original/queries.sql`. Do not modify, execute, replace, or delete them while implementing an unrelated stage.
8. Keep code, comments, and documentation in English.
9. Use the approved ten-stage roadmap. Do not replace it with a shorter plan.
10. Wait for explicit approval before starting the next stage.
11. All commits and pushes must use the repository owner's verified GitHub identity, `IG1234567`. Do not commit as another person or as a tool account.
12. Report blockers and architectural decisions in the stage report. Do not hide an unresolved environment problem behind a claim that the application is finished.
