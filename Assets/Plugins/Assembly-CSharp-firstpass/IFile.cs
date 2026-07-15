public interface IFile : IStorageObject
{
	long GetSize();

	void Copy(IFile newLocation);

	byte[] ReadBytes();

	void WriteBytes(byte[] data);

	void AppendBytes(byte[] data);
}
