using System;
using System.IO;

public class DefaultFile : IFile, IStorageObject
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

	public DefaultFile(string path, DefaultFolder parent = null)
	{
		Location = (Path = path);
		this.parent = parent;
	}

	public bool Exists()
	{
		return File.Exists(Path);
	}

	public void Delete()
	{
		if (Exists())
		{
			File.Delete(Path);
		}
	}

	public DateTime GetLastModifiedTime()
	{
		return new FileInfo(Path).LastWriteTime;
	}

	public long GetSize()
	{
		return new FileInfo(Path).Length;
	}

	public byte[] ReadBytes()
	{
		return File.ReadAllBytes(Path);
	}

	public void WriteBytes(byte[] data)
	{
		parent.Create();
		File.WriteAllBytes(Path, data);
	}

	public void AppendBytes(byte[] data)
	{
		parent.Create();
		using Stream stream = File.Open(Path, FileMode.Append);
		stream.Write(data, 0, data.Length);
	}

	public void Copy(IFile newLocation)
	{
		newLocation.WriteBytes(ReadBytes());
	}
}
