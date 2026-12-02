-- Desired model: one learning (learner + course) holding one episode per provider/employer.
SELECT
    COUNT(DISTINCT al.[Key]) AS LearningCount,
    COUNT(ae.[Key]) AS EpisodeCount,
    MAX(x.[EpisodesOnLearning]) AS MaxEpisodesOnOneLearning
FROM [Learner] l
INNER JOIN [ApprenticeshipLearning] al ON al.[LearnerKey] = l.[Key]
INNER JOIN [ApprenticeshipEpisode] ae ON ae.[LearningKey] = al.[Key]
CROSS APPLY (SELECT COUNT(*) AS [EpisodesOnLearning] FROM [ApprenticeshipEpisode] e2 WHERE e2.[LearningKey] = al.[Key]) x
WHERE l.[Uln] = '44444603'
