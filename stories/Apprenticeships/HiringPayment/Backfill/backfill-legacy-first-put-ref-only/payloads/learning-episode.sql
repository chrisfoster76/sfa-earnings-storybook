SELECT
    COUNT(DISTINCT ae.[Key]) AS [Episodes],
    COUNT(DISTINCT CASE WHEN ae.[IsApproved] = 1 THEN ae.[Key] END) AS [Approved],
    MAX(CONVERT(INT, ae.[FundingPlatform])) AS [FundingPlatform],
    MAX(ae.[LearnerRef]) AS [LearnerRef],
    CONVERT(VARCHAR(10), MIN(ep.[StartDate]), 23) AS [StartDate]
FROM [ApprenticeshipEpisode] ae
INNER JOIN [ApprenticeshipLearning] al ON al.[Key] = ae.[LearningKey]
INNER JOIN [Learner] l ON l.[Key] = al.[LearnerKey]
LEFT JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE l.[Uln] = '11111244'
