using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using SFS.Builds;
using SFS.Logs;
using SFS.Stats;
using SFS.UI;
using SFS.World;
using UnityEngine;

namespace SFS.WorldBase
{
	public class SavingCache : MonoBehaviour
	{
		public class Data<T>
		{
			public Thread thread;

			public (bool success, T data, string log) result;

			public static Data<T> Cache(T data, bool cache)
			{
				if (!cache)
				{
					return null;
				}
				return new Data<T>
				{
					result = (success: true, data: data, log: null)
				};
			}

			public void JoinThread()
			{
				if (thread != null && thread.IsAlive)
				{
					thread.Join();
				}
			}
		}

		public static SavingCache main;

		private Data<Blueprint> buildPersistent;

		private WorldSave revertToLaunch;

		private Data<WorldSave> worldPersistent;

		private void Awake()
		{
			main = this;
		}

		public void SaveBuildPersistent(Blueprint new_BuildPersistent, bool cache)
		{
			buildPersistent = Data<Blueprint>.Cache(new_BuildPersistent, cache);
			string version = Application.version;
			if (!TryGetPaths("SaveBuildPersistent", out var paths))
			{
				return;
			}
			IFolder path = paths.buildPersistentPath;
			SaveAsync(delegate
			{
				Blueprint.Save(path, new_BuildPersistent, version);
			});
		}

		public void SaveWorldPersistent(WorldSave new_WorldPersistent, bool cache, bool saveRocketsAndBranches, bool addToRevert, bool deleteRevert)
		{
			new_WorldPersistent = GetCopy(new_WorldPersistent);
			worldPersistent = Data<WorldSave>.Cache(new_WorldPersistent, cache);
			if (!TryGetPaths("SaveWorldPersistent", out var paths))
			{
				return;
			}
			IFolder path = paths.worldPersistentPath;
			bool isCareer = Base.worldBase != null && Base.worldBase.IsCareer;
			SaveAsync(delegate
			{
				if (deleteRevert)
				{
					Revert.DeleteAll();
				}
				WorldSave.Save(path, saveRocketsAndBranches, new_WorldPersistent, isCareer);
				if (addToRevert)
				{
					Revert.AddToStack(new_WorldPersistent, isCareer);
				}
			});
		}

		public void SaveRevertToLaunch(WorldSave new_RevertToLaunch, bool cache)
		{
			new_RevertToLaunch = GetCopy(new_RevertToLaunch);
			revertToLaunch = (cache ? new_RevertToLaunch : null);
			if (!TryGetPaths("SaveRevertToLaunch", out var paths))
			{
				return;
			}
			IFolder path = paths.revertLaunchPath;
			bool isCareer = Base.worldBase != null && Base.worldBase.IsCareer;
			SaveAsync(delegate
			{
				WorldSave.Save(path, saveRocketsAndBranches: true, new_RevertToLaunch, isCareer);
			});
		}

		public static void SaveAsync(Action save)
		{
			if (save != null)
			{
				new Thread(save.Invoke).Start();
			}
		}

		private static bool TryGetPaths(string caller, out WorldReference paths)
		{
			paths = Base.worldBase?.paths;
			if (paths == null)
			{
				Debug.LogWarning(caller + ": world paths not set");
				return false;
			}
			return true;
		}

		public void UpdateWorldPersistent(Action<WorldSave> a)
		{
			if (worldPersistent != null && worldPersistent.result.data != null)
			{
				a(worldPersistent.result.data);
			}
		}

		public bool TryLoadBuildPersistent(I_MsgLogger logger, out Blueprint buildPersistent, bool eraseCache)
		{
			Preload_BlueprintPersistent();
			this.buildPersistent.JoinThread();
			if (this.buildPersistent.result.log != null)
			{
				logger.Log(this.buildPersistent.result.log);
			}
			buildPersistent = this.buildPersistent.result.data;
			bool item = this.buildPersistent.result.success;
			if (eraseCache)
			{
				this.buildPersistent = null;
			}
			return item;
		}

		public void Preload_BlueprintPersistent()
		{
			if (buildPersistent != null)
			{
				return;
			}
			if (!TryGetPaths("Preload_BlueprintPersistent", out var paths))
			{
				buildPersistent = new Data<Blueprint>
				{
					result = (success: false, data: null, log: "World paths not set")
				};
				return;
			}
			IFolder path = paths.buildPersistentPath;
			MsgCollector logger = new MsgCollector();
			buildPersistent = new Data<Blueprint>();
			buildPersistent.thread = new Thread((ThreadStart)delegate
			{
				if (path.Exists() && Blueprint.TryLoad(path, logger, out var blueprint))
				{
					buildPersistent.result = (success: true, data: blueprint, log: (logger.msg.Length > 0) ? logger.msg.ToString() : null);
				}
				else
				{
					buildPersistent.result = (success: false, data: null, log: null);
				}
			});
			buildPersistent.thread.Start();
		}

