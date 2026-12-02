-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'ApprovedLearningUpdatedEvent' AND JSON_VALUE([Payload], '$.ApprenticeshipId') = '200120' AND JSON_VALUE([Payload], '$.Changes[0].ChangeType') = 'PlannedEndDate' AND JSON_VALUE([Payload], '$.Changes[0].Data.New') = '2027-05-31' THEN 1 END) AS [ApprovedPlannedEndDateTo31May],
    COUNT(CASE WHEN [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent' AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '44444520' AND JSON_VALUE([Payload], '$.Command.Training.CourseType') = '1' THEN 1 END) AS [OnProgrammePayments],
    COUNT(CASE WHEN [EventType] = 'WithholdPaymentsForLearningEvent' AND JSON_VALUE([Payload], '$.ULN') = '44444520' THEN 1 END) AS [Withholds]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
