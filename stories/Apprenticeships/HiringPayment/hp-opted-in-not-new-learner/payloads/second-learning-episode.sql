SELECT
    (SELECT COUNT(*) FROM [ApprenticeshipLearning] al INNER JOIN [Learner] l ON l.[Key] = al.[LearnerKey] WHERE l.[Uln] = '11111215') AS [Learnings],
    ae.[Ukprn] AS [Ukprn],
    CONVERT(INT, ae.[IsApproved]) AS [IsApproved],
    ae.[FundingPlatform] AS [FundingPlatform]
FROM [ApprenticeshipEpisode] ae
WHERE ae.[ApprovalsApprenticeshipId] = 800116
