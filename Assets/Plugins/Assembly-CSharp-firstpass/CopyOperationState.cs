public class CopyOperationState
{
	public enum State
	{
		Preparing = 0,
		CreatingFolders = 1,
		CopyingFiles = 2,
		Done = 3
	}

	public State state;

	public float totalOperationCount;

	public float completedOperationCount;

	public float Progress => completedOperationCount / totalOperationCount;
}
