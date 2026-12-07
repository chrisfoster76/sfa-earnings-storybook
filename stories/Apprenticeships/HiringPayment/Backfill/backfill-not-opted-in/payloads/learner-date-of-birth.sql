-- This learner's date of birth in Learning
SELECT CONVERT(VARCHAR(19), [DateOfBirth], 120) AS [DateOfBirth]
FROM [Learner]
WHERE [Uln] = '11111242'
