SELECT
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' AND ap.[AcademicYear] = 2627 AND ap.[DeliveryPeriod] = 5 AND CONVERT(DATE, ap.[DueDate]) = '2026-12-29' AND ap.[Amount] = 1000 THEN 1 END) AS [Day90],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' AND ap.[AcademicYear] = 2728 AND ap.[DeliveryPeriod] = 2 AND CONVERT(DATE, ap.[DueDate]) = '2027-09-30' AND ap.[Amount] = 1000 THEN 1 END) AS [Day365],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] IN ('ProviderIncentive', 'EmployerIncentive') THEN 1 END) AS [Incentives],
    COUNT(ap.[Key]) AS [AdditionalPayments]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[Uln] = '11111216' AND e.[Ukprn] = 10005080
