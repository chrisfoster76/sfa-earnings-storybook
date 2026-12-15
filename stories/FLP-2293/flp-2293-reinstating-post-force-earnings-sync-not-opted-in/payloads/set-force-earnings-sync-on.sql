SET NOCOUNT ON;

UPDATE [ApprenticeshipEpisode]
SET [ForceEarningsSync] = 1
WHERE [ApprovalsApprenticeshipId] = 229303;

SELECT [ForceEarningsSync] AS ForceEarningsSync
FROM [ApprenticeshipEpisode]
WHERE [ApprovalsApprenticeshipId] = 229303;
