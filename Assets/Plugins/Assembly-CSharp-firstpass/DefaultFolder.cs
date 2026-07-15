using System;
using System.Collections.Generic;
using System.IO;

public class DefaultFolder : IFolder, IStorageObject
{
	private DefaultFolder parent;

	public string Location { get; }

	public string Path { get; }

	public string Name => System.IO.Path.GetFileName(Path);

	public string Mime => null;

	public IFolder Parent
	{
		get
		{
			if (parent != null)
			{
				return parent;
			}
			string directoryName = System.IO.Path.GetDirectoryName(Path);
			parent = (string.IsNullOrWhiteSpace(directoryName) ? null : new DefaultFolder(directoryName));
			return parent;
		}
	}

	public DefaultFolder(string path, DefaultFolder parent = null)
	{
		Location = (Path = path);
		this.parent = parent;
	}

	public bool Exists()
	{
		return Directory.Exists(Path);
	}

	public void Delete()
	{
		if (Exists())
		{
			Directory.Delete(Path, recursive: true);
		}
	}

	public DateTime GetLastModifiedTime()
	{
		return new DirectoryInfo(Path).LastWriteTime;
	}

	public IFolder Create()
	{
		Directory.CreateDirectory(Path);
		return this;
	}

	public IFile GetFileUnsafe(string name)
	{
		return new DefaultFile(Path + "/" + name, this);
	}

	public IFolder GetFolderUnsafe(string name)
	{
		return new DefaultFolder(Path + "/" + name);
	}

	public IStorageObject[] GetChildren()
	{
		List<IStorageObject> list = new List<IStorageObject>();
		foreach (string item in Directory.EnumerateFiles(Path))
		{
			list.Add(new DefaultFile(item, this));
		}
		foreach (string item2 in Directory.EnumerateDirectories(Path))
		{
			list.Add(new DefaultFolder(item2, this));
		}
		return list.ToArray();
	}
}
