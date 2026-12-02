SELECT
    COUNT(DISTINCT e.[Key]) AS [Episodes],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111215' AND e.[Ukprn] = 10005078
