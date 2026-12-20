using System;
using System.IO;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        string currentDirectory = Directory.GetCurrentDirectory();

        Console.WriteLine($"--- Listing contents of: {currentDirectory} ---");

        try
        {
            var entries = Directory.EnumerateFileSystemEntries(currentDirectory)
                                   .ToList();

            entries.Sort();

            foreach (var entry in entries)
            {
                Console.WriteLine(Path.GetFileName(entry));
            }
        }
        catch (UnauthorizedAccessException)
        {
            Console.WriteLine("ERROR: Access denied. You do not have permission to read this directory.");
        }
        catch (DirectoryNotFoundException)
        {
            Console.WriteLine("ERROR: The directory specified does not exist.");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"An unexpected error occurred: {ex.Message}");
        }

        Console.WriteLine("------------------------------------");
    }
}