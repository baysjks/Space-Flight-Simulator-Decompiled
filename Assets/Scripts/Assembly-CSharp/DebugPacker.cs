using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using SFS.UI;
using SFS.WorldBase;
using UnityEngine;

public class DebugPacker
{
    public static void SetupLogsExport(Button button)
    {
        button.onLongClick += () =>
        {
            using MemoryStream memoryStream = new MemoryStream();
            using (GZipStream zipStream = new GZipStream(memoryStream, CompressionMode.Compress, leaveOpen: true))
            {
                foreach (IFile file in FileLocations.LogsFolder.GetFiles())
                {
                    if (file.GetNameWithoutExtension() != "counter")
                    {
                        WriteFileEntry(zipStream, file.Name, file.ReadBytes());
                    }
                }
                zipStream.Flush();
            }
            
            GUIUtility.systemCopyBuffer = Convert.ToBase64String(memoryStream.ToArray());
        };
    }

    private static void WriteFileEntry(GZipStream zipStream, string fileName, byte[] fileData)
    {
        Write(zipStream, BitConverter.GetBytes(fileName.Length));
        Write(zipStream, Encoding.UTF8.GetBytes(fileName));
        Write(zipStream, BitConverter.GetBytes(fileData.Length));
        Write(zipStream, fileData);
    }

    public static void SetupLogsExport_World(Button button, WorldReference world)
    {
        button.onLongClick += () =>
        {
            using MemoryStream memoryStream = new MemoryStream();
            using (GZipStream zipStream = new GZipStream(memoryStream, CompressionMode.Compress, leaveOpen: true))
            {
                Write(zipStream, BitConverter.GetBytes(world.worldName.Length));
                Write(zipStream, Encoding.UTF8.GetBytes(world.worldName));

                foreach (IFile file in world.path.GetFiles(recursive: true))
                {
                    string relativePath = file.Path.Replace(world.path?.ToString() + "/", "");
                    WriteFileEntry(zipStream, relativePath, file.ReadBytes());
                }
                zipStream.Flush();
            }

            GUIUtility.systemCopyBuffer = Convert.ToBase64String(memoryStream.ToArray());
        };
    }

    private static void Write(GZipStream zipStream, byte[] data)
    {
        zipStream.Write(data, 0, data.Length);
    }
}