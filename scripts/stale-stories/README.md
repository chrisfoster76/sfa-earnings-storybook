# Stale story scripts

Written 2026-12-18 for the stale-stories clean-up (see the storybook's CLAUDE.md). Run them from anywhere with Python 3; none of them run a story.

## Check every story without running it

```
python scripts/stale-stories/check_stories.py <storybook root> results.json
python scripts/stale-stories/check_sql.py <storybook root> results.json
```

- `check_stories.py` reads every `story.json`. It checks that payload and query files exist, that routes match the outer API's routes (the list is hard-coded at the top; update it when routes change), and that Event payloads only use properties Event Hub accepts. It also records which stories are created by the legacy approval event before any draft POST, their start dates, completion PUTs without `achievementDate`, and the last commit date.
- `check_sql.py` reads that `results.json` and compiles every SQL file against the local databases with `sys.dm_exec_describe_first_result_set`, so nothing runs. It also checks that every asserted or extracted field is a column the query returns. It needs `sqlcmd` and the local SQL Server (`.`, Windows auth).

## Migrate a legacy-created story to draft POST → approve

```
python scripts/stale-stories/migrate_legacy_story.py <story folder> [--achievement]
```

- Renumbers the `NN-` payload and query files up by one and updates `story.json`.
- Writes `01-post-apprenticeship.json` from the approval event (ULN, dates, prices, date of birth) and the first PUT item (aim ref, agreement id, care), and inserts the POST step with a 3 s delay.
- Renames the event step "Employer Approves the Draft Apprenticeship".
- `--achievement` sets `achievementDate` equal to `completionDate` on every PUT item that has one.

It refuses a story whose first step isn't an Event. Descriptions aren't touched; fix them by hand.
