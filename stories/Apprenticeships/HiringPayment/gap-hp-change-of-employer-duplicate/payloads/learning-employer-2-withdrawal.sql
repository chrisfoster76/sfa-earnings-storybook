SELECT ISNULL(CONVERT(VARCHAR(10), ae.[WithdrawalDate], 23), 'none') AS [Employer2WithdrawalDate]
FROM [ApprenticeshipEpisode] ae
WHERE ae.[ApprovalsApprenticeshipId] = 800122
