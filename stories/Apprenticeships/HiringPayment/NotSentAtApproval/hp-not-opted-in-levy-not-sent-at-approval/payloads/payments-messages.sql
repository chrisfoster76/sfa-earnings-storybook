-- CalculateGrowthAndSkillsPayments messages sent to Payments for this learner, as captured by EventHub
-- (GrowthAndSkillsPaymentsRecalculatedEvent is published alongside every send). EarningType 18/19 = first/second employer hiring payment.
WITH [Messages] AS (
    SELECT [Id], [Payload]
    FROM [dbo].[ReceivedEvents]
    WHERE [Environment] = 'local'
      AND [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent'
      AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '11111260'
),
[Latest] AS (SELECT TOP 1 [Id], [Payload] FROM [Messages] ORDER BY [Id] DESC),
[LatestPeriods] AS (
    SELECT JSON_VALUE(e.[value], '$.AcademicYear') AS [AcademicYear], JSON_VALUE(pd.[value], '$.DeliveryPeriod') AS [DeliveryPeriod], JSON_VALUE(pd.[value], '$.EarningType') AS [EarningType]
    FROM [Latest] m
    CROSS APPLY OPENJSON(m.[Payload], '$.Command.Earnings') e
    CROSS APPLY OPENJSON(e.[value], '$.PricePeriods') pp
    CROSS APPLY OPENJSON(pp.[value], '$.Periods') pd
)
SELECT
    (SELECT COUNT(*) FROM [Messages]) AS [PaymentsMessages],
    (SELECT COUNT(*) FROM [LatestPeriods]) AS [PeriodsInLatestMessage],
    ISNULL((SELECT STRING_AGG(CONCAT([AcademicYear], '-', [DeliveryPeriod]), ',') WITHIN GROUP (ORDER BY [AcademicYear], CONVERT(INT, [DeliveryPeriod])) FROM [LatestPeriods] WHERE [EarningType] IN ('18', '19')), 'none') AS [HiringGrantPeriodsInLatestMessage]
