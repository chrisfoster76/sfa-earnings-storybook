SELECT
    COUNT(DISTINCT al.[LearningKey]) AS EarningsLearningCount,
    COUNT(ae.[Key]) AS EpisodeCount,
    MAX(x.[EpisodesOnLearning]) AS MaxEpisodesOnOneLearning
FROM [Domain].[ApprenticeshipLearning] al
INNER JOIN [Domain].[ApprenticeshipEpisode] ae ON ae.[LearningKey] = al.[LearningKey]
CROSS APPLY (SELECT COUNT(*) AS [EpisodesOnLearning] FROM [Domain].[ApprenticeshipEpisode] e2 WHERE e2.[LearningKey] = al.[LearningKey]) x
WHERE al.[Uln] = '44444602'
