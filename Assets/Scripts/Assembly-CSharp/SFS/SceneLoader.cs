using System;
using System.Collections;
using ModLoader.Helpers;
using SFS.Builds;
using SFS.Career;
using SFS.Platform;
using SFS.UI;
using SFS.World;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace SFS
{
	public class SceneLoader : MonoBehaviour
	{
		[Serializable]
		public class Settings
		{
			public string openShop;

			public bool askBuildNew;

			public bool launch;
		}

		private static bool isSplashScreenShown = false;

		// Mobile scene variants are preferred when present in Build Settings. This
        // decompiled project currently ships only *_PC scenes, so Android safely
        // falls back to the original PC scenes instead of loading missing scenes.
        private static string BaseSceneNameWithPlatform => ResolveSceneVariant(BaseSceneName);

		[Header("SplashScreen")]
		public GameObject splashScreenGameObject;

		[Space(10f)]
		public Camera loadingCamera;

		public Settings sceneSettings = new Settings();

		public bool isUnloading;

		private bool loading;

		private static bool firstLoad = true;

		public Action onSceneUnload_Once;

		private static string BaseSceneName => "Base";

		private static string HomeSceneName => "Home";

		private static string HubSceneName => "Hub";

		private static string BuildSceneName => "Build";

		private static string WorldSceneName => "World";

		[RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
		private static void Initialize()
		{
			Application.backgroundLoadingPriority = ThreadPriority.Low;
			bool flag = false;
			for (int i = 0; i < SceneManager.sceneCount; i++)
			{
				flag = SceneManager.GetSceneAt(i).name == BaseSceneNameWithPlatform;
				if (flag)
				{
					break;
				}
			}
			if (!flag)
			{
				SceneManager.LoadScene(BaseSceneNameWithPlatform, LoadSceneMode.Additive);
			}
		}

		private void OnEnable()
		{
			SceneManager.sceneLoaded += delegate(Scene scene, LoadSceneMode _)
			{
				if (scene.name != BaseSceneNameWithPlatform)
				{
					SceneManager.SetActiveScene(scene);
				}
			};
			if (!isSplashScreenShown)
			{
				StartCoroutine(ShowSplashScreenIE());
			}
			if (firstLoad)
			{
				SceneHelper.OnHomeSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				SceneHelper.OnSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				firstLoad = false;
			}
		}

		private void OnApplicationQuit()
		{
			isUnloading = true;
		}

		private IEnumerator ShowSplashScreenIE()
		{
			isSplashScreenShown = true;
			if (!(splashScreenGameObject == null))
			{
				splashScreenGameObject.SetActive(value: true);
				float time = 5f;
				yield return new WaitForSecondsRealtime(time);
				splashScreenGameObject.SetActive(value: false);
			}
		}

		public void LoadHomeScene(string openShop)
		{
			Base.worldBase.ExitWorld();
			LoadScene(HomeSceneName, new Settings
			{
				openShop = openShop
			});
		}

		public void LoadHubScene()
		{
			LoadScene(HubSceneName, new Settings());
		}

		public void LoadBuildScene(bool askBuildNew)
		{
			LoadScene(BuildSceneName, new Settings
			{
				askBuildNew = askBuildNew
			});
		}

		public void LoadWorldScene(bool launch = false)
		{
			LoadScene(WorldSceneName, new Settings
			{
				launch = launch
			});
		}

		private void LoadScene(string sceneName, Settings sceneSettings)
		{
			if (!loading)
			{
				onSceneUnload_Once?.Invoke();
				onSceneUnload_Once = null;
				this.sceneSettings = sceneSettings;
				StartCoroutine(LoadSceneAsync(ResolveSceneVariant(sceneName)));
			}
		}

		private IEnumerator LoadSceneAsync(string sceneName)
		{
			loading = true;
			Menu.loading.Open();
			Base.sound.Clear3DSounds();
			loadingCamera.enabled = true;
			isUnloading = true;
			SceneHelper.OnSceneUnloaded?.Invoke(SceneManager.GetActiveScene());
			switch (GetSceneBaseName(SceneManager.GetActiveScene().name))
			{
			case "Home":
				SceneHelper.OnHomeSceneUnloaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "Build":
				SceneHelper.OnBuildSceneUnloaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "Hub":
				SceneHelper.OnHubSceneUnloaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "World":
				SceneHelper.OnWorldSceneUnloaded?.Invoke(SceneManager.GetActiveScene());
				break;
			}
			AsyncOperation asyncUnload = SceneManager.UnloadSceneAsync(SceneManager.GetActiveScene());
			while (!asyncUnload.isDone)
			{
				yield return null;
			}
			isUnloading = false;
			AsyncOperation asyncLoad = SceneManager.LoadSceneAsync(sceneName, LoadSceneMode.Additive);
			while (!asyncLoad.isDone)
			{
				yield return null;
			}
			loadingCamera.enabled = false;
			Menu.loading.Close();
			loading = false;
			SceneHelper.OnSceneLoaded?.Invoke(SceneManager.GetActiveScene());
			switch (GetSceneBaseName(sceneName))
			{
			case "Home":
				SceneHelper.OnHomeSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "Build":
				SceneHelper.OnBuildSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "Hub":
				SceneHelper.OnHubSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				break;
			case "World":
				SceneHelper.OnWorldSceneLoaded?.Invoke(SceneManager.GetActiveScene());
				break;
			}
		}

        private static string ResolveSceneVariant(string sceneName)
        {
            string preferred = sceneName + "_" + PlatformManager.current;
            if (Application.CanStreamedLevelBeLoaded(preferred))
                return preferred;

            string pcFallback = sceneName + "_" + PlatformType.PC;
            if (Application.CanStreamedLevelBeLoaded(pcFallback))
                return pcFallback;

            // Preserve the preferred name in the eventual Unity error message.
            return preferred;
        }

        private static string GetSceneBaseName(string sceneName)
        {
            if (sceneName.EndsWith("_PC", StringComparison.Ordinal))
                return sceneName.Substring(0, sceneName.Length - 3);
            if (sceneName.EndsWith("_Mobile", StringComparison.Ordinal))
                return sceneName.Substring(0, sceneName.Length - 7);
            return sceneName;
        }

		public static void ExitToMainMenu()
		{
			if (GameManager.main != null)
			{
				GameManager.main.ExitToMainMenu();
			}
			if (BuildManager.main != null)
			{
				BuildManager.main.ExitToHome();
			}
			if (HubManager.main != null)
			{
				HubManager.main.ExitToMainMenu();
			}
		}
	}
}
