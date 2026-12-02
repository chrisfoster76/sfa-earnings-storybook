SELECT
    ae.[Ukprn] AS Ukprn,
    CAST(ae.[IsApproved] AS INT) AS IsApproved,
    ae.[FundingPlatform] AS FundingPlatform,
    CONVERT(VARCHAR(10), ae.[WithdrawalDate], 23) AS WithdrawalDate,
    CONVERT(VARCHAR(10), MAX(ep.[EndDate]), 23) AS PriceEndDate
FROM [ApprenticeshipEpisode] ae
INNER JOIN [EpisodePrice] ep ON ep.[EpisodeKey] = ae.[Key]
WHERE ae.[ApprovalsApprenticeshipId] = 200604
GROUP BY ae.[Ukprn], ae.[IsApproved], ae.[FundingPlatform], ae.[WithdrawalDate]
