# Stale Stories Plan (temporary)

Started 2026-12-18. Delete this file when every phase is done.

On 2026-12-18 Claude checked all 265 stories without running them. It checked the files, routes, Event Hub payloads and SQL (all 804 queries compile against the local databases) and read the local config. This plan works through what that check found.

Claude edits the stories and Chris runs them (see [CLAUDE.md](CLAUDE.md)). Work one group at a time, and tick a story off only after Chris has seen it pass.

## Resume here (2026-12-18)

Phases 1 and 2 are done. **Next: phase 3**, culling or migrating the 23 legacy-created stories with no assertions (list and approach below). Chris wants to **cull any story that isn't needed or is covered elsewhere**, and migrate only the ones that still earn their place.

Working rules agreed in the 2026-12-18 session:
- Claude may run stories from the command line for this work (`dotnet run --no-build -- <story-id>`). Build first (`dotnet build -v q`); a stale `bin` once gave Chris a false failure.
- Log Trawler (http://localhost:5070, `GET /api/records?apps=learnerdata-outer&limit=200`) has the apps' logs when they were started with it running. It found today's 500, which was the das-commitments-stubs server on :3999 not running.
- No git writes. Nothing from 2026-12-18 is committed, in the storybook or in `projects/earnings`. The four PROD deletions and the one payload rename are staged with `git mv`/`git rm`.
- Deleting stories: propose first; Chris confirms which go.

---

## Phase 1: stale stories (done 2026-12-18)

Every story below still tests a live rule (qualifying periods, breaks in learning, completion), so it gets migrated, not deleted. The exception is the PROD group (1D).

### How to migrate a story

This is the pattern from CLAUDE.md, "WIP — migrating legacy-created stories". The template is `stories/Apprenticeships/ApprovalsIntegration/apprenticeship-approvals-start-date-change-auto-approved`.

1. New step 1: POST a draft to `/providers/10005077/learners`, with `delayMs: 3000`. It must mirror the approval event: the same ULN, standard, start and end dates, training and EPA prices and date of birth, one `onProgramme` item, one cost and no break.
2. The existing `ApprenticeshipCreatedEvent` becomes step 2, renamed "Employer Approves the Draft Apprenticeship".
3. "Get Learner Key" (unchanged) and then the PUT.
4. Renumber the payloads.
5. Don't shift the dates; that was done on 2026-11-17. Expected amounts stay the same.

**Completion PUTs also need `achievementDate`.** The completion payment is now generated from `AchievementDate`, and the balancing payment from `CompletionDate` (`ApprenticeshipEpisode.CalculateOnProgramme`). If no achievement date is sent, there's no completion payment. **Decided (Chris, 2026-12-18): set `achievementDate` equal to `completionDate`** on the completing item. The completion payment then lands in the same delivery period as before, so the expected periods and totals stay the same.

### 1A: `BreakInLearning/apprenticeship-break-in-learning` (already migrated)

- [x] Add `achievementDate` (2028-05-01) to the post-break item in `04-put-break-and-completion.json` (done 2026-12-18).
- [x] Passes (2026-12-18): all four assertions, total £8,000. Chris's first failed run was a stale build; deleting `bin` fixed it.

The "Total £8000" puzzle is explained: on-programme is 80% of £8,000, which is £6,400 (18 regular instalments plus £1,600 balancing), and the completion payment is the other £1,600. Without an achievement date the total was £6,400, so that assertion must have failed too and wasn't reported. With the date added it should be £8,000, with the completion payment in AY 2728 period 10.

This one goes first: it shows whether the `achievementDate` proposal works before it's copied to the others.

### 1B: `BreakInLearning`, legacy-created with Earnings assertions (3 stories): done 2026-12-18

All three migrated and passing. They were migrated with `scripts/stale-stories/migrate_legacy_story.py`.

- [x] `apprenticeship-bil-completion-after-qp`: migrated, `achievementDate` 2027-07-13 added; 4/4 pass (completion £3000 and balancing £6000 in period 12).
- [x] `apprenticeship-bil-withdrawal-30d`: migrated; `count-instalments-2526.sql` renamed `-2627` (it already queried 2627); 2/2 pass.
- [x] `apprenticeship-bil-withdrawal-7d`: migrated; `AS [Count]` added and `expected` turned into the list form; description rewritten to match the payloads (1-year, £15k, withdrawn **12** days after resuming, not 7; the folder name is still `-7d`); the stale `extraDescription` (pre-break instalments recalculated to £3k) removed, since they now come out at 4 × £1,000; 1/1 pass.

### 1C: `QualifyingPeriods` (all 14 stories): done 2026-12-18

All 14 migrated with `scripts/stale-stories/migrate_legacy_story.py` (the four completion stories with `--achievement`), including the six with no assertions that were down for phase 3. All 14 run; all 8 with assertions pass. For `qp-ac4-withdrawal` (expects 0), the DB showed the learner on the calc (`UsingEarnAndPayCalc` 1, DAS, £4,800 on-programme total, two profile versions), so the 0 now comes from the qualifying-period rule, not from there being no calculation.

- [x] `qp-ac1-completion` (achievement date added): £3000 total passes.
- [x] `qp-ac1-withdrawal`: 3/3 pass.
- [x] `qp-ac1b-withdrawal`: passes (0), now for the right reason.
- [x] `qp-ac2-completion` (achievement date added): £3000 total passes.
- [x] `qp-ac2-withdrawal`: `AS [Count]` added; passes (0).
- [x] `qp-ac3-withdrawal`: `AS [Count]` added; description fixed (60 days, retained); passes (2).
- [x] `qp-ac4-completion` (achievement date added): £6000 total passes.
- [x] `qp-ac4-withdrawal`: `AS [Count]` added; passes (0).
- [x] No assertions, migrated and run without errors: `qp-ac1-pause`, `qp-ac1-withdrawal-no-census`, `qp-ac2-pause`, `qp-ac3-completion` (achievement date added), `qp-ac3-pause` (description fixed like ac3-withdrawal), `qp-ac4-pause`.

Every description now says the learner is POSTed as a draft and approved; the string `expected` shorthand is now in list form throughout the group.

### 1D: `PROD` stories (5)

Learning now has only one short-course flag, `ShortCourseChangeOfProvider`; `ShortCourseProgression` was removed in das-apprenticeships `0f3f75d1` ("Removes feature toggle"). Locally, `ShortCourseChangeOfProvider` is on.

- [x] `PROD/Progression/prod-progression-flag-off-ignored`: **deleted** 2026-12-18. The flag it tests no longer exists, so progression is always on.
- [x] `PROD/ChangeOfProvider/prod-cop-flag-off-ignored`: **kept**. The flag is still off in PROD (Chris, 2026-12-18; recorded in the earnings project's STATUS.md). It only passes with `ShortCourseChangeOfProvider` off, which is a local config write that needs Chris's yes each time.
- [x] `PROD/Repeats/prod-repeat-baseline-behavior`, `PROD/Repeats/prod-repeat-via-put`, `PROD/Restarts/prod-restart-baseline-behavior`: **deleted** 2026-12-18 (retired by Chris).

The docs are updated to match: `projects/earnings/utilities/earnings-storybook.md` (PROD section) and `tickets/upcoming/restarts.md` (notes that the story is deleted).

### Phase 1 order

1. 1A: done 2026-12-18.
2. 1D: done 2026-12-18.
3. 1B: done 2026-12-18.
4. 1C: done 2026-12-18 (all 14, including the six assertion-free ones).
5. Update the progress section in CLAUDE.md as each group passes.

---

## Later phases

### Phase 2: local config (not story changes): done 2026-12-18

Changing any config row needs Chris's yes for that specific change (Azurite Explorer golden rule).

- [x] `DataModelling/model-cop-sld-route` failed because provider B (10005078) is opted in locally. **Fixed in the story, not the config** (Chris, 2026-12-18): 10005078 is used by other stories, so B is now 10005080, which is in no opt-in list (as in the NotPaidByDas and HiringPayment stories). 4/4 pass.
- [x] `ApprenticeshipOptInConfiguration.StartDate` **restored to 2026-08-01** in Learning and Earnings (Chris's yes, 2026-12-18; the OPA work it was moved for is on hold indefinitely). Only `StartDate` changed in each document.
- [x] Restarted and re-run 2026-12-18 (the first attempt 500'd because the das-commitments-stubs server on :3999 wasn't running). Assertions 1–6 pass; 7–11 fail exactly as FLP-2247 predicts: Learning stays `FundingPlatform` 2 (set on the first POST, dated 2026-07-20) while Earnings has DAS, so the price change isn't sent to Approvals, nothing needs further approval or is withheld, and Earnings releases at £9,000. The bug now reproduces again; it couldn't while the opt-in date was 2025-08-01.
- Note: stories starting before 2026-08-01 on the draft route no longer count as paid by DAS. The check found only the real-ULN E&M Drafts stories and MOTesting stories like that, and none of them assert on Earnings, so nothing else should change.

### Phase 3: stories that run but no longer test anything (23 left): next

These are created through the legacy approval event and have no assertions, so their steps succeed but nothing is calculated: a legacy-created learner is held off the calc (`UsingEarnAndPayCalc` 0).

**Approach:**
1. For each story, read its description and payloads to see what it was meant to show.
2. Look for a draft-route story (or acceptance test) that already shows the same thing. Likely places: `Drafts/`, `HiringPayment/`, `ApprovalsIntegration/`, `ForceEarningsSync/`, `EnglishAndMaths/`, `NoCosts/`, `IncentiveEligibility/`, the migrated `QualifyingPeriods/` and `BreakInLearning/`.
3. Propose to Chris, in one table: **delete** (covered elsewhere: name the covering story) or **migrate** (still unique: say what it shows). Don't delete anything until Chris agrees.
4. Delete the agreed ones (`git rm -r`) and remove them from the docs (`projects/earnings/utilities/earnings-storybook.md` folder list; grep both repos for the story id).
5. Migrate the keepers with `scripts/stale-stories/migrate_legacy_story.py` (`--achievement` if the PUT completes), fix the description, then run them. Add assertions only if Chris asks.
6. Re-run the checker (`scripts/stale-stories/`) to confirm none are left legacy-first.

**The 23:**
- **Apprenticeships root (16):** `apprenticeship`, `-age-change`, `-completion`, `-completion-with-achievement`, `-deletion`, `-deletion-enm-ls`, `-enm-completion`, `-enm-pause`, `-enm-withdrawal`, `-future-start`, `-learning-support`, `-pause-to-withdrawal`, `-reinstatement`, `-reinstatement-enm-ls`, `-reinstatement-withdrawn`, `-two-learners`
- **BreakInLearning (5):** `bil-completion-before-qp`, `bil-pause-after-qp`, `bil-pause-before-qp`, `bil-price-change` (CLAUDE.md notes its price change on return may now go to Approvals and be withheld; it has completion/balancing SQL files but no assertions), `bil-withdrawal-after-qp`
- **Others (2):** `Progression/apprenticeship-progression-put`, `Combination/duplicate-english-and-maths`
- ~~QualifyingPeriods (6)~~: migrated with 1C.

Not in scope: legacy-created stories that use a legacy learner on purpose (the `Drafts/` legacy priors, `Repeats/apprenticeship-legacy-repeat-different-employers`, the `HiringPayment/` legacy stories). Those assert on Learning or on the legacy footprint and are fine.

### Phase 4: small fixes

- Re-save as UTF-8: `Drafts/EnglishAndMaths/apprenticeship-draft-post-approve-enm-ay2627` and `…-enm-withdrawn-restart-ay2627` are cp1252, so the dash in their names shows up garbled.
- The `IncentiveEligibility` group was converted on 2026-11-05 and has never been run. Run it.

---

## Scripts

`scripts/stale-stories/` (copied in 2026-12-18): `check_stories.py` and `check_sql.py` (the checks that found all this) and `migrate_legacy_story.py` (the migration). See its README.
