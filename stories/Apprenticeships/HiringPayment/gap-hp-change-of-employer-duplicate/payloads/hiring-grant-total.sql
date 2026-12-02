SELECT
    COUNT(DISTINCT l.[LearningKey]) AS [EarningsLearnings],
    CONVERT(INT, ISNULL(SUM(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN ap.[Amount] END), 0)) AS [HiringGrantTotal]
FROM [Domain].[ApprenticeshipLearning] l
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[LearningKey] = l.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111218'
