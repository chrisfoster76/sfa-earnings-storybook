SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111260') AS [Episodes],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    ISNULL(CONVERT(VARCHAR(10), MIN(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[DueDate] END), 23), 'none') AS [FirstGrantDue],
    ISNULL(CONVERT(VARCHAR(10), MAX(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[DueDate] END), 23), 'none') AS [SecondGrantDue]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111260'
GROUP BY e.[UsingEarnAndPayCalc], e.[FundingPlatform], p.[IsApproved], p.[EarningsProfileId]
