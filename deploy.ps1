$ErrorActionPreference="Stop"
$qt="$pwd\.build\qt\6.8.3\mingw_64"
$env:Path="$qt\bin;$pwd\.build\qt\Tools\mingw1310_64\bin;$env:Path"
New-Item -ItemType Directory portable,dist -Force | Out-Null
Copy-Item .build/release/HelpMyBack.exe portable/
windeployqt --release --qmldir ui --no-translations --compiler-runtime portable/HelpMyBack.exe
if($LASTEXITCODE){throw "Deploy failed"}
Copy-Item "$qt\bin\libgcc*.dll","$qt\bin\libstdc*.dll","$qt\bin\libwinpthread*.dll" portable/
Copy-Item "$qt\plugins\sqldrivers\qsqlite.dll" portable/sqldrivers/

Copy-Item .build/formats/6.8.3/mingw_64/plugins/imageformats/qwebp.dll portable/imageformats/
