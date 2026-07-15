using System;
using UnityEngine;

public class SafFolder : IFolder, IStorageObject
{
	private readonly JavaStorageObject storageObj;

	public string Location => storageObj.Location;

	public string Path => storageObj.Path;

	public string Name => storageObj.Name;

	public IFolder Parent
	{
		get
		{
			if (storageObj.Parent == null)
			{
				throw new Exception("Trying to navigate outside SAF tree!\nMeaning: you're getting the parent of a folder outside the allowed root.");
			}
			return storageObj.Parent;
		}
	}

	public SafFolder(JavaStorageObject storageObj)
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

	public IFolder Create()
	{
		lock (SafSynchronization.lockObject)
		{
			storageObj.javaObj.Call_ThreadSafe("create");
			return this;
		}
	}

	public IFile GetFileUnsafe(string name)
	{
		return new SafFile(new JavaStorageObject(storageObj.javaObj.Call_ThreadSafe<AndroidJavaObject>("getFile", new object[1] { name }), this));
	}

	public IFolder GetFolderUnsafe(string name)
	{
		return new SafFolder(new JavaStorageObject(storageObj.javaObj.Call_ThreadSafe<AndroidJavaObject>("getFolder", new object[1] { name }), this));
	}

	public IStorageObject[] GetChildren()
	{
		AndroidJavaObject[] array = storageObj.javaObj.Call_ThreadSafe<AndroidJavaObject[]>("getChildren", Array.Empty<object>());
		IStorageObject[] array2 = new IStorageObject[array.Length];
		for (int i = 0; i < array.Length; i++)
		{
			JavaStorageObject javaStorageObject = new JavaStorageObject(array[i], this);
			int num = i;
			IStorageObject storageObject2;
			if (!javaStorageObject.IsDirectory())
			{
				IStorageObject storageObject = new SafFile(javaStorageObject);
				storageObject2 = storageObject;
			}
			else
			{
				IStorageObject storageObject = new SafFolder(javaStorageObject);
				storageObject2 = storageObject;
			}
			array2[num] = storageObject2;
		}
		return array2;
	}
}
