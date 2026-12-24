# ENARM Contraste

Spanish clinical study application. React and TypeScript serve the UI. A Node/SQLite API owns study progress. Python tools compile reviewed content into web data and Anki packages.

## Start here

- When helping someone set up a fresh clone on a new computer, read [setup.md](setup.md) first. Use it to check T3 Code, Antigravity, and the tools needed for the task.
- For product context, read the [study and review flows](README.md). Keep reviewed content distinct from learner progress.
- For implementation and checks, follow [development](docs/development.md) for architecture, commands, and test isolation.
- Use `docs/deployment.md` only when preparing an authorized deployment.
- Use `docs/superpowers/specs/2026-10-29-full-book-card-contract.md` when editing clinical content.
- Old plans are historical records. Their checkboxes and deployment permissions do not define the current task.

## Work and verification

- Start each change from the latest `main`. Use a topic branch. Preserve unrelated user changes. Do not rewrite shared history.
- Use npm with `package-lock.json`. Use uv with `pyproject.toml` and `uv.lock`.
- Run `npm run test:unit` for engine or API changes. Add a regression test for each defect.
- Run affected browser tests for UI changes. Run `npm run check` before requesting final review.
- Use disposable local test resources. `npm test` starts its own server and temporary database. Remote browser tests write data; use `PLAYWRIGHT_BASE_URL` only for an explicitly requested remote check.
- Check each completed unit before committing. Use Conventional Commits. Push every commit to the topic branch under the collaborator's own GitHub account.
- Open a pull request to `main`. Include the changes and their check results. Wait for the GitHub Actions `check` job to pass. Ask the repository owner to review and merge the pull request when working for a collaborator.
- After a merge, GitHub Actions publishes the checked release to the VPS. Check the `deploy` job and compare the live [version](https://enarm.musel.dev/version.txt) with the merge commit. Send deployment failures to the repository owner.
- Report changed behavior, checks, and remaining limits. Keep the pull request description current.

## Invariants

- Preserve card IDs, Anki IDs, content hashes, and existing progress unless the task explicitly changes them.
- SQLite on the VPS is authoritative. IndexedDB caches confirmed state. Advance study progress only after server confirmation.
- Preserve revision checks, retry safety, import recovery, and undo behavior.
- Validate unknown data at API, import, storage, and generated-data boundaries. Reject incorrect types without coercion.
- Keep account credentials and progress codes out of logs, URLs, and commits.
- Keep PDF files, raw source extraction, original decks, `.env` files, databases, and backups private.
- Do not edit generated `app/public/study/`, `dist/`, or `dist-server/` files. Regenerate them with the documented commands.
- Content changes require current source validation and an independent review tied to the section hash. Professional clinical review remains pending.
- When working for the repository owner, merge the pull request after the required checks pass unless the owner limits the task. Verify the automatic deployment. Only the owner authorizes manual deployment, VPS access, or changes to production data. Historical plans alone do not authorize deployment.
