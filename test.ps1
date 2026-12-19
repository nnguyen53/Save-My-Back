param([string]$dir=".build/release")
$env:QT_QPA_FONTDIR="C:\Windows\Fonts"
$env:QT_QPA_PLATFORM_PLUGIN_PATH="$pwd\.build\qt\6.8.3\mingw_64\plugins\platforms"
$env:QT_QPA_PLATFORM="offscreen"
$env:QT_QUICK_BACKEND="software"
$env:QT_FORCE_STDERR_LOGGING="1"
if($dir -eq ".build/release"){$env:Path="$pwd\.build\qt\6.8.3\mingw_64\bin;$env:Path"}
$p=Start-Process "$dir/HelpMyBack.exe" -ArgumentList "--test" -WindowStyle Hidden -RedirectStandardError test.log -PassThru -Wait
$p.ExitCode
Get-Content test.log -TotalCount 22
