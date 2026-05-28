# Helper script to run Flutter commands
# Usage: .\flutter-run.ps1 <flutter-args>
# Example: .\flutter-run.ps1 pub get
#          .\flutter-run.ps1 run

$FLUTTER_DIR = "$env:USERPROFILE\flutter"
$DART = "$FLUTTER_DIR\bin\cache\dart-sdk\bin\dart.exe"
$SNAPSHOT = "$FLUTTER_DIR\bin\cache\flutter_tools.snapshot"

$env:PUB_HOSTED_URL = "https://mirrors.tuna.tsinghua.edu.cn/dart-pub/"
$env:FLUTTER_STORAGE_BASE_URL = "https://mirrors.tuna.tsinghua.edu.cn/flutter"

$argsList = @("--no-version-check") + $args
& $DART $SNAPSHOT $argsList
