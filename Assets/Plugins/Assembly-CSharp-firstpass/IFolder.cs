public interface IFolder : IStorageObject
{
	IFolder Create();

	IFile GetFileUnsafe(string name);

	IFolder GetFolderUnsafe(string name);

	IStorageObject[] GetChildren();
}
