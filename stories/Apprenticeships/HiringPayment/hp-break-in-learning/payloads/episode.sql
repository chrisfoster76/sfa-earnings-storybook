SELECT
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipPeriodInLearning] pil WHERE pil.[EpisodeKey] = e.[Key]) AS [PeriodsInLearning],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    ISNULL(CONVERT(VARCHAR(10), MIN(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[DueDate] END), 23), 'none') AS [FirstHiringGrantDueDate],
    ISNULL(CONVERT(VARCHAR(10), MAX(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[DueDate] END), 23), 'none') AS [LatestHiringGrantDueDate]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111232'
GROUP BY e.[Key], e.[UsingEarnAndPayCalc], e.[FundingPlatform], p.[IsApproved], p.[EarningsProfileId]
