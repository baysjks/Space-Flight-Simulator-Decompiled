using System;
using System.Collections.Generic;
using UnityEngine;

public class GoogleSignInBridge : MonoBehaviour
{
	public struct Result
	{
		public readonly bool success;

		public readonly string token;

		public readonly string error;

		public Result(bool success, string token, string error)
		{
			this.success = success;
			this.token = token;
			this.error = error;
		}
	}

	public abstract class Bridge
	{
		protected GoogleSignInBridge Owner { get; private set; }

		public void Initialize(GoogleSignInBridge owner)
		{
			Owner = owner;
			DoInitialize();
		}

		protected abstract void DoInitialize();

		public abstract void SignIn(Action<Result> callback);

		public abstract void SignOut();
	}

	public class AndroidBridge : Bridge
	{
		public class SignInCallback : AndroidJavaProxy
		{
			private readonly GoogleSignInBridge bridge;

			private readonly Action<Result> callback;

			public SignInCallback(GoogleSignInBridge bridge, Action<Result> callback)
				: base("com.teamcuriosity.googleauth.GoogleSignInCallback")
			{
				this.bridge = bridge;
				this.callback = callback;
			}

			public void onSuccess(string idToken)
			{
				Result result = new Result(success: true, idToken, null);
				bridge.toRun.Enqueue(delegate
				{
					callback(result);
				});
			}

			public void onError(string message)
			{
				Result result = new Result(success: false, null, message);
				bridge.toRun.Enqueue(delegate
				{
					callback(result);
				});
			}
		}

		private AndroidJavaClass unityPlayer;

		private AndroidJavaObject activity;

		private AndroidJavaClass bridgeClass;

		protected override void DoInitialize()
		{
			unityPlayer = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
			activity = unityPlayer.GetStatic<AndroidJavaObject>("currentActivity");
			bridgeClass = new AndroidJavaClass("com.teamcuriosity.googleauth.GoogleSignInBridge");
		}

		public override void SignIn(Action<Result> callback)
		{
			SignInCallback signInCallback = new SignInCallback(base.Owner, callback);
			bridgeClass.CallStatic_ThreadSafe("signIn", activity, base.Owner.webClientId, signInCallback);
		}

		public override void SignOut()
		{
			bridgeClass.CallStatic_ThreadSafe("signOut", activity);
		}
	}

	public string webClientId = "424065565634-mqge4avh0tp5paj80s27p791dlqcmpq6.apps.googleusercontent.com";

	private static Bridge bridge;

	private Queue<Action> toRun = new Queue<Action>();

	private void Awake()
	{
		if (Application.platform == RuntimePlatform.Android)
		{
			bridge = new AndroidBridge();
		}
		if (bridge != null)
		{
			bridge.Initialize(this);
		}
	}

	private void Update()
	{
		for (int i = 0; i < 10; i++)
		{
			if (toRun.Count == 0)
			{
				break;
			}
			toRun.Dequeue()();
		}
	}

	public static bool IsSupportedPlatform()
	{
		return bridge != null;
	}

	public static void SignIn(Action<Result> callback)
	{
		if (bridge == null)
		{
			throw new Exception("Bridge is not set! Platform is not supported!");
		}
		bridge.SignIn(callback);
	}

	public static void SignOut()
	{
		if (bridge == null)
		{
			throw new Exception("Bridge is not set! Platform is not supported!");
		}
		bridge.SignOut();
	}
}
