SELECT ISNULL(CONVERT(VARCHAR(10), e.[WithdrawalDate], 23), 'none') AS WithdrawalDate
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
WHERE l.[ApprovalsApprenticeshipId] = 200153
