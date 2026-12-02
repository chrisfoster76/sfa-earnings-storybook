SELECT
    (SELECT COUNT(DISTINCT al.[Key])
     FROM [Learner] l
     INNER JOIN [ApprenticeshipLearning] al ON al.[LearnerKey] = l.[Key]
     WHERE l.[Uln] = '11111218') AS [Learnings],
    (SELECT CONVERT(VARCHAR(10), ae.[WithdrawalDate], 23)
     FROM [ApprenticeshipEpisode] ae
     WHERE ae.[ApprovalsApprenticeshipId] = 800121) AS [Employer1WithdrawalDate],
    (SELECT CONVERT(INT, ae.[IsApproved])
     FROM [ApprenticeshipEpisode] ae
     WHERE ae.[ApprovalsApprenticeshipId] = 800122) AS [Employer2IsApproved]
