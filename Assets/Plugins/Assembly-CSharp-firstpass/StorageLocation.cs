using System.IO;
using System.Threading;
using UnityEngine;

public class StorageLocation
{
	private readonly string path;

	private readonly string prefsKey;

	private IFolder folder;

	public static IFolder DataPath { get; private set; }

	public static IFolder PersistentDataPath { get; private set; }

	public StorageLocation(string name, IFolder folder)
		: this(name, folder.Path)
	{
	}

	public StorageLocation(string name, string path)
	{
		this.path = Path.GetFullPath(path.Replace("\\", "/"));
		prefsKey = "AndroidSafUri:" + name;
		UpdateStorageDirectory();
	}

	public IFolder GetFolder()
	{
		return folder;
	}

	public IFolder GetTargetedFolderUnsafe()
	{
		if (Application.platform != RuntimePlatform.Android)
		{
			return new DefaultFolder(path);
		}
		string text = PlayerPrefs.GetString(prefsKey, "unused");
		if (text == "unused")
		{
			return new DefaultFolder(path);
		}
		return AndroidSAF.GetRoot(text);
	}

	public StorageState GetStorageState()
	{
		if (Application.platform != RuntimePlatform.Android)
		{
			return StorageState.DefaultStorage;
		}
		string text = PlayerPrefs.GetString(prefsKey, "unused");
		if (text == "unused")
		{
			return StorageState.DefaultStorage;
		}
		if (!AndroidSAF.IsValidUri(text))
		{
			return StorageState.LostFolderAccess;
		}
		return StorageState.UsingSAF;
	}

	public void OpenFolderPicker(OnFolderPicked onFolderSelected)
	{
		if (Application.platform != RuntimePlatform.Android)
		{
			return;
		}
		IFolder oldFolder = GetTargetedFolderUnsafe();
		bool hasOldFolderAccess = GetStorageState() != StorageState.LostFolderAccess;
		SynchronizationContext ctx = SynchronizationContext.Current;
		AndroidSAF.RequestPickFolder(delegate(bool result, string uri)
		{
			ctx.Post(delegate
			{
				if (!result)
				{
					onFolderSelected?.Invoke(PickFolderResult.Canceled, null, hasOldFolderAccess: false);
				}
				else
				{
					string text = PlayerPrefs.GetString(prefsKey, "unused");
					bool flag = text != "unused" && uri != text;
					PlayerPrefs.SetString(prefsKey, uri);
					UpdateStorageDirectory();
					onFolderSelected?.Invoke((!flag) ? PickFolderResult.FirstOrSame : PickFolderResult.OtherFolder, oldFolder, hasOldFolderAccess);
				}
			}, null);
		});
	}

	private void UpdateStorageDirectory()
	{
		folder = new DefaultFolder(path);
		if (Application.platform == RuntimePlatform.Android)
		{
			string text = PlayerPrefs.GetString(prefsKey, "unused");
			if (!(text == "unused") && AndroidSAF.IsValidUri(text))
			{
				folder = AndroidSAF.GetRoot(text);
			}
		}
	}

	[RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
	private static void Init()
	{
		DataPath = new DefaultFolder(Application.dataPath);
		PersistentDataPath = new DefaultFolder(Application.persistentDataPath);
	}
}
