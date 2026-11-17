-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'EndDateChangedEvent' AND JSON_VALUE([Payload], '$.ApprovalsApprenticeshipId') = '200103' THEN 1 END) AS [EndDateChanges],
    COUNT(CASE WHEN [EventType] = 'EndDateChangedEvent' AND JSON_VALUE([Payload], '$.ApprovalsApprenticeshipId') = '200103' AND JSON_VALUE([Payload], '$.PlannedEndDate') LIKE '2027-10-31%' THEN 1 END) AS [EndDateChangesTo31Oct]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
