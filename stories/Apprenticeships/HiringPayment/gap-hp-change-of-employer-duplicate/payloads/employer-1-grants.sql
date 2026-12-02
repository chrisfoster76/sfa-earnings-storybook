SELECT
    CONVERT(VARCHAR(10), MAX(e.[WithdrawalDate]), 23) AS [WithdrawalDate],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' THEN 1 END) AS [HiringGrants],
    COUNT(CASE WHEN ap.[AdditionalPaymentType] = 'EmployerHiringGrant' AND ap.[AcademicYear] = 2627 AND ap.[DeliveryPeriod] = 5 AND CONVERT(DATE, ap.[DueDate]) = '2026-12-29' AND ap.[Amount] = 1000 THEN 1 END) AS [Day90]
FROM [Domain].[ApprenticeshipEpisode] e
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EpisodeKey] = e.[Key]
LEFT JOIN [Domain].[ApprenticeshipAdditionalPayment] ap ON ap.[EarningsProfileId] = p.[EarningsProfileId]
WHERE l.[ApprovalsApprenticeshipId] = 800121
