-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent' AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '22930002' THEN 1 END) AS [Releases]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
