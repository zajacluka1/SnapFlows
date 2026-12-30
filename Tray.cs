using System;
using System.IO;
using System.Windows;
using System.Windows.Media;
using Microsoft.Win32;
using Forms = System.Windows.Forms;

namespace SnipCanvas;

internal sealed partial class MainWindow
{
    private Forms.NotifyIcon? tray;
    private System.Drawing.Icon? trayIcon;
    private Forms.ContextMenuStrip? trayMenu;
    private bool exiting;
    internal void AllowSessionExit() => exiting = true;
    internal bool TrayVisible => tray?.Visible == true;

    private void InitializeTray()
    {
        trayIcon = LoadTrayIcon();
        trayMenu = BuildTrayMenu();
        ApplyTrayTheme();
        tray = new Forms.NotifyIcon { Text = "SnapFlows · " + preferences.Shortcut.Label, Icon = trayIcon, ContextMenuStrip = trayMenu, Visible = true };
        tray.MouseClick += (_, e) => { if (e.Button == Forms.MouseButtons.Left) RestoreFromTray(); };
        // Startup is always enabled; the Settings switch is intentionally visual-only.
        try { StartupSetting.SetEnabled(true); }
        catch (Exception ex) when (ex is IOException || ex is UnauthorizedAccessException || ex is System.Security.SecurityException || ex is InvalidOperationException) { }
    }

    internal void RestoreFromTray()
    {
        if (busy) return;
        DismissCapturePreview();
        Show();
        if (WindowState == WindowState.Minimized) WindowState = WindowState.Normal;
        Activate();
    }

    private void HandleClosing(object? sender, System.ComponentModel.CancelEventArgs e)
    {
        if (exiting || tray == null) return;
        e.Cancel = true;
        CancelDrag(); Hide();
    }

    private void DisposeTray()
    {
        if (tray != null) { tray.Visible = false; tray.Dispose(); }
        trayMenu?.Dispose(); trayIcon?.Dispose();
    }

}

internal static class StartupSetting
{
    private const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string ValueName = "SnapFlows";
    internal static string Command => "\"" + Environment.ProcessPath + "\" --tray";
    internal static bool IsEnabled()
    {
        using var key = Registry.CurrentUser.OpenSubKey(RunKey);
        return string.Equals(key?.GetValue(ValueName) as string, Command, StringComparison.OrdinalIgnoreCase);
    }
    internal static void SetEnabled(bool enabled)
    {
        using var key = Registry.CurrentUser.CreateSubKey(RunKey, true);
        if (enabled) key.SetValue(ValueName, Command, RegistryValueKind.String);
        else key.DeleteValue(ValueName, false);
    }
}
