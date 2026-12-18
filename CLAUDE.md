# Earnings Storybook — Claude Context

See `C:\code\sfa\projects\earnings\utilities\earnings-storybook.md` for the story format. Claude may create and edit stories, but the user runs them.

---

**Done 2026-12-18:** a check of every story found the stale ones; all legacy-created stories are now migrated (below) or deleted, except those that use a legacy learner on purpose.

---

## WIP — migrating legacy-created stories to the draft POST → approve route (started 2026-10-26)

### Why

A recent breaking change means Earnings only calculates for learners that meet all of these:
- the provider is in `ApprenticeshipOptInConfiguration.EarningsOptedInProviders`
- the earliest start is on or after `ApprenticeshipOptInConfiguration.StartDate` (2026-08-01)
- the learner was POSTed as a draft and then approved

`ApproveLearningCommandHandler` returns early when there's no draft. So a story that creates the learner only through the legacy `ApprenticeshipCreatedEvent` gets no earnings, and every Earnings assertion reads 0.

### Pattern (applied per story)

1. New step 1: POST a draft to `/providers/10005077/learners` with the original plan (one `onProgramme` item, one cost, no break), with `delayMs: 3000`.
2. Step 2: the existing `ApprenticeshipCreatedEvent`, renamed "Employer Approves the Draft Apprenticeship".
3. Steps 3–4: "Get Learner Key" (keyed on `ApprovalsApprenticeshipId`, unchanged) and then the PUT.
4. Renumber the payloads 01–04.
5. Date shift: **already done for every story (2026-11-17, FLP-2141)**; don't shift again.
   - Each story moved by the fewest whole years that puts its own learner's start on or after 2026-08-01: +1 for 2025 and early-2026 starts, +2 for 2024-10 starts. DOBs and academic-year tokens moved by the same amount.
   - Legacy priors moved with their story, so they still start before it.
   - Not shifted: MOTesting and the real-ULN EnglishAndMaths stories, plus stories whose own learner already started on or after 2026-08-01.
6. The expected amounts stay the same.

Template: `stories/Apprenticeships/ApprovalsIntegration/apprenticeship-approvals-start-date-change-auto-approved`.

### `Apprenticeships/BreakInLearning` group (9 stories): migrated 2026-12-18

All 9 are on the draft route and run. Completion PUTs set `achievementDate` equal to `completionDate`, because the completion payment comes from `AchievementDate` (`ApprenticeshipEpisode.CalculateOnProgramme`, FLP-1377). The stories with assertions pass. `apprenticeship-bil-price-change`'s price change now goes to Approvals (the stub answers pending), so the episode is flagged `FurtherApprovalNeeded`; its description says so.

### `Apprenticeships/QualifyingPeriods` group (14 stories): migrated 2026-12-18

All 14 migrated with `scripts/stale-stories/migrate_legacy_story.py` and run; the 8 with assertions pass.

### `Apprenticeships/IncentiveEligibility` group (12 stories): converted 2026-11-05, run 2026-12-18

All 12 run; every assertion passes except the two 365-day ones in `apprenticeship-incentive-short-expected-duration`, which fail as intended (see below).


- The same pattern, applied by script.
- The original start was 2026-04-01. Every date moved **+4 years** (start 2030-04-01, DOB 2012-01-01), because +4 is the only shift that keeps the leap-year pattern; 2028-02-29 falls inside the 365-day BiL post-break window.
  - Day counts and delivery periods are unchanged.
  - Academic years: 2526→2930, 2627→3031, 2728→3132 in the SQL files and step names.
- The draft POST mirrors the original plan: 2030-04-01 to 2032-03-31, £6,400 + £1,600.
- **New 2026-11-05: `apprenticeship-incentive-short-expected-duration` ("Eligible despite short expected duration").** A copy of "Eligibile" with the expected end date moved to 2031-01-31 (10 months). It asserts the funding rules (para 109, "still undertaking"), not the code: it's **expected to fail on the two 365-day assertions** until Earnings stops using the planned end date as a fallback (see `projects/earnings/tickets/upcoming/hiring-payment.md`, open questions). It contradicts the "90 / 365 day Expected end date eligibility" stories, which assert the current behaviour.

### Other migrated stories (phase 3, 2026-12-18)

`apprenticeship-pause-to-withdrawal`, `apprenticeship-reinstatement-enm-ls`, `apprenticeship-completion-with-achievement` (now two PUTs: completion with no achievement date, then the achievement date) and `Combination/duplicate-english-and-maths`. Thirteen other legacy-created stories with no assertions were deleted as covered elsewhere:
- `apprenticeship`: `Drafts/apprenticeship-draft-post`.
- `-age-change`: Earnings `AgeAtStartChanged.feature`, Learning `DateOfBirth.feature`, `hp-aged-*`.
- `-completion`: merged into `-completion-with-achievement`.
- `-deletion`, `-deletion-enm-ls`: `Drafts/apprenticeship-draft-post-approve-then-delete`, Earnings `RemoveLearnerPaymentsIntegration.feature`.
- `-enm-completion`, `-enm-pause`, `-enm-withdrawal`: `apprenticeship-enm-balancing-on-census-date`, `EnglishAndMaths/apprenticeship-enm-ls-withdrawal-reversal`, Earnings `UpdateEnglishAndMaths/*.feature`, system `MathsAndEnglish/BreakInLearning*.feature`.
- `-future-start`, `-two-learners`: system `Fm36.feature` (future starts).
- `-learning-support`: `apprenticeship-enm-ls-withdrawal-reversal`, outer API `Fm36/LearningSupport.feature`.
- `-reinstatement`, `-reinstatement-withdrawn`: `ForceEarningsSync/...-reinstatement`, `gap-apprenticeship-reinstating-post-not-released-to-payments`, `ApprovalsIntegration/...reinstatement-*`.

`Progression/apprenticeship-progression-put` stays legacy on purpose (it tests Learning's FLP-2037 Approvals dedup, not Earnings).

Assumes 10005077 is in the local `EarningsOptedInProviders` (the shared config template has an empty list).
