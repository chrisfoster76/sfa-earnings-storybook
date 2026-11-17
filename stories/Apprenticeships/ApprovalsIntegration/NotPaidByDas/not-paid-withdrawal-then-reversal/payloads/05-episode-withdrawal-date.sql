SELECT ISNULL(CONVERT(VARCHAR(10), ae.[WithdrawalDate], 23), 'none') AS WithdrawalDate
FROM [ApprenticeshipEpisode] ae
WHERE ae.[ApprovalsApprenticeshipId] = 200102
