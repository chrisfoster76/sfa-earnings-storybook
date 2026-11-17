-- Events captured by EventHub for this story's learner (local events only; the storybook wipes them before each run)
SELECT
    COUNT(CASE WHEN [EventType] = 'LearningWithdrawnEvent' AND JSON_VALUE([Payload], '$.ApprenticeshipId') = '200110' THEN 1 END) AS [Withdrawals],
    COUNT(CASE WHEN [EventType] = 'LearningWithdrawalRevertedEvent' AND JSON_VALUE([Payload], '$.ApprovalsApprenticeshipId') = '200110' THEN 1 END) AS [WithdrawalReversals]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
