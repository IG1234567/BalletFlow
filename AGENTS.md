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
11. Do not impersonate the repository owner, `IG1234567`. A working-branch commit uses the account that is actually authenticated. The final commit on the default branch is created locally by `IG1234567`.
12. Report blockers and architectural decisions in the stage report. Do not hide an unresolved environment problem behind a claim that the application is finished.

## Git identity

Git commit authorship and GitHub push authentication are separate checks. A matching Git author name does not prove that the authenticated push account belongs to the repository owner.

The approved workflow is:

1. A remote agent may commit and push a working branch when the owner asks for that branch.
2. That commit uses the authenticated account. It must not use the name or email of `IG1234567` unless that account is the one actually authenticated.
3. The owner pulls the working branch, reviews it, and tests it locally.
4. The owner consolidates the default branch locally. That final commit has author `IG1234567`, committer `IG1234567`, and no Cursor or Copilot co-author trailer.
5. Rewriting `main`, force-pushing, deleting branches, and merging into `main` wait for a separate explicit approval.

Report the author, committer, and push account that were actually used. Never expose access tokens, passwords, private keys, or authentication secrets.
