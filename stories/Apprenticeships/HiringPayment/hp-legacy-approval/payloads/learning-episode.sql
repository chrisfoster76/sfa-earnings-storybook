SELECT
    COUNT(*) AS [Episodes],
    SUM(CASE WHEN ae.[IsApproved] = 1 THEN 1 ELSE 0 END) AS [Approved],
    MAX(CONVERT(INT, ae.[FundingPlatform])) AS [FundingPlatform]
FROM [ApprenticeshipEpisode] ae
INNER JOIN [ApprenticeshipLearning] al ON al.[Key] = ae.[LearningKey]
INNER JOIN [Learner] l ON l.[Key] = al.[LearnerKey]
WHERE l.[Uln] = '11111207'
