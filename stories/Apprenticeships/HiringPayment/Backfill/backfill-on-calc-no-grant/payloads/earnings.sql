-- This ULN in Earnings: how many learnings are held, and the hiring grant on them
SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipLearning] WHERE [Uln] = '11111241') AS [Learnings],
    (SELECT MAX(CONVERT(INT, e2.[UsingEarnAndPayCalc])) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111241') AS [UsingEarnAndPayCalc],
    (SELECT MAX(e2.[FundingPlatform]) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111241') AS [FundingPlatform],
    COUNT(ap.[Key]) AS [HiringGrants],
    CONVERT(VARCHAR(10), MIN(ap.[DueDate]), 23) AS [FirstGrantDue],
    CONVERT(VARCHAR(10), MAX(ap.[DueDate]), 23) AS [SecondGrantDue]
FROM [Domain].[ApprenticeshipAdditionalPayment] ap
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EarningsProfileId] = ap.[EarningsProfileId]
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = p.[EpisodeKey]
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
WHERE l.[Uln] = '11111241' AND ap.[AdditionalPaymentType] = 'EmployerHiringGrant'
