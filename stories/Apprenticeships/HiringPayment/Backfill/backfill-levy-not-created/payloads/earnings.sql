-- This ULN in Earnings: how many learnings are held
SELECT COUNT(*) AS [Learnings]
FROM [Domain].[ApprenticeshipLearning]
WHERE [Uln] = '11111245'
