SELECT
    COUNT(CASE WHEN [EventType] = 'LearnerDataEvent' AND JSON_VALUE([Payload], '$.ULN') = '44444603' AND JSON_VALUE([Payload], '$.AgreementId') = '456' THEN 1 END) AS [LearnerDataEventsForAgreement456]
FROM [dbo].[ReceivedEvents]
WHERE [Environment] = 'local'
