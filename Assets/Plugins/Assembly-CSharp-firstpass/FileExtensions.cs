using System.IO;
using System.Text;
using Cysharp.Threading.Tasks;

public static class FileExtensions
{
	public static string GetNameWithoutExtension(this IFile file)
	{
		return Path.GetFileNameWithoutExtension(file.Name);
	}

	public static string GetExtension(this IFile file)
	{
		return Path.GetExtension(file.Name).Replace(".", "");
	}

	public static void Move(this IFile file, IFile newLocation)
	{
		file.Copy(newLocation);
		file.Delete();
	}

	public static UniTask<string> ReadTextAsync(this IFile file, Encoding encoding = null)
	{
		return UniTask.RunOnThreadPool(() => file.ReadText(encoding));
	}

	public static UniTask WriteTextAsync(this IFile file, string text, Encoding encoding = null)
	{
		return UniTask.RunOnThreadPool(delegate
		{
			file.WriteText(text, encoding);
		});
	}

	public static string ReadText(this IFile file, Encoding encoding = null)
	{
		if (encoding == null)
		{
			encoding = Encoding.UTF8;
		}
		byte[] bytes = file.ReadBytes();
		return encoding.GetString(bytes);
	}

	public static void WriteText(this IFile file, string text, Encoding encoding = null)
	{
		if (encoding == null)
		{
			encoding = Encoding.UTF8;
		}
		file.WriteBytes(encoding.GetBytes(text));
	}

	public static void AppendText(this IFile file, string text, Encoding encoding = null)
	{
		if (encoding == null)
		{
			encoding = Encoding.UTF8;
		}
		file.AppendBytes(encoding.GetBytes(text));
	}
}
