using System.Collections.Generic;
using UnityEngine;

namespace SFS.Platform
{
    public class PlatformManager : MonoBehaviour
    {
        // Runtime platform is detected on-device. The PC editor remains PC unless
        // the project is actually running on a mobile runtime.
        public static PlatformType current => Application.isMobilePlatform
            ? PlatformType.Mobile
            : PlatformType.PC;

        public List<PlatformSpecific> allPlatformSpecific;

        private void Awake()
        {
            if (allPlatformSpecific == null)
                return;

            PlatformType activePlatform = current;
            foreach (PlatformSpecific item in allPlatformSpecific)
            {
                if (item == null || item.affiliatedGameObject == null)
                    continue;

                bool active = item.platformType == activePlatform;
                foreach (GameObject target in item.affiliatedGameObject)
                {
                    if (target != null)
                        target.SetActive(active);
                }
            }
        }
    }
}
