using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Security.Principal;

namespace CLTLauncher
{
    class Program
    {
        static string[] EmbeddedScripts = new[] {
            "Scripts.optimize_safe.bat",
            "Scripts.restore.bat",
            "Scripts.CLT_Launcher.bat"
            // Add more if needed (names must match resources)
        };

        static int Main(string[] args)
        {
            // Simple menu if no args
            Console.OutputEncoding = System.Text.Encoding.UTF8;

            Console.WriteLine("CLT Optimizer Launcher");
            Console.WriteLine();

            // Extract embedded scripts to temporary folder next to exe
            var baseDir = AppDomain.CurrentDomain.BaseDirectory;
            var scriptsDir = Path.Combine(baseDir, "scripts");
            Directory.CreateDirectory(scriptsDir);

            ExtractResourcesToFolder(scriptsDir);

            if (args.Length == 0)
            {
                return RunMenu(scriptsDir);
            }
            else
            {
                // support args: safe | gaming | restore
                var cmd = args[0].ToLowerInvariant();
                return RunCommandByName(cmd, scriptsDir);
            }
        }

        static int RunMenu(string scriptsDir)
        {
            while (true)
            {
                Console.WriteLine("Select option:");
                Console.WriteLine("[1] Safe Optimize");
                Console.WriteLine("[2] Gaming Optimize");
                Console.WriteLine("[3] Restore");
                Console.WriteLine("[0] Exit");
                Console.Write("Choice: ");
                var k = Console.ReadLine()?.Trim();

                switch (k)
                {
                    case "1": RunExternalScript(Path.Combine(scriptsDir, "optimize_safe.bat")); break;
                    case "2": RunExternalScript(Path.Combine(scriptsDir, "optimize_gaming.bat")); break;
                    case "3": RunExternalScript(Path.Combine(scriptsDir, "restore.bat")); break;
                    case "0": return 0;
                    default: Console.WriteLine("Invalid"); break;
                }

                Console.WriteLine();
            }
        }

        static int RunCommandByName(string cmd, string scriptsDir)
        {
            switch (cmd)
            {
                case "safe": RunExternalScript(Path.Combine(scriptsDir, "optimize_safe.bat")); return 0;
                case "gaming": RunExternalScript(Path.Combine(scriptsDir, "optimize_gaming.bat")); return 0;
                case "restore": RunExternalScript(Path.Combine(scriptsDir, "restore.bat")); return 0;
                default:
                    Console.WriteLine("Unknown command");
                    return 2;
            }
        }

        static void ExtractResourcesToFolder(string outFolder)
        {
            var asm = Assembly.GetExecutingAssembly();
            var names = asm.GetManifestResourceNames();

            foreach (var logical in EmbeddedScripts)
            {
                // Resource name becomes "<Namespace>.<path with dots>" when EmbeddedResource
                var resourceName = asm.GetName().Name + "." + logical.Replace('/', '.').Replace('\\','.');
                var match = names.FirstOrDefault(n => n.EndsWith(logical.Replace('\\','.').Replace('/','.')));
                if (match == null) match = names.FirstOrDefault(n => n.EndsWith(logical));
                if (match == null)
                {
                    Console.WriteLine($"Warning: embedded resource for {logical} not found.");
                    continue;
                }

                var fileName = logical.Contains('.') ? logical.Substring(logical.IndexOf('.') + 1) : logical;
                fileName = fileName.Replace('.', Path.DirectorySeparatorChar);
                // for our naming optimize_safe.bat etc. just get last segment
                fileName = Path.GetFileName(logical);

                var outPath = Path.Combine(outFolder, fileName);
                using (var rs = asm.GetManifestResourceStream(match))
                using (var fs = File.Open(outPath, FileMode.Create, FileAccess.Write))
                {
                    rs.CopyTo(fs);
                }
                // Ensure batch file has proper attributes (no execute flag needed on Windows)
            }
        }

        static void RunExternalScript(string scriptPath)
        {
            if (!File.Exists(scriptPath))
            {
                Console.WriteLine($"Script not found: {scriptPath}");
                return;
            }

            // Ask for elevation (runas) by starting cmd with verb "runas"
            try
            {
                var psi = new ProcessStartInfo
                {
                    FileName = scriptPath,
                    UseShellExecute = true,
                    Verb = "runas" // this will prompt for elevation on Windows
                };
                Process.Start(psi);
            }
            catch (Exception ex)
            {
                Console.WriteLine("Could not start script (maybe cancelled elevation): " + ex.Message);
            }
        }
    }
}
