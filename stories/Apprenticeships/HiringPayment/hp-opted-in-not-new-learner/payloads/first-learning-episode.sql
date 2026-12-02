SELECT
    CONVERT(INT, ae.[IsApproved]) AS [IsApproved],
    CONVERT(INT, ae.[IsRemoved]) AS [IsRemoved],
    CONVERT(VARCHAR(10), ae.[WithdrawalDate], 23) AS [WithdrawalDate]
FROM [ApprenticeshipEpisode] ae
WHERE ae.[ApprovalsApprenticeshipId] = 800115
