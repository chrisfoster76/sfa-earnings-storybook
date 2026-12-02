namespace SFA.DAS.CommitmentsV2.Messages.Events;

// Local copy of Approvals' event (das-commitments), shaped as Learning's copy.
public class LearningChangeRejectedEvent : LearningChangeEvent
{
    public string Reason { get; set; }
}
