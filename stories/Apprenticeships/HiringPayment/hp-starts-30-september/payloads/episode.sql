SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111210') AS [Episodes],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    e.[EmployerType] AS [EmployerType],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    CONVERT(INT, p.[OnProgramTotal]) AS [OnProgramTotal],
    CONVERT(INT, p.[CompletionPayment]) AS [CompletionPayment]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[Uln] = '11111210'
