-- The changes Learning recorded for this learner's PUT: the ref, and nothing that would reach Earnings on its own
-- (the outer API's HasOnProgrammeUpdate list, without LearnerRef), so only R1 can send the on-programme PUT
WITH [Updates] AS (
    SELECT h.[Changes]
    FROM [History].[ApprenticeshipLearningHistory] h
    INNER JOIN [ApprenticeshipEpisode] ae ON ae.[LearningKey] = h.[LearningKey]
    WHERE ae.[ApprovalsApprenticeshipId] = 800144
      AND h.[Operation] = 'Updated'
)
SELECT
    (SELECT COUNT(*) FROM [Updates]) AS [Updates],
    (SELECT COUNT(*) FROM [Updates] u CROSS APPLY OPENJSON(u.[Changes]) c WHERE c.[value] = 'LearnerRef') AS [LearnerRefChanges],
    (SELECT COUNT(*) FROM [Updates] u CROSS APPLY OPENJSON(u.[Changes]) c
     WHERE c.[value] IN ('ExpectedEndDate', 'CompletionDate', 'Withdrawal', 'ReverseWithdrawal', 'Reinstated',
                         'BreakInLearningStarted', 'BreakInLearningRemoved', 'BreaksInLearningUpdated', 'Prices',
                         'StartDate', 'DateOfBirthChanged', 'Care', 'AchievementDateChanged', 'OnprogrammeLearningSupport')) AS [OtherOnProgrammeChanges]
