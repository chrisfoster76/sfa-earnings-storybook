SELECT
    e.[Ukprn] AS [Ukprn],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipAdditionalPayment] ap WHERE ap.[EarningsProfileId] = p.[EarningsProfileId]) AS [AdditionalPayments]
FROM [Domain].[ApprenticeshipLearning] l
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[LearningKey] = l.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[ApprovalsApprenticeshipId] = 200606
