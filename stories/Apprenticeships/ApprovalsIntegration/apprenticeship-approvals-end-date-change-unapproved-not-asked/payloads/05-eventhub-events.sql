-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'ApprovedLearningUpdatedEvent' THEN 1 END) AS [ApprovedLearningUpdates], -- no ApprenticeshipId on a draft; the wipe scopes it to this story
    COUNT(CASE WHEN [EventType] = 'WithholdPaymentsForLearningEvent' AND JSON_VALUE([Payload], '$.ULN') = '44444523' THEN 1 END) AS [Withholds],
    COUNT(CASE WHEN [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent' AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '44444523' THEN 1 END) AS [Payments]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
