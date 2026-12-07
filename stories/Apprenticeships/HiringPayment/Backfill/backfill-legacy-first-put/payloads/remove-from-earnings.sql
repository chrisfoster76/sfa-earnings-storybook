-- Simulates a learner approved before 10.2 went live: Earnings never stored them.
-- Deletes this ULN's apprenticeships from the Earnings DB only; Learning is untouched.
SET NOCOUNT ON;

DECLARE @HeldBefore INT = (SELECT COUNT(*) FROM [Domain].[ApprenticeshipLearning] WHERE [Uln] = '11111240');

DECLARE @Profiles TABLE ([EarningsProfileId] UNIQUEIDENTIFIER);
INSERT INTO @Profiles
SELECT p.[EarningsProfileId]
FROM [Domain].[ApprenticeshipEarningsProfile] p
INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = p.[EpisodeKey]
INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey]
WHERE l.[Uln] = '11111240';

DELETE i FROM [Domain].[EnglishAndMathsInstalment] i INNER JOIN [Domain].[EnglishAndMaths] em ON em.[Key] = i.[EnglishAndMathsKey] WHERE em.[EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE pil FROM [Domain].[EnglishAndMathsPeriodInLearning] pil INNER JOIN [Domain].[EnglishAndMaths] em ON em.[Key] = pil.[EnglishAndMathsKey] WHERE em.[EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE ap FROM [Domain].[EnglishAndMathsAdditionalPayment] ap INNER JOIN [Domain].[EnglishAndMaths] em ON em.[Key] = ap.[EnglishAndMathsKey] WHERE em.[EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE FROM [Domain].[EnglishAndMaths] WHERE [EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE FROM [Domain].[ApprenticeshipInstalment] WHERE [EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE FROM [Domain].[ApprenticeshipAdditionalPayment] WHERE [EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE FROM [History].[ApprenticeshipEarningsProfileHistory] WHERE [EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);
DELETE FROM [Domain].[ApprenticeshipEarningsProfile] WHERE [EarningsProfileId] IN (SELECT [EarningsProfileId] FROM @Profiles);

DELETE ep FROM [Domain].[ApprenticeshipEpisodePrice] ep INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = ep.[EpisodeKey] INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey] WHERE l.[Uln] = '11111240';
DELETE pil FROM [Domain].[ApprenticeshipPeriodInLearning] pil INNER JOIN [Domain].[ApprenticeshipEpisode] e ON e.[Key] = pil.[EpisodeKey] INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey] WHERE l.[Uln] = '11111240';
DELETE e FROM [Domain].[ApprenticeshipEpisode] e INNER JOIN [Domain].[ApprenticeshipLearning] l ON l.[LearningKey] = e.[LearningKey] WHERE l.[Uln] = '11111240';
DELETE FROM [Domain].[ApprenticeshipLearning] WHERE [Uln] = '11111240';

SELECT
    @HeldBefore AS [HeldBefore],
    (SELECT COUNT(*) FROM [Domain].[ApprenticeshipLearning] WHERE [Uln] = '11111240') AS [HeldAfter];
