SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[ApprovalsApprenticeshipId] = 800122) AS [Episodes],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    ISNULL(CONVERT(VARCHAR(10), e.[WithdrawalDate], 23), 'none') AS [WithdrawalDate]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[ApprovalsApprenticeshipId] = 800122
