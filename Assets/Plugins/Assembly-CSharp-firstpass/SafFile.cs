using System;

public class SafFile : IFile, IStorageObject
{
	private readonly JavaStorageObject storageObj;

	public string Location => storageObj.Location;

	public string Path => storageObj.Path;

	public string Name => storageObj.Name;

	public IFolder Parent => storageObj.Parent;

	public SafFile(JavaStorageObject storageObj)
	{
		this.storageObj = storageObj;
	}

	public bool Exists()
	{
		return storageObj.Exists();
	}

	public void Delete()
	{
		storageObj.Delete();
	}

	public DateTime GetLastModifiedTime()
	{
		return storageObj.GetLastModifiedTime();
	}

	public long GetSize()
	{
		return storageObj.javaObj.Call_ThreadSafe<long>("getSize", Array.Empty<object>());
	}

	public void Copy(IFile newLocation)
	{
		newLocation.WriteBytes(ReadBytes());
	}

	public byte[] ReadBytes()
	{
		sbyte[] array = storageObj.javaObj.Call_ThreadSafe<sbyte[]>("readBytes", Array.Empty<object>());
		byte[] array2 = new byte[array.Length];
		for (int i = 0; i < array.Length; i++)
		{
			array2[i] = (byte)array[i];
		}
		return array2;
	}

	public void WriteBytes(byte[] data)
	{
		CreateOrGetDocument();
		sbyte[] array = new sbyte[data.Length];
		for (int i = 0; i < data.Length; i++)
		{
			array[i] = (sbyte)data[i];
		}
		storageObj.javaObj.Call_ThreadSafe("writeBytes", array);
	}

	public void AppendBytes(byte[] data)
	{
		CreateOrGetDocument();
		sbyte[] array = new sbyte[data.Length];
		for (int i = 0; i < data.Length; i++)
		{
			array[i] = (sbyte)data[i];
		}
		storageObj.javaObj.Call_ThreadSafe("appendBytes", array);
	}

	private void CreateOrGetDocument()
	{
		lock (SafSynchronization.lockObject)
		{
			storageObj.javaObj.Call_ThreadSafe("createOrGetDocument");
		}
	}
}
