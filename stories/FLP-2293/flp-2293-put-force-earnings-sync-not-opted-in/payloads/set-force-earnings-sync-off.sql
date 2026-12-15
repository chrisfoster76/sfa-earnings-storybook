SET NOCOUNT ON;

UPDATE [ApprenticeshipEpisode]
SET [ForceEarningsSync] = 0
WHERE [ApprovalsApprenticeshipId] = 229302;

SELECT [ForceEarningsSync] AS ForceEarningsSync
FROM [ApprenticeshipEpisode]
WHERE [ApprovalsApprenticeshipId] = 229302;
