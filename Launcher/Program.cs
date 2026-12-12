using System.Diagnostics;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Blockverse.Launcher;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new LauncherForm());
    }
}

internal sealed class LauncherForm : Form
{
    private static readonly string SettingsDirectory = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "Blockverse");
    private static readonly string SettingsPath = Path.Combine(SettingsDirectory, "launcher.json");

    private readonly Label _status;
    private string? _gamePath;

    public LauncherForm()
    {
        Text = "BLOCKVERSE Launcher";
        ClientSize = new Size(620, 420);
        MinimumSize = new Size(620, 420);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.FromArgb(15, 23, 32);
        ForeColor = Color.FromArgb(230, 238, 241);
        Font = new Font("Segoe UI", 10);

        var title = new Label
        {
            Text = "BLOCKVERSE",
            Font = new Font("Segoe UI Semibold", 30, FontStyle.Bold),
            ForeColor = Color.FromArgb(102, 222, 164),
            AutoSize = true,
            Location = new Point(36, 34)
        };
        Controls.Add(title);

        var subtitle = new Label
        {
            Text = "Voxel sandbox  •  Prototype 0.1.0",
            AutoSize = true,
            ForeColor = Color.FromArgb(165, 181, 190),
            Location = new Point(40, 88)
        };
        Controls.Add(subtitle);

        _status = new Label
        {
            AutoSize = false,
            Size = new Size(540, 52),
            Location = new Point(40, 155),
            ForeColor = Color.FromArgb(198, 208, 213),
            Text = "Checking for an installed game..."
        };
        Controls.Add(_status);

        var play = MakeButton("PLAY", 40, 225, 250, 58, true);
        play.Click += (_, _) => LaunchGame();
        Controls.Add(play);

        var locate = MakeButton("Choose game executable", 310, 225, 250, 58);
        locate.Click += (_, _) => ChooseGame();
        Controls.Add(locate);

        var folder = MakeButton("Open game folder", 40, 300, 250, 48);
        folder.Click += (_, _) => OpenGameFolder();
        Controls.Add(folder);

        var note = new Label
        {
            Text = "Updates and repair will be enabled once signed game builds are published.",
            AutoSize = false,
            Size = new Size(530, 38),
            Location = new Point(40, 365),
            ForeColor = Color.FromArgb(123, 143, 153),
            Font = new Font("Segoe UI", 8.5f)
        };
        Controls.Add(note);

        LoadSettings();
        RefreshStatus();
    }

    private static Button MakeButton(string text, int x, int y, int width, int height, bool primary = false)
    {
        var button = new Button
        {
            Text = text,
            Location = new Point(x, y),
            Size = new Size(width, height),
            FlatStyle = FlatStyle.Flat,
            BackColor = primary ? Color.FromArgb(50, 163, 115) : Color.FromArgb(35, 49, 61),
            ForeColor = Color.White,
            Cursor = Cursors.Hand
        };
        button.FlatAppearance.BorderSize = 0;
        return button;
    }

    private void LoadSettings()
    {
        var bundledGame = Path.Combine(AppContext.BaseDirectory, "Game", "Blockverse.exe");
        _gamePath = File.Exists(bundledGame) ? bundledGame : null;
        if (!File.Exists(SettingsPath))
            return;

        try
        {
            var settings = JsonSerializer.Deserialize<LauncherSettings>(File.ReadAllText(SettingsPath));
            if (!string.IsNullOrWhiteSpace(settings?.GameExecutable) && File.Exists(settings.GameExecutable))
                _gamePath = settings.GameExecutable;
        }
        catch (JsonException exception)
        {
            MessageBox.Show(this, $"Launcher settings are invalid and will be reset.\n\n{exception.Message}",
                "BLOCKVERSE Launcher", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            _gamePath = null;
        }
        catch (IOException exception)
        {
            MessageBox.Show(this, $"Could not read launcher settings.\n\n{exception.Message}",
                "BLOCKVERSE Launcher", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void SaveSettings()
    {
        try
        {
            Directory.CreateDirectory(SettingsDirectory);
            File.WriteAllText(SettingsPath, JsonSerializer.Serialize(new LauncherSettings
            {
                GameExecutable = _gamePath
            }, new JsonSerializerOptions { WriteIndented = true }));
        }
        catch (IOException exception)
        {
            MessageBox.Show(this, $"Could not save launcher settings.\n\n{exception.Message}",
                "BLOCKVERSE Launcher", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void RefreshStatus()
    {
        _status.Text = !string.IsNullOrWhiteSpace(_gamePath) && File.Exists(_gamePath)
            ? $"Game found: {_gamePath}"
            : "Game executable not found. Choose Blockverse.exe to get started.";
    }

    private void ChooseGame()
    {
        using var dialog = new OpenFileDialog
        {
            Title = "Locate BLOCKVERSE game",
            Filter = "BLOCKVERSE game (Blockverse.exe)|Blockverse.exe|Windows applications (*.exe)|*.exe",
            CheckFileExists = true
        };
        if (dialog.ShowDialog(this) != DialogResult.OK)
            return;

        _gamePath = dialog.FileName;
        SaveSettings();
        RefreshStatus();
    }

    private void LaunchGame()
    {
        if (string.IsNullOrWhiteSpace(_gamePath) || !File.Exists(_gamePath))
        {
            MessageBox.Show(this, "Select a valid Blockverse.exe first.",
                "Game not installed", MessageBoxButtons.OK, MessageBoxIcon.Information);
            ChooseGame();
            return;
        }

        var processName = Path.GetFileNameWithoutExtension(_gamePath);
        if (Process.GetProcessesByName(processName).Length > 0)
        {
            MessageBox.Show(this, "BLOCKVERSE is already running.",
                "BLOCKVERSE Launcher", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        try
        {
            Process.Start(new ProcessStartInfo
            {
                FileName = _gamePath,
                WorkingDirectory = Path.GetDirectoryName(_gamePath)!,
                UseShellExecute = true
            });
        }
        catch (System.ComponentModel.Win32Exception exception)
        {
            MessageBox.Show(this, $"Windows could not start the game.\n\n{exception.Message}",
                "Launch failed", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        catch (InvalidOperationException exception)
        {
            MessageBox.Show(this, $"The game launch configuration is invalid.\n\n{exception.Message}",
                "Launch failed", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void OpenGameFolder()
    {
        if (string.IsNullOrWhiteSpace(_gamePath) || !File.Exists(_gamePath))
        {
            MessageBox.Show(this, "Choose the game executable first.",
                "Game not installed", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        Process.Start(new ProcessStartInfo
        {
            FileName = "explorer.exe",
            Arguments = $"/select,\"{_gamePath}\"",
            UseShellExecute = true
        });
    }

    private sealed class LauncherSettings
    {
        [JsonPropertyName("game_executable")]
        public string? GameExecutable { get; set; }
    }
}
