@echo off
call "C:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE SdLabTest.cpp /Fe:SdLabTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%