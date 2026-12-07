-- Starts Payments' view of this learner clean, as if nothing was released before 10.2 went live
SET NOCOUNT ON;

DELETE FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
  AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '11111242';

SELECT COUNT(*) AS [PaymentsMessages]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
  AND [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent'
  AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '11111242';
