-- CalculateGrowthAndSkillsPayments messages sent to Payments for this learner, as captured by EventHub
-- (GrowthAndSkillsPaymentsRecalculatedEvent is published alongside every send). EarningType 18/19 = first/second employer hiring payment.
WITH [Messages] AS (
    SELECT [Id], [Payload]
    FROM [dbo].[ReceivedEvents]
    WHERE [Environment] = 'local'
      AND [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent'
      AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '11111242'
),
[Latest] AS (SELECT TOP 1 [Id], [Payload] FROM [Messages] ORDER BY [Id] DESC),
[LatestGrantPeriods] AS (
    SELECT JSON_VALUE(e.[value], '$.AcademicYear') AS [AcademicYear], JSON_VALUE(pd.[value], '$.DeliveryPeriod') AS [DeliveryPeriod]
    FROM [Latest] m
    CROSS APPLY OPENJSON(m.[Payload], '$.Command.Earnings') e
    CROSS APPLY OPENJSON(e.[value], '$.PricePeriods') pp
    CROSS APPLY OPENJSON(pp.[value], '$.Periods') pd
    WHERE JSON_VALUE(pd.[value], '$.EarningType') IN ('18', '19')
)
SELECT
    (SELECT COUNT(*) FROM [Messages]) AS [PaymentsMessages],
    (SELECT JSON_VALUE([Payload], '$.Command.Learner.Reference') FROM [Latest]) AS [LearnerRefInLatestMessage],
    (SELECT STRING_AGG(CONCAT([AcademicYear], '-', [DeliveryPeriod]), ',') WITHIN GROUP (ORDER BY [AcademicYear], CONVERT(INT, [DeliveryPeriod])) FROM [LatestGrantPeriods]) AS [HiringGrantPeriodsInLatestMessage]
