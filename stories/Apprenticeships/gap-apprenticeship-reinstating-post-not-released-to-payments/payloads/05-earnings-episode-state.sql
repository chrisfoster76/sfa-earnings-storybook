SELECT
    CONVERT(INT, e.[IsRemoved]) AS [IsRemoved],
    e.[FundingPlatform] AS [FundingPlatform],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId] AND i.[Amount] <> 0) AS [NonZeroInstalments]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[Uln] = '44444620'
