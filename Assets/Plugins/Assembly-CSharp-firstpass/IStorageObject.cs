using System;

public interface IStorageObject
{
	string Location { get; }

	string Path { get; }

	string Name { get; }

	IFolder Parent { get; }

	bool Exists();

	void Delete();

	DateTime GetLastModifiedTime();
}
