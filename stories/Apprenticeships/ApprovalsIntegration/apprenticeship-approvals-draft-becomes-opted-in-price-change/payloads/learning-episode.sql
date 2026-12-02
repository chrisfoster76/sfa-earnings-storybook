SELECT
    (SELECT COUNT(*) FROM [ApprenticeshipLearning] al2 INNER JOIN [Learner] l2 ON l2.[Key] = al2.[LearnerKey] WHERE l2.[Uln] = '44444610') AS [Learnings],
    (SELECT COUNT(*) FROM [ApprenticeshipEpisode] ae2 INNER JOIN [ApprenticeshipLearning] al2 ON al2.[Key] = ae2.[LearningKey] INNER JOIN [Learner] l2 ON l2.[Key] = al2.[LearnerKey] WHERE l2.[Uln] = '44444610') AS [Episodes],
    CONVERT(INT, ae.[IsApproved]) AS [IsApproved],
    CONVERT(INT, ae.[FundingPlatform]) AS [FundingPlatform],
    CONVERT(INT, ae.[FurtherApprovalNeeded]) AS [FurtherApprovalNeeded]
FROM [ApprenticeshipEpisode] ae
WHERE ae.[ApprovalsApprenticeshipId] = 200063
