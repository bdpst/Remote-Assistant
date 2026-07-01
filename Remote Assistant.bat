@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul

set "CLIENTS_FILE=%~dp0RemoteAssistant.clients.csv"
set "LAST_CHOICE="

set "COLOR_GREEN=[32m"
set "COLOR_RED=[31m"
set "COLOR_BLUE=[34m"
set "COLOR_YELLOW=[33m"
set "COLOR_RESET=[0m"

if not exist "%CLIENTS_FILE%" (
    echo %COLOR_RED%Не найден файл со списком клиентов:%COLOR_RESET%
    echo "%CLIENTS_FILE%"
    echo:
    echo Файл RemoteAssistant.clients.csv должен лежать рядом с этим bat-файлом.
    pause
    exit /b 1
)

:menu
call :load_clients
cls
call :print_header

set "shown=0"
for /f "usebackq skip=1 tokens=1-4 delims=;" %%A in ("%CLIENTS_FILE%") do (
    if not "%%~A"=="" (
        call :print_row "%%A" "%%B" "%%C" "%%D"
        set /a shown+=1
    )
)

call :print_footer

set "choice="
set /p choice="Введите номер или команду: "
if not defined choice goto menu

if /i "%choice%"=="0" exit /b 0
if /i "%choice%"=="Q" exit /b 0

if /i "%choice%"=="E" (
    start "" notepad.exe "%CLIENTS_FILE%"
    goto menu
)

if /i "%choice%"=="P" (
    call :ask_ping
    goto menu
)

if /i "%choice%"=="L" goto menu

if /i "%choice%"=="R" (
    if defined LAST_CHOICE (
        set "choice=%LAST_CHOICE%"
    ) else (
        echo:
        echo %COLOR_RED%Пока нет последнего выбранного клиента.%COLOR_RESET%
        timeout /t 2 >nul
        goto menu
    )
)

if not defined CLIENT_%choice% (
    echo:
    echo %COLOR_RED%Клиент с номером "%choice%" не найден.%COLOR_RESET%
    timeout /t 2 >nul
    goto menu
)

set "LAST_CHOICE=%choice%"
call :connect "%choice%"
goto after_connect

:after_connect
echo:
echo: _______________________________________________________________________________
echo:
echo:  %COLOR_YELLOW%1   ^| Подключиться повторно к этому же клиенту%COLOR_RESET%
echo:  %COLOR_YELLOW%2   ^| Вернуться к списку клиентов%COLOR_RESET%
echo:  %COLOR_YELLOW%3   ^| Проверить доступность этого клиента%COLOR_RESET%
echo:  %COLOR_YELLOW%E   ^| Редактировать CSV%COLOR_RESET%
echo:  %COLOR_YELLOW%0   ^| Выйти%COLOR_RESET%
echo:

set "next="
set /p next="Выберите действие: "

if "%next%"=="1" (
    call :connect "%LAST_CHOICE%"
    goto after_connect
)

if "%next%"=="2" goto menu
if "%next%"=="3" (
    call :ping_client "%LAST_CHOICE%"
    goto after_connect
)
if /i "%next%"=="E" (
    start "" notepad.exe "%CLIENTS_FILE%"
    goto after_connect
)
if "%next%"=="0" exit /b 0

echo:
echo %COLOR_RED%Неизвестное действие.%COLOR_RESET%
timeout /t 2 >nul
goto after_connect

:print_header
echo:
echo:                        %COLOR_GREEN%Remote Assistant%COLOR_RESET%
echo: _______________________________________________________________________________
echo:
echo:   №  ^| Имя компьютера    ^| IP-адрес        ^| Имя сотрудника
echo:  --- ^| ----------------- ^| --------------- ^| ---------------------
exit /b 0

:print_footer
echo:
echo: _______________________________________________________________________________
echo:
echo:  %COLOR_YELLOW%R   ^| Повторить последнее подключение%COLOR_RESET%
echo:  %COLOR_YELLOW%P   ^| Проверить доступность клиента%COLOR_RESET%
echo:  %COLOR_YELLOW%E   ^| Редактировать CSV в Блокноте%COLOR_RESET%
echo:  %COLOR_YELLOW%L   ^| Перечитать CSV%COLOR_RESET%
echo:  %COLOR_YELLOW%0   ^| Выйти%COLOR_RESET%
echo:
exit /b 0

:ask_ping
echo:
set "ping_choice="
set /p ping_choice="Введите номер клиента для проверки: "

if not defined ping_choice exit /b 0

if not defined CLIENT_%ping_choice% (
    echo:
    echo %COLOR_RED%Клиент с номером "%ping_choice%" не найден.%COLOR_RESET%
    timeout /t 2 >nul
    exit /b 0
)

call :ping_client "%ping_choice%"
exit /b 0

:print_row
set "row_num=%~1"
set "row_computer=%~2"
set "row_ip=%~3"
set "row_person=%~4"

set "row_num=   %row_num%"
set "row_computer=%row_computer%                 "
set "row_ip=%row_ip%               "
set "row_person=%row_person%                     "

echo:  !row_num:~-3! ^| !row_computer:~0,17! ^| !row_ip:~0,15! ^| !row_person:~0,21!
exit /b 0

:load_clients
for /f "usebackq skip=1 tokens=1-4 delims=;" %%A in ("%CLIENTS_FILE%") do (
    if not "%%~A"=="" (
        set "CLIENT_%%A=%%B"
        set "IP_%%A=%%C"
        set "PERSON_%%A=%%D"
    )
)
exit /b 0

:connect
set "selected=%~1"
set "computer=!CLIENT_%selected%!"
set "ip=!IP_%selected%!"
set "person=!PERSON_%selected%!"

echo:
echo %COLOR_BLUE%Запускаю удаленную помощь:%COLOR_RESET% !computer!  !ip!  !person!
start "" msra.exe /offerra "!computer!"
exit /b 0

:ping_client
set "selected=%~1"
set "computer=!CLIENT_%selected%!"
set "ip=!IP_%selected%!"
set "person=!PERSON_%selected%!"

set "target=!ip!"
if "!target!"=="-" set "target=!computer!"
if not defined target set "target=!computer!"

echo:
echo Проверяю доступность: !computer!  !target!  !person!
ping -n 1 -w 1000 "!target!" >nul

if errorlevel 1 (
    echo %COLOR_RED%Не отвечает.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%Доступен.%COLOR_RESET%
)

echo:
pause
exit /b 0
