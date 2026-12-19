$ErrorActionPreference="Stop"
$lic=".build/qt/Tools/mingw1310_64/licenses"
New-Item -ItemType Directory portable/licenses -Force | Out-Null
Copy-Item "$lic/gcc","$lic/mingw-w64","$lic/xz/COPYING.LGPLv2.1" portable/licenses -Recurse -Force
Copy-Item README.md portable/
tar.exe -a -cf dist/Source-Code.zip main.cpp ui CMakeLists.txt icon.rc icon.ico chime.wav zen.png night.png assets.py README.md setup.iss build.ps1 deploy.ps1 test.ps1 package.ps1
if($LASTEXITCODE){throw "Source archive failed"}
tar.exe -a -cf dist/Help-My-Back-Portable.zip -C portable .
if($LASTEXITCODE){throw "Portable archive failed"}
.build/Inno/ISCC.exe /Qp setup.iss
if($LASTEXITCODE){throw "Setup failed"}
