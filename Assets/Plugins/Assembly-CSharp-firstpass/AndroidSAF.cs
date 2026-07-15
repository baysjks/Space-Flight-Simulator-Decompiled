using System;
using UnityEngine;

public static class AndroidSAF
{
	private class ActivityResultListener : AndroidJavaProxy
	{
		public delegate void OnActivityResult(int resultCode, AndroidJavaObject intent);

		private OnActivityResult onResult;

		public ActivityResultListener(OnActivityResult onResult)
			: base("com.teamcuriosity.addons.ExtendedUnityActivity$ActivityResultListener")
		{
			this.onResult = onResult;
		}

		private void onActivityResult(int resultCode, AndroidJavaObject intent)
		{
			onResult(resultCode, intent);
		}
	}

	private const int PickFolderCode = 4242;

	private const int ActivityResultOk = -1;

	private const int GrantUriReadPermission = 1;

	private const int GrantUriWritePermission = 2;

	private static AndroidJavaObject unityActivity;

	private static AndroidJavaClass safUtil;

	private static Action<int, AndroidJavaObject> onFolderPicked;

	[RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSplashScreen)]
	private static void Init()
	{
		if (Application.platform == RuntimePlatform.Android)
		{
			unityActivity = new AndroidJavaClass("com.unity3d.player.UnityPlayer").GetStatic<AndroidJavaObject>("currentActivity");
			unityActivity.Call<AndroidJavaObject>("getContentResolver", Array.Empty<object>());
			safUtil = new AndroidJavaClass("com.teamcuriosity.addons.SafUtil");
			unityActivity.Call("registerActivityResultListener", 4242, new ActivityResultListener(OnActivityResult));
		}
		static void OnActivityResult(int resultCode, AndroidJavaObject intent)
		{
			onFolderPicked?.Invoke(resultCode, intent);
		}
	}

	public static void RequestPickFolder(Action<bool, string> callback)
	{
		using (AndroidJavaObject androidJavaObject = new AndroidJavaObject("android.content.Intent", "android.intent.action.OPEN_DOCUMENT_TREE"))
		{
			using (AndroidJavaClass androidJavaClass = new AndroidJavaClass("android.content.Intent"))
			{
				string text = androidJavaClass.GetStatic<string>("CATEGORY_DEFAULT");
				androidJavaObject.Call<AndroidJavaObject>("addCategory", new object[1] { text });
			}
			onFolderPicked = (Action<int, AndroidJavaObject>)Delegate.Combine(onFolderPicked, new Action<int, AndroidJavaObject>(OnFolderPicked));
			unityActivity.Call("startActivityForResult", androidJavaObject, 4242);
		}
		void OnFolderPicked(int result, AndroidJavaObject intent)
		{
			onFolderPicked = (Action<int, AndroidJavaObject>)Delegate.Remove(onFolderPicked, new Action<int, AndroidJavaObject>(OnFolderPicked));
			if (result != -1)
			{
				callback(arg1: false, null);
			}
			else
			{
				AndroidJavaObject androidJavaObject2 = intent.Call<AndroidJavaObject>("getData", Array.Empty<object>());
				if (androidJavaObject2 == null)
				{
					callback(arg1: false, null);
				}
				else
				{
					int num = 3;
					unityActivity.Call<AndroidJavaObject>("getContentResolver", Array.Empty<object>()).Call("takePersistableUriPermission", androidJavaObject2, num);
					callback(arg1: true, intent.Call<string>("getDataString", Array.Empty<object>()));
				}
			}
		}
	}

	public static bool IsValidUri(string uri)
	{
		return safUtil.CallStatic<bool>("isValidUri", new object[1] { uri });
	}

	public static IFolder GetRoot(string uri)
	{
		return new SafFolder(new JavaStorageObject(safUtil.CallStatic<AndroidJavaObject>("getStorageFolder", new object[1] { uri }), null));
	}
}
