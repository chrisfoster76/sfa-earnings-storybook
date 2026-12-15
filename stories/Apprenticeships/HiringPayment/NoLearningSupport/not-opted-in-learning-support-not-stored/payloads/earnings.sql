SELECT
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipEpisode] e2 INNER JOIN [Domain].[ApprenticeshipLearning] l2 ON l2.[LearningKey] = e2.[LearningKey] WHERE l2.[Uln] = '11111263') AS [Episodes],
    CONVERT(INT, e.[UsingEarnAndPayCalc]) AS [UsingEarnAndPayCalc],
    e.[FundingPlatform] AS [FundingPlatform],
    CONVERT(INT, p.[IsApproved]) AS [IsApproved],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipInstalment] i WHERE i.[EarningsProfileId] = p.[EarningsProfileId]) AS [Instalments],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipAdditionalPayment] ap WHERE ap.[EarningsProfileId] = p.[EarningsProfileId] AND ap.[AdditionalPaymentType] = 'EmployerHiringGrant') AS [HiringGrants],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipAdditionalPayment] ap WHERE ap.[EarningsProfileId] = p.[EarningsProfileId] AND ap.[AdditionalPaymentType] = 'LearningSupport') AS [LearningSupport],
    (SELECT COUNT(*) FROM [Domain].[EnglishAndMaths] em WHERE em.[EarningsProfileId] = p.[EarningsProfileId]) AS [EnglishAndMathsCourses],
    (SELECT COUNT(*) FROM [Domain].[EnglishAndMathsInstalment] i INNER JOIN [Domain].[EnglishAndMaths] em ON em.[Key] = i.[EnglishAndMathsKey] WHERE em.[EarningsProfileId] = p.[EarningsProfileId]) AS [EnglishAndMathsInstalments],
    (SELECT COUNT(*) FROM [Domain].[EnglishAndMathsAdditionalPayment] ap INNER JOIN [Domain].[EnglishAndMaths] em ON em.[Key] = ap.[EnglishAndMathsKey] WHERE em.[EarningsProfileId] = p.[EarningsProfileId] AND ap.[AdditionalPaymentType] = 'LearningSupport') AS [EnglishAndMathsLearningSupport]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
WHERE l.[Uln] = '11111263'
