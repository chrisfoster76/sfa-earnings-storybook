using LearnerDataStorybook.Models;
using LearnerDataStorybook.Services;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using NServiceBus;

Console.OutputEncoding = System.Text.Encoding.UTF8;

// Exit codes for command-line runs: 0 passed, 1 story failed, 2 could not run.
const int ExitPassed = 0;
const int ExitFailed = 1;
const int ExitCouldNotRun = 2;

var config = new ConfigurationBuilder()
    .SetBasePath(AppContext.BaseDirectory)
    .AddJsonFile("appsettings.json", optional: false)
    .AddJsonFile("appsettings.development.json", optional: true)
    .Build();

var appConfig = config.Get<AppConfig>() ?? new AppConfig();
var loader = new StoryLoader();
var wiper = new DatabaseWiper(appConfig);

IEndpointInstance? endpointInstance = null;
if (!string.IsNullOrWhiteSpace(appConfig.ServiceBusNamespace))
{
    Console.WriteLine("  Connecting to Service Bus...");
    endpointInstance = await NServiceBusService.CreateEndpointAsync(appConfig.ServiceBusNamespace);
}

var runner = new StoryRunner(appConfig, endpointInstance);

if (args.Length > 0)
{
    var command = args[0].ToLowerInvariant();

    if (command == "wipe")
    {
        PrintHeader();
        var wipeResult = await wiper.WipeAllAsync();
        var contextFile = Path.Combine(Directory.GetCurrentDirectory(), "adhoc", "context.json");
        if (File.Exists(contextFile))
        {
            File.Delete(contextFile);
            Console.WriteLine("  Adhoc context cleared.");
        }
        await StopEndpointAsync();
        return wipeResult.Succeeded ? ExitPassed : ExitCouldNotRun;
    }

    if (command == "adhoc")
    {
        if (args.Length < 2)
        {
            Console.WriteLine("Usage: dotnet run -- adhoc <filename>");
            await StopEndpointAsync();
            return ExitCouldNotRun;
        }

        var adhocFolder = Path.Combine(Directory.GetCurrentDirectory(), "adhoc");
        var adhocFile = Path.Combine(adhocFolder, args[1]);
        var contextFile = Path.Combine(adhocFolder, "context.json");

        if (!File.Exists(adhocFile))
        {
            Console.WriteLine($"Adhoc file not found: {adhocFile}");
            await StopEndpointAsync();
            return ExitCouldNotRun;
        }

        var context = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (File.Exists(contextFile))
        {
            var saved = JsonConvert.DeserializeObject<Dictionary<string, string>>(await File.ReadAllTextAsync(contextFile));
            if (saved is not null) context = saved;
        }

        PrintHeader();

        var step = JsonConvert.DeserializeObject<Step>(await File.ReadAllTextAsync(adhocFile))!;
        var adhocSucceeded = await runner.RunAdhocStepAsync(step, adhocFolder, context);

        Directory.CreateDirectory(adhocFolder);
        await File.WriteAllTextAsync(contextFile, JsonConvert.SerializeObject(context, Formatting.Indented));

        await StopEndpointAsync();
        return adhocSucceeded ? ExitPassed : ExitFailed;
    }

    StoryEntry? entry;
    if (command == "path")
    {
        if (args.Length < 2 || !File.Exists(Path.Combine(args[1], "story.json")))
        {
            Console.WriteLine("Usage: dotnet run -- path <folder containing story.json>");
            await StopEndpointAsync();
            return ExitCouldNotRun;
        }

        entry = loader.LoadFrom(args[1]);
    }
    else
    {
        var allStories = loader.LoadAll();
        entry = allStories.FirstOrDefault(s => s.Id == args[0]);
        if (entry is null)
        {
            Console.WriteLine($"No story found with id '{args[0]}'.");
            Console.WriteLine($"Available ids: {string.Join(", ", allStories.Select(s => s.Id))}");
            await StopEndpointAsync();
            return ExitCouldNotRun;
        }
    }

    PrintHeader();
    if (entry.Story.WipeOnRun)
    {
        var wipe = await wiper.WipeAllAsync();
        if (!wipe.Succeeded)
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine($"Wipe failed — story not run. {wipe.Summary}");
            Console.ResetColor();
            await StopEndpointAsync();
            return ExitCouldNotRun;
        }
    }
    var result = await runner.RunAsync(entry);

    await StopEndpointAsync();
    return result.AllPassed ? ExitPassed : ExitFailed;
}

var stories = loader.LoadAll();

if (stories.Count == 0)
{
    Console.Clear();
    PrintHeader();
    Console.WriteLine("No stories found. Add a subfolder under stories/ with a story.json file.");
}
else
{
    var nav = new MenuNavigator(stories, PrintHeader);
    while (true)
    {
        var selection = nav.Run();
        if (selection is QuitSelection) break;

        if (selection is RunStorySelection s)
            await StoryModal.ShowAsync(s.Entry, runner, wiper);
        else if (selection is RunAllSelection r)
            await RunAllView.ShowAsync(r.Stories, runner, wiper, PrintHeader);
    }
}

await StopEndpointAsync();
return ExitPassed;

async Task StopEndpointAsync()
{
    if (endpointInstance is not null)
        await endpointInstance.Stop().ConfigureAwait(false);
}

void PrintHeader()
{
    Console.ForegroundColor = ConsoleColor.Cyan;
    Console.WriteLine("  Learner Data Storybook");
    Console.ResetColor();
    Console.ForegroundColor = ConsoleColor.DarkGray;
    Console.WriteLine($"  Base URL : {appConfig.BaseUrl}");
    Console.WriteLine($"  Verbosity: {appConfig.Verbosity}");
    Console.ResetColor();
    Console.WriteLine();
}
