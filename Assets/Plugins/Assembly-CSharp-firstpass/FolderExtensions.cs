using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using Cysharp.Threading.Tasks;

public static class FolderExtensions
{
	public static void Copy(this IFolder folder, IFolder newFolder)
	{
		newFolder.Create();
		IStorageObject[] children = folder.GetChildren();
		foreach (IStorageObject storageObject in children)
		{
			if (!(storageObject is IFile file))
			{
				if (storageObject is IFolder folder2)
				{
					folder2.Copy(newFolder.GetFolderUnsafe(folder2.Name));
				}
			}
			else
			{
				file.Copy(newFolder.GetFileUnsafe(file.Name));
			}
		}
	}

	public static void Move(this IFolder folder, IFolder newFolder)
	{
		newFolder.Create();
		folder.Copy(newFolder);
		folder.Delete();
	}

	public static async UniTask CopyAsync(this IFolder folder, IFolder newFolder, CopyOperationState state = null)
	{
		if (state == null)
		{
			state = new CopyOperationState();
		}
		List<(IFile oldFile, IFile newFile)> files = new List<(IFile, IFile)>();
		List<IFolder> folders = new List<IFolder>();
		await Task.Run(delegate
		{
			Discover(folder, newFolder);
			state.totalOperationCount = files.Count + folders.Count;
		}).ContinueWith(delegate
		{
			state.state = CopyOperationState.State.CreatingFolders;
			Parallel.ForEach(folders, delegate(IFolder _folder)
			{
				_folder.Create();
				state.completedOperationCount += 1f;
			});
			state.state = CopyOperationState.State.CopyingFiles;
			Parallel.ForEach(files, delegate((IFile oldFile, IFile newFile) fileTuple)
			{
				fileTuple.oldFile.Copy(fileTuple.newFile);
				state.completedOperationCount += 1f;
			});
			state.state = CopyOperationState.State.Done;
		});
		void Discover(IFolder oldCurrent, IFolder newCurrent)
		{
			IStorageObject[] children = oldCurrent.GetChildren();
			foreach (IStorageObject storageObject in children)
			{
				if (storageObject is IFile file)
				{
					files.Add((file, newCurrent.GetFile(file.Name)));
				}
				else if (storageObject is IFolder folder2)
				{
					IFolder folder3 = newCurrent.GetFolder(folder2.Name);
					folders.Add(folder3);
					Discover(folder2, folder3);
				}
			}
		}
	}

	public static IFolder GetFolder(this IFolder folder, string path)
	{
		if (folder == null)
		{
			throw new Exception("Folder is null");
		}
		if (!path.Contains("/"))
		{
			return folder.GetFolderUnsafe(path);
		}
		path = path.Replace("\\", "/");
		path = path.TrimStart('/').TrimEnd('/');
		string[] array = path.Split('/');
		IFolder folder2 = folder;
		string[] array2 = array;
		foreach (string text in array2)
		{
			if (!string.IsNullOrWhiteSpace(text))
			{
				folder2 = ((!(text == "..")) ? folder2.GetFolderUnsafe(text) : folder2.Parent);
			}
		}
		return folder2;
	}

	public static IFile GetFile(this IFolder folder, string path)
	{
		if (folder == null)
		{
			throw new Exception("Folder is null");
		}
		if (!path.Contains("/"))
		{
			return folder.GetFileUnsafe(path);
		}
		IFolder folder2 = folder;
		string directoryName = Path.GetDirectoryName(path);
		if (!string.IsNullOrWhiteSpace(directoryName))
		{
			folder2 = folder.GetFolder(directoryName);
		}
		string fileName = Path.GetFileName(path);
		return folder2.GetFileUnsafe(fileName);
	}

	public static IEnumerable<IFolder> GetFolders(this IFolder folder, bool recursive = false)
	{
		foreach (IStorageObject item in folder.EnumerateChildren(recursive))
		{
			if (item is IFolder folder2)
			{
				yield return folder2;
			}
		}
	}

	public static IEnumerable<IFile> GetFiles(this IFolder folder, bool recursive = false)
	{
		foreach (IStorageObject item in folder.EnumerateChildren(recursive))
		{
			if (item is IFile file)
			{
				yield return file;
			}
		}
	}

	public static IEnumerable<IStorageObject> EnumerateChildren(this IFolder folder, bool recursive = false)
	{
		IStorageObject[] children = folder.GetChildren();
		foreach (IStorageObject storageObj in children)
		{
			yield return storageObj;
			if (!recursive || !(storageObj is IFolder folder2))
			{
				continue;
			}
			foreach (IStorageObject item in folder2.EnumerateChildren(recursive: true))
			{
				yield return item;
			}
		}
	}
}
