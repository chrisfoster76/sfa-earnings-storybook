SELECT
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    ISNULL(CONVERT(VARCHAR(10), e.[WithdrawalDate], 23), 'none') AS [WithdrawalDate],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    ISNULL(CONVERT(VARCHAR(10), MAX(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[DueDate] END), 23), 'none') AS [LatestHiringGrantDueDate],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] IN ('ProviderIncentive', 'EmployerIncentive') THEN 1 END) AS [Incentives]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111230'
GROUP BY e.[UsingEarnAndPayCalc], e.[FundingPlatform], p.[IsApproved], e.[WithdrawalDate], p.[EarningsProfileId]
