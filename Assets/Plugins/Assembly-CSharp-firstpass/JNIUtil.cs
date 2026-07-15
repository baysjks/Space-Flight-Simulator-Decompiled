using System;
using System.Runtime.CompilerServices;
using UnityEngine;

public static class JNIUtil
{
	public static bool IsCurrentThreadAttached()
	{
		try
		{
			return AndroidJNI.FindClass("java/lang/Object") != IntPtr.Zero;
		}
		catch (Exception)
		{
			return false;
		}
	}

	public static T Get_ThreadSafe<T>(this AndroidJavaObject obj, string fieldName)
	{
		bool flag = IsCurrentThreadAttached();
		if (!flag)
		{
			AttachJNI();
		}
		T result = obj.Get<T>(fieldName);
		if (!flag)
		{
			AndroidJNI.DetachCurrentThread();
		}
		return result;
	}

	public static T Call_ThreadSafe<T>(this AndroidJavaObject obj, string methodName, params object[] args)
	{
		bool flag = IsCurrentThreadAttached();
		if (!flag)
		{
			AttachJNI();
		}
		T result = obj.Call<T>(methodName, args);
		if (!flag)
		{
			AndroidJNI.DetachCurrentThread();
		}
		return result;
	}

	public static void Call_ThreadSafe(this AndroidJavaObject obj, string methodName, params object[] args)
	{
		bool num = IsCurrentThreadAttached();
		if (!num)
		{
			AttachJNI();
		}
		obj.Call(methodName, args);
		if (!num)
		{
			AndroidJNI.DetachCurrentThread();
		}
	}

	public static T CallStatic_ThreadSafe<T>(this AndroidJavaObject obj, string methodName, params object[] args)
	{
		bool flag = IsCurrentThreadAttached();
		if (!flag)
		{
			AttachJNI();
		}
		T result = obj.CallStatic<T>(methodName, args);
		if (!flag)
		{
			AndroidJNI.DetachCurrentThread();
		}
		return result;
	}

	public static void CallStatic_ThreadSafe(this AndroidJavaObject obj, string methodName, params object[] args)
	{
		bool num = IsCurrentThreadAttached();
		if (!num)
		{
			AttachJNI();
		}
		obj.CallStatic(methodName, args);
		if (!num)
		{
			AndroidJNI.DetachCurrentThread();
		}
	}

	[MethodImpl(MethodImplOptions.AggressiveInlining)]
	private static void AttachJNI()
	{
		AndroidJNI.AttachCurrentThread();
	}
}
