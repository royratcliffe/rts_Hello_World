namespace BdsFlashingGui

open System
open System.ComponentModel
open System.Diagnostics
open System.IO
open System.Threading.Tasks
open System.Windows
open System.Windows.Controls
open System.Windows.Markup
open Microsoft.Win32

module Program =
    // The interface is kept as inline XAML so the executable remains self-contained.
    let private windowMarkup =
        """
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="BDS ECU Flasher" Height="620" Width="820"
        MinHeight="480" MinWidth="640" WindowStartupLocation="CenterScreen"
        Background="#F3F5F8" FontFamily="Segoe UI">
  <Grid Margin="24">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto" />
      <RowDefinition Height="Auto" />
      <RowDefinition Height="Auto" />
      <RowDefinition Height="*" />
      <RowDefinition Height="Auto" />
    </Grid.RowDefinitions>

    <StackPanel Grid.Row="0" Margin="0,0,0,20">
      <TextBlock Text="BDS ECU Flasher" FontSize="26" FontWeight="SemiBold"
                 Foreground="#172033" />
      <TextBlock Text="Run the installed BDS flashing utility and view its output."
                 Margin="0,5,0,0" FontSize="13" Foreground="#596579" />
    </StackPanel>

    <Border Grid.Row="1" Padding="14" Margin="0,0,0,14" CornerRadius="6"
            Background="#FFF4D6" BorderBrush="#E6C66A" BorderThickness="1">
      <TextBlock TextWrapping="Wrap" Foreground="#604A12"
                 Text="Before flashing, verify the ECU connection and confirm that the selected config.ini specifies the intended firmware and target. Do not disconnect power or the programming connection during a flash." />
    </Border>

    <Grid Grid.Row="2" Margin="0,0,0,14">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*" />
        <ColumnDefinition Width="Auto" />
      </Grid.ColumnDefinitions>
      <StackPanel Grid.Column="0">
        <TextBlock Text="Configuration file" FontWeight="SemiBold"
                   Foreground="#263247" Margin="0,0,0,6" />
        <TextBox x:Name="ConfigPath" IsReadOnly="True" Height="34"
                 Padding="8,6" VerticalContentAlignment="Center"
                 Background="White" BorderBrush="#C8D0DC" />
      </StackPanel>
      <Button x:Name="BrowseButton" Grid.Column="1" Content="Browse…"
              Height="34" MinWidth="96" Margin="10,23,0,0" Padding="12,4" />
    </Grid>

    <Grid Grid.Row="3">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto" />
        <RowDefinition Height="*" />
      </Grid.RowDefinitions>
      <TextBlock Grid.Row="0" Text="Utility output" FontWeight="SemiBold"
                 Foreground="#263247" Margin="0,0,0,6" />
      <TextBox x:Name="LogBox" Grid.Row="1" IsReadOnly="True"
               AcceptsReturn="True" TextWrapping="NoWrap"
               VerticalScrollBarVisibility="Auto"
               HorizontalScrollBarVisibility="Auto"
               FontFamily="Consolas" FontSize="12"
               Padding="10" Background="#101722" Foreground="#D8E0EB"
               BorderBrush="#263247" />
    </Grid>

    <Grid Grid.Row="4" Margin="0,14,0,0">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*" />
        <ColumnDefinition Width="Auto" />
      </Grid.ColumnDefinitions>
      <TextBlock x:Name="StatusText" Grid.Column="0" VerticalAlignment="Center"
                 Text="Select the tool's config.ini to begin."
                 Foreground="#596579" />
      <Button x:Name="StartButton" Grid.Column="1" Content="Start flashing"
              Height="40" MinWidth="144" Padding="16,6"
              Background="#1459B8" Foreground="White" FontWeight="SemiBold"
              BorderThickness="0" />
    </Grid>
  </Grid>
</Window>
"""

    // Search upwards because the GUI may be launched from a nested build or deployment directory.
    let private tryFindToolRoot (startDirectory: DirectoryInfo) =
        let rec find (directory: DirectoryInfo) =
            if isNull directory then
                None
            else
                let configPath = Path.Combine(directory.FullName, "config.ini")
                let utilityPath =
                    Path.Combine(directory.FullName, "FlashingUtilities", "bds_flashing_tool.exe")

                if File.Exists(configPath) && File.Exists(utilityPath) then
                    Some configPath
                else
                    find directory.Parent

        find startDirectory

    [<EntryPoint; STAThread>]
    let main _ =
        let application = Application()
        let window = XamlReader.Parse(windowMarkup) :?> Window

        // Resolve named controls once rather than searching the visual tree for each event.
        let configPathBox = window.FindName("ConfigPath") :?> TextBox
        let logBox = window.FindName("LogBox") :?> TextBox
        let statusText = window.FindName("StatusText") :?> TextBlock
        let browseButton = window.FindName("BrowseButton") :?> Button
        let startButton = window.FindName("StartButton") :?> Button
        let mutable isRunning = false

        // Add complete lines to the output pane and keep the latest result visible.
        let appendLog (message: string) =
            logBox.AppendText(message + Environment.NewLine)
            logBox.ScrollToEnd()

        // Preselect a configuration only when the executable layout contains both required components.
        let defaultConfig =
            tryFindToolRoot (DirectoryInfo(AppContext.BaseDirectory))
            |> Option.defaultValue ""

        configPathBox.Text <- defaultConfig
        startButton.IsEnabled <- not (String.IsNullOrWhiteSpace(defaultConfig))

        // The file dialogue starts beside the current configuration when possible.
        browseButton.Click.Add(fun _ ->
            let dialog = OpenFileDialog()
            dialog.Title <- "Select the BDS flashing config.ini"
            dialog.Filter <- "INI files (*.ini)|*.ini|All files (*.*)|*.*"
            dialog.CheckFileExists <- true
            dialog.FileName <- "config.ini"

            let initialDirectory =
                if File.Exists(configPathBox.Text) then
                    Path.GetDirectoryName(configPathBox.Text)
                else
                    AppContext.BaseDirectory

            if not (String.IsNullOrWhiteSpace(initialDirectory)) then
                dialog.InitialDirectory <- initialDirectory

            if dialog.ShowDialog(window).GetValueOrDefault() then
                configPathBox.Text <- dialog.FileName
                startButton.IsEnabled <- true
                statusText.Text <- "Ready. Verify the selected configuration before flashing."
        )

        startButton.Click.Add(fun _ ->
            let configPath = configPathBox.Text.Trim()

            // Validate both the configuration and its neighbouring flashing utility before launch.
            if not (File.Exists(configPath)) then
                statusText.Text <- "Configuration file not found."
                MessageBox.Show(
                    window,
                    "Select an existing config.ini file.",
                    "Configuration file required",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error
                )
                |> ignore
            else
                let toolRoot = Path.GetDirectoryName(configPath)
                let utilityPath =
                    Path.Combine(toolRoot, "FlashingUtilities", "bds_flashing_tool.exe")

                if not (File.Exists(utilityPath)) then
                    statusText.Text <- "Flashing utility not found beside this configuration."
                    MessageBox.Show(
                        window,
                        "The selected config.ini must be in the BDS_Flashing_Tool folder, beside the FlashingUtilities folder.",
                        "Flashing utility not found",
                        MessageBoxButton.OK,
                        MessageBoxImage.Error
                    )
                    |> ignore
                else
                    let confirmation =
                        MessageBox.Show(
                            window,
                            "Start flashing with this configuration?\n\n"
                            + configPath
                            + "\n\nConfirm that the firmware, ECU, and connection are correct. Interrupting a flash may leave the ECU unusable.",
                            "Confirm ECU flash",
                            MessageBoxButton.YesNo,
                            MessageBoxImage.Warning
                        )

                    if confirmation = MessageBoxResult.Yes then
                        // Run the utility without a shell and capture both output streams.
                        let startInfo = ProcessStartInfo()
                        startInfo.FileName <- utilityPath
                        startInfo.WorkingDirectory <- toolRoot
                        startInfo.UseShellExecute <- false
                        startInfo.RedirectStandardOutput <- true
                        startInfo.RedirectStandardError <- true
                        startInfo.CreateNoWindow <- true
                        startInfo.ArgumentList.Add(Path.GetFileName(configPath))

                        let childProcess = new Process()
                        childProcess.StartInfo <- startInfo

                        // Process output arrives on background threads, so marshal UI updates onto the dispatcher.
                        childProcess.OutputDataReceived.Add(fun (event: DataReceivedEventArgs) ->
                            if not (isNull event.Data) then
                                window.Dispatcher.BeginInvoke(
                                    Action(fun () -> appendLog("OUT: " + event.Data))
                                )
                                |> ignore
                        )

                        childProcess.ErrorDataReceived.Add(fun (event: DataReceivedEventArgs) ->
                            if not (isNull event.Data) then
                                window.Dispatcher.BeginInvoke(
                                    Action(fun () -> appendLog("ERR: " + event.Data))
                                )
                                |> ignore
                        )

                        try
                            if childProcess.Start() then
                                isRunning <- true
                                // Prevent a second launch while the utility is active.
                                startButton.IsEnabled <- false
                                logBox.Clear()
                                statusText.Text <- "Flashing utility is running…"
                                appendLog("Starting " + utilityPath)
                                appendLog("Configuration: " + configPath)
                                childProcess.BeginOutputReadLine()
                                childProcess.BeginErrorReadLine()

                                // Wait outside the UI thread and restore the interface after the utility exits.
                                Task.Run(Action(fun () ->
                                    childProcess.WaitForExit()
                                    childProcess.WaitForExit()
                                    let exitCode = childProcess.ExitCode

                                    window.Dispatcher.BeginInvoke(Action(fun () ->
                                        isRunning <- false
                                        startButton.IsEnabled <- true

                                        if exitCode = 0 then
                                            statusText.Text <- "Utility completed successfully (exit code 0)."
                                            appendLog("Completed successfully.")
                                        else
                                            statusText.Text <- $"Utility failed (exit code {exitCode})."
                                            appendLog($"Utility exited with code {exitCode}.")

                                        childProcess.Dispose()
                                    ))
                                    |> ignore
                                ))
                                |> ignore
                            else
                                childProcess.Dispose()
                                statusText.Text <- "Could not start the flashing utility."
                                MessageBox.Show(
                                    window,
                                    "Windows did not start the flashing utility.",
                                    "Unable to start",
                                    MessageBoxButton.OK,
                                    MessageBoxImage.Error
                                )
                                |> ignore
                        with
                        | :? Win32Exception as error ->
                            childProcess.Dispose()
                            statusText.Text <- "Could not start the flashing utility."
                            MessageBox.Show(
                                window,
                                error.Message,
                                "Unable to start",
                                MessageBoxButton.OK,
                                MessageBoxImage.Error
                            )
                            |> ignore
                        | :? InvalidOperationException as error ->
                            childProcess.Dispose()
                            statusText.Text <- "Could not start the flashing utility."
                            MessageBox.Show(
                                window,
                                error.Message,
                                "Unable to start",
                                MessageBoxButton.OK,
                                MessageBoxImage.Error
                            )
                            |> ignore
        )

        // Closing the window does not terminate an active utility; require explicit confirmation.
        window.Closing.Add(fun event ->
            if isRunning then
                let choice =
                    MessageBox.Show(
                        window,
                        "The flashing utility is still running. Closing this window will not stop it. Close the window anyway?",
                        "Flashing in progress",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Warning
                    )

                if choice <> MessageBoxResult.Yes then
                    event.Cancel <- true
        )

        application.Run(window)
