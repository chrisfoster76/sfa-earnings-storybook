-- S2 for one learner: adds a second to the date of birth so SLD's next PUT reports DateOfBirthChanged and reaches Earnings.
-- Only touches a date of birth with no time part, so a re-run doesn't stack.
SET NOCOUNT ON;

UPDATE [Learner]
SET [DateOfBirth] = DATEADD(SECOND, 1, [DateOfBirth])
WHERE [Uln] = '11111241' AND CAST([DateOfBirth] AS TIME) = '00:00:00';

DECLARE @Nudged INT = @@ROWCOUNT;

SELECT
    @Nudged AS [Nudged],
    (SELECT CONVERT(VARCHAR(19), [DateOfBirth], 120) FROM [Learner] WHERE [Uln] = '11111241') AS [DateOfBirthAfterNudge];
