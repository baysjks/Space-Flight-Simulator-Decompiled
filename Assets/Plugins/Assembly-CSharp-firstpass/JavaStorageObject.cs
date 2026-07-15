using System;
using JetBrains.Annotations;
using UnityEngine;

public class JavaStorageObject
{
	public readonly AndroidJavaObject javaObj;

	public string Location => javaObj.Call_ThreadSafe<string>("getLocation", Array.Empty<object>());

	public string Path => javaObj.Call_ThreadSafe<string>("getPath", Array.Empty<object>());

	public string Name => javaObj.Call_ThreadSafe<string>("getName", Array.Empty<object>());

	[CanBeNull]
	public IFolder Parent { get; }

	public bool Exists()
	{
		return javaObj.Call_ThreadSafe<bool>("exists", Array.Empty<object>());
	}

	public void Delete()
	{
		javaObj.Call_ThreadSafe("delete");
	}

	public bool IsDirectory()
	{
		return javaObj.Call_ThreadSafe<bool>("isDirectory", Array.Empty<object>());
	}

	public DateTime GetLastModifiedTime()
	{
		return DateTimeOffset.FromUnixTimeMilliseconds(javaObj.Call_ThreadSafe<long>("getLastModifiedTime", Array.Empty<object>())).LocalDateTime;
	}

	public JavaStorageObject(AndroidJavaObject javaObj, [CanBeNull] IFolder parent)
	{
		this.javaObj = javaObj;
		Parent = parent;
	}

	~JavaStorageObject()
	{
		javaObj.Dispose();
	}
}
