using System.Text;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace LearnerDataStorybook.Services;

/// <summary>
/// Talks to Event Hub's local API, which publishes the storybook's events onto Service Bus and captures what comes back.
/// </summary>
public class EventHubClient
{
    // Stories wipe the local databases, so their events must go to the local Service Bus too.
    public const string RequiredEnvironment = "local";

    private static readonly TimeSpan StatusTimeout = TimeSpan.FromSeconds(3);

    private readonly HttpClient _http;

    public string Url { get; }

    public EventHubClient(string url)
    {
        Url = url;
        _http = new HttpClient { BaseAddress = new Uri(url), Timeout = TimeSpan.FromSeconds(30) };
    }

    /// <summary>Null when Event Hub is up and listening to the local environment; otherwise what is wrong.</summary>
    public async Task<string?> CheckReadyAsync()
    {
        string? environment;
        try
        {
            using var timeout = new CancellationTokenSource(StatusTimeout);
            var response = await _http.GetAsync("/status", timeout.Token);
            if (!response.IsSuccessStatusCode)
                return $"Event Hub at {Url} answered /status with {(int)response.StatusCode}. Is something else using that address?";

            environment = JObject.Parse(await response.Content.ReadAsStringAsync())["environment"]?.ToString();
        }
        catch (Exception)
        {
            return $"Event Hub isn't running at {Url}. Start it with --env {RequiredEnvironment} and run again.";
        }

        return string.Equals(environment, RequiredEnvironment, StringComparison.OrdinalIgnoreCase)
            ? null
            : $"Event Hub is connected to '{environment}', not '{RequiredEnvironment}'. Restart it with --env {RequiredEnvironment} and run again.";
    }

    /// <summary>
    /// Publishes the payload exactly as written (no re-serialising, so dates and numbers keep their format).
    /// Null when published; otherwise what Event Hub said.
    /// </summary>
    public async Task<string?> PublishAsync(string eventType, string payloadJson)
    {
        var request = $"{{\"eventType\":{JsonConvert.ToString(eventType)},\"payload\":{payloadJson}}}";

        HttpResponseMessage response;
        try
        {
            response = await _http.PostAsync("/events/publish", new StringContent(request, Encoding.UTF8, "application/json"));
        }
        catch (Exception ex)
        {
            return $"Could not reach Event Hub at {Url}: {ex.Message}";
        }

        if (response.IsSuccessStatusCode)
            return null;

        var body = await response.Content.ReadAsStringAsync();
        return $"Event Hub answered {(int)response.StatusCode}: {body}";
    }
}
