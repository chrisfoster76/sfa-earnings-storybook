-- CalculateGrowthAndSkillsPayments messages sent to Payments for this learner, as captured by EventHub
-- (GrowthAndSkillsPaymentsRecalculatedEvent is published alongside every send). EarningType 1 = on-programme, 18/19 = first/second employer hiring payment.
WITH [Messages] AS (
    SELECT [Id], [Payload]
    FROM [dbo].[ReceivedEvents]
    WHERE [Environment] = 'local'
      AND [EventType] = 'GrowthAndSkillsPaymentsRecalculatedEvent'
      AND JSON_VALUE([Payload], '$.Command.Learner.ULN') = '11111231'
),
[Periods] AS (
    SELECT m.[Id], JSON_VALUE(pd.[value], '$.EarningType') AS [EarningType]
    FROM [Messages] m
    CROSS APPLY OPENJSON(m.[Payload], '$.Command.Earnings') e
    CROSS APPLY OPENJSON(e.[value], '$.PricePeriods') pp
    CROSS APPLY OPENJSON(pp.[value], '$.Periods') pd
),
[Latest] AS (SELECT TOP 1 [Id] FROM [Messages] ORDER BY [Id] DESC)
SELECT
    (SELECT COUNT(*) FROM [Messages]) AS [PaymentsMessages],
    (SELECT COUNT(*) FROM [Periods] p INNER JOIN [Latest] l ON l.[Id] = p.[Id]) AS [PeriodsInLatestMessage],
    (SELECT COUNT(*) FROM [Periods] p INNER JOIN [Latest] l ON l.[Id] = p.[Id] WHERE p.[EarningType] IN ('18', '19')) AS [HiringGrantsInLatestMessage],
    (SELECT COUNT(*) FROM [Periods] p INNER JOIN [Latest] l ON l.[Id] = p.[Id] WHERE p.[EarningType] = '18') AS [FirstHiringGrantsInLatestMessage],
    (SELECT COUNT(*) FROM [Periods] p INNER JOIN [Latest] l ON l.[Id] = p.[Id] WHERE p.[EarningType] = '1') AS [OnProgrammeInLatestMessage]
