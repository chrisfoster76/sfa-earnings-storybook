SELECT
    COUNT(*) AS PriceCount,
    CONVERT(VARCHAR(10), MIN(ep.[StartDate]), 23) AS StartDate,
    CONVERT(INT, MAX(ep.[TrainingPrice])) AS TrainingPrice,
    CONVERT(INT, MAX(ep.[EndPointAssessmentPrice])) AS EndPointAssessmentPrice
FROM [ApprenticeshipEpisode] ae
INNER JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE ae.[ApprovalsApprenticeshipId] = 200048
