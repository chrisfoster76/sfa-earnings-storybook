SELECT
    CONVERT(VARCHAR(10), MAX(ep.[EndDate]), 23) AS PlannedEndDate,
    MAX(CAST(ae.[IsApproved] AS INT)) AS IsApproved,
    MAX(CAST(ae.[FurtherApprovalNeeded] AS INT)) AS FurtherApprovalNeeded
FROM [ApprenticeshipLearning] al
INNER JOIN [Learner] l ON l.[Key] = al.[LearnerKey]
INNER JOIN [ApprenticeshipEpisode] ae ON ae.[LearningKey] = al.[Key]
INNER JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE l.[Uln] = '44444523'
