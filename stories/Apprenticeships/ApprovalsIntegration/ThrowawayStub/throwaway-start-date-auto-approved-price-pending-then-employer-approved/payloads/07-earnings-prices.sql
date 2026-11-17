SELECT
    COUNT(*) AS PriceCount,
    CONVERT(VARCHAR(10), MIN(ep.[StartDate]), 23) AS StartDate,
    CONVERT(INT, MAX(ep.[AgreedPrice])) AS AgreedPrice
FROM [Domain].[ApprenticeshipEpisodePrice] ep
