$ErrorActionPreference="Stop"
$qt="$PSScriptRoot\.build\qt\6.8.3\mingw_64"
$env:Path="$PSScriptRoot\.build\tools\cmake\data\bin;$PSScriptRoot\.build\tools\bin;$PSScriptRoot\.build\qt\Tools\mingw1310_64\bin;$qt\bin;$env:Path"
cmake -S . -B .build/release -G Ninja "-DCMAKE_PREFIX_PATH=$qt" -DCMAKE_BUILD_TYPE=Release
if($LASTEXITCODE){throw "Configure failed"}
cmake --build .build/release
if($LASTEXITCODE){throw "Build failed"}
