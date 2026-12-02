SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipLearning] l2 WHERE l2.[Uln] = '44444610') AS [Learnings],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '44444610') AS [Episodes],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    CONVERT(INT, e.[FundingPlatform]) AS [FundingPlatform],
    CONVERT(INT, e.[FurtherApprovalNeeded]) AS [FurtherApprovalNeeded],
    (SELECT CONVERT(INT, MAX(ep.[AgreedPrice])) FROM [Domain].[ApprenticeshipEpisodePrice] ep WHERE ep.[EpisodeKey] = e.[Key]) AS [AgreedPrice]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[Uln] = '44444610'
