SELECT
    COUNT(*) AS PriceCount,
    CONVERT(INT, MAX(ep.[TrainingPrice])) AS LatestTrainingPrice,
    CONVERT(INT, MAX(ep.[EndPointAssessmentPrice])) AS LatestEndPointAssessmentPrice
FROM [ApprenticeshipEpisode] ae
INNER JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE ae.[ApprovalsApprenticeshipId] = 800106
