SELECT
    (SELECT COUNT(*)
     FROM [Domain].[EnglishAndMathsInstalment] i
     WHERE i.[EnglishAndMathsKey] = em.[Key]) AS [Instalments],
    (SELECT COUNT(*)
     FROM [Domain].[EnglishAndMathsAdditionalPayment] ap
     WHERE ap.[EnglishAndMathsKey] = em.[Key]
       AND ap.[AdditionalPaymentType] = 'LearningSupport') AS [LearningSupport]
FROM [Domain].[EnglishAndMaths] em
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] ep ON ep.[EarningsProfileId] = em.[EarningsProfileId]
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = ep.[EpisodeKey]
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
WHERE l.[ApprovalsApprenticeshipId] = 200153
  AND em.[LearnAimRef] = '60269533'
