SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111214') AS [Episodes],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    CONVERT(INT, e.[FurtherApprovalNeeded]) AS [FurtherApprovalNeeded],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisodePrice] ep WHERE ep.[EpisodeKey] = e.[Key]) AS [PriceCount],
    (SELECT CONVERT(INT, MAX(ep.[AgreedPrice])) FROM [Domain].[ApprenticeshipEpisodePrice] ep WHERE ep.[EpisodeKey] = e.[Key]) AS [AgreedPrice],
    e.[EmployerType] AS [EmployerType],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    CONVERT(INT, p.[OnProgramTotal]) AS [OnProgramTotal],
    CONVERT(INT, p.[CompletionPayment]) AS [CompletionPayment]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[Uln] = '11111214'
