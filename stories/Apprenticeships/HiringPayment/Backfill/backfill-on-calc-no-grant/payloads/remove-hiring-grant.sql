-- Simulates a learner stored on our calculation before 10.2 went live: held in Earnings, but with no hiring grant.
SET NOCOUNT ON;

DECLARE @GrantsBefore INT = (SELECT COUNT(*)
     FROM [Domain].[ApprenticeshipAdditionalPayment] ap
     INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EarningsProfileId] = ap.[EarningsProfileId]
     INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = p.[EpisodeKey]
     INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
     WHERE l.[Uln] = '11111241' AND ap.[AdditionalPaymentType] = 'EmployerHiringGrant');

DELETE ap
FROM [Domain].[ApprenticeshipAdditionalPayment] ap
INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EarningsProfileId] = ap.[EarningsProfileId]
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = p.[EpisodeKey]
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
WHERE l.[Uln] = '11111241' AND ap.[AdditionalPaymentType] = 'EmployerHiringGrant';

SELECT
    @GrantsBefore AS [GrantsBefore],
    (SELECT COUNT(*)
     FROM [Domain].[ApprenticeshipAdditionalPayment] ap
     INNER JOIN [Domain].[ApprenticeshipEarningsProfile] p ON p.[EarningsProfileId] = ap.[EarningsProfileId]
     INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = p.[EpisodeKey]
     INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
     WHERE l.[Uln] = '11111241' AND ap.[AdditionalPaymentType] = 'EmployerHiringGrant') AS [GrantsAfter];
