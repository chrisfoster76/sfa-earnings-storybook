SELECT
    CONVERT(VARCHAR(10), MIN(ep.[StartDate]), 23) AS StartDate,
    CONVERT(VARCHAR(10), MAX(ep.[EndDate]), 23) AS PlannedEndDate
FROM [ApprenticeshipEpisode] ae
INNER JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE ae.[ApprovalsApprenticeshipId] = 200129