		public WorldSave LoadWorldPersistent(I_MsgLogger logger, bool needsRocketsAndBranches, bool eraseCache)
		{
			Preload_WorldPersistent(needsRocketsAndBranches);
			worldPersistent.JoinThread();
			if (worldPersistent.result.log != null)
			{
				logger.Log(worldPersistent.result.log);
			}
			WorldSave item = worldPersistent.result.data;
			if (eraseCache)
			{
				worldPersistent = null;
			}
			return GetCopy(item);
		}

		public void Preload_WorldPersistent(bool needsRocketsAndBranches)
		{
			if (worldPersistent != null && (!needsRocketsAndBranches || (worldPersistent.result.data.rockets != null && worldPersistent.result.data.branches != null)))
			{
				return;
			}
			if (!TryGetPaths("Preload_WorldPersistent", out var paths))
			{
				string versionFallback = Application.version;
				worldPersistent = new Data<WorldSave>
				{
					result = (success: true, data: WorldSave.CreateEmptyQuicksave(versionFallback), log: "World paths not set")
				};
				return;
			}
			bool hasPersistent = paths.worldPersistentPath.Exists();
			MsgCollector logger = new MsgCollector();
			string version = Application.version;
			worldPersistent = new Data<WorldSave>();
			worldPersistent.thread = new Thread((ThreadStart)delegate
			{
				if (hasPersistent && WorldSave.TryLoad(paths.worldPersistentPath, needsRocketsAndBranches, logger, out var worldSave))
				{
					worldPersistent.result = (success: true, data: worldSave, log: (logger.msg.Length > 0) ? logger.msg.ToString() : null);
				}
				else
				{
					worldPersistent.result = (success: true, data: WorldSave.CreateEmptyQuicksave(version), log: null);
				}
			});
			worldPersistent.thread.Start();
		}

		public bool TryLoadRevertToLaunch(out WorldSave revertToLaunch)
		{
			if (!TryGetPaths("TryLoadRevertToLaunch", out var _))
			{
				revertToLaunch = null;
				return false;
			}
			if (this.revertToLaunch != null)
			{
				revertToLaunch = GetCopy(this.revertToLaunch);
				return true;
			}
			if (WorldSave.TryLoad(Base.worldBase.paths.revertLaunchPath, loadRocketsAndBranches: true, MsgDrawer.main, out revertToLaunch))
			{
				this.revertToLaunch = revertToLaunch;
				return true;
			}
			return false;
		}

		public void OnWorldExit()
		{
			buildPersistent = null;
			worldPersistent = null;
			revertToLaunch = null;
		}

		private static WorldSave GetCopy(WorldSave a)
		{
			return new WorldSave(a.version, GetCopy(a.career), GetCopy(a.astronauts), a.state, a.rockets ?? Array.Empty<RocketSave>(), a.branches?.ToDictionary((KeyValuePair<int, Branch> e) => e.Key, delegate(KeyValuePair<int, Branch> e)
			{
				Branch value = e.Value;
				return new Branch
				{
					parentA = value.parentA,
					parentB = value.parentB,
					startTime = value.startTime,
					logEvents = value.logEvents?.ToList() ?? new List<List<string>>(),
					challengeEvents = value.challengeEvents?.ToList() ?? new List<string>()
				};
			}) ?? new Dictionary<int, Branch>(), a.completeLogs?.ToHashSet() ?? new HashSet<LogId>(), a.completeChallenges?.ToHashSet() ?? new HashSet<string>());
		}

		public static WorldSave.CareerState GetCopy(WorldSave.CareerState a)
		{
			return new WorldSave.CareerState
			{
				funds = a.funds,
				unlocked_Parts = a.unlocked_Parts?.ToList() ?? new List<string>(),
				unlocked_Upgrades = a.unlocked_Upgrades?.ToList() ?? new List<string>()
			};
		}

		public static WorldSave.Astronauts GetCopy(WorldSave.Astronauts a)
		{
			return new WorldSave.Astronauts(a.astronauts?.Select((WorldSave.Astronauts.Data e) => new WorldSave.Astronauts.Data(e.astronautName, e.alive)).ToList() ?? new List<WorldSave.Astronauts.Data>(), a.crew_World?.Select((WorldSave.Astronauts.Crew_World e) => new WorldSave.Astronauts.Crew_World(e.astronautName)).ToList() ?? new List<WorldSave.Astronauts.Crew_World>(), a.eva ?? new List<WorldSave.Astronauts.EVA>(), a.flags ?? new List<WorldSave.Astronauts.Flag>(), a.collectedRocks?.ToDictionary((KeyValuePair<string, HashSet<long>> e) => e.Key, (KeyValuePair<string, HashSet<long>> e) => e.Value.ToHashSet()) ?? new Dictionary<string, HashSet<long>>());
		}
	}
}
