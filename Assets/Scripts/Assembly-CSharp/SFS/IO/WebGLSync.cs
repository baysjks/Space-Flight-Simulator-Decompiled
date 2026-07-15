using System.Runtime.InteropServices;
using UnityEngine;

namespace SFS.IO
{
    public static class WebGLSync
    {
#if UNITY_WEBGL && !UNITY_EDITOR
        [DllImport("__Internal")]
        private static extern void SyncIndexedDB();
#endif

        public static void Sync()
        {
#if UNITY_WEBGL && !UNITY_EDITOR
            SyncIndexedDB();
#endif
        }
    }
}