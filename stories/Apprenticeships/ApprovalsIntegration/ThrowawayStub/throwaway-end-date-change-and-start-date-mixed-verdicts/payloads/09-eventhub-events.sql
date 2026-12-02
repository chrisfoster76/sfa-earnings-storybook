-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'WithholdPaymentsForLearningEvent' AND JSON_VALUE([Payload], '$.ULN') = '44444529' THEN 1 END) AS [Withholds],
    COUNT(CASE WHEN [EventType] = 'ApprovedLearningUpdatedEvent' AND JSON_VALUE([Payload], '$.ApprenticeshipId') = '200129' THEN 1 END) AS [ApprovedLearningUpdates],
    COUNT(CASE WHEN [EventType] = 'ApprovedLearningUpdatedEvent' AND JSON_VALUE([Payload], '$.ApprenticeshipId') = '200129'
        AND JSON_VALUE([Payload], '$.Changes[0].ChangeType') = 'StartDate'
        AND JSON_VALUE([Payload], '$.Changes[0].Data.New') = '2026-09-15'
        AND JSON_VALUE([Payload], '$.Changes[1].ChangeType') IS NULL
        AND JSON_VALUE([Payload], '$.Prices[0].EffectiveFrom') IS NULL THEN 1 END) AS [StartDateOnlyEchoed],
    COUNT(CASE WHEN [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent' AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '44444529' AND JSON_VALUE([Payload], '$.Command.Training.CourseType') = '1' THEN 1 END) AS [OnProgrammePayments]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
