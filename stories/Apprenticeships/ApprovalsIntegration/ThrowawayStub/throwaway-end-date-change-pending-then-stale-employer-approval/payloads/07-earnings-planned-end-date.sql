SELECT CONVERT(VARCHAR(10), MAX(ep.[EndDate]), 23) AS PlannedEndDate
FROM [Domain].[ApprenticeshipEpisodePrice] ep
