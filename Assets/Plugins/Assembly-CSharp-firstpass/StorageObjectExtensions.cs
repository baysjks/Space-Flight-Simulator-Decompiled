public static class StorageObjectExtensions
{
	public static bool IsSame<T>(this T storageObj, T other) where T : IStorageObject
	{
		return storageObj.Location == other.Location;
	}
}
