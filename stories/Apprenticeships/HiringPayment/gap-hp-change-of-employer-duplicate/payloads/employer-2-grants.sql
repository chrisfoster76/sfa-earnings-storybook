SELECT
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' AND ap.[AcademicYear] = 2627 AND ap.[DeliveryPeriod] = 9 AND CONVERT(DATE, ap.[DueDate]) = '2027-04-15' AND ap.[Amount] = 1000 THEN 1 END) AS [Day90],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' AND ap.[AcademicYear] = 2728 AND ap.[DeliveryPeriod] = 6 AND CONVERT(DATE, ap.[DueDate]) = '2028-01-15' AND ap.[Amount] = 1000 THEN 1 END) AS [Day365]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[ApprovalsApprenticeshipId] = 800122
