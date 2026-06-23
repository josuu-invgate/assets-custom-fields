@echo off
setlocal enabledelayedexpansion

:: ==============================================================================
:: AREA DE CONFIGURACAO - RIACHUELO
:: ==============================================================================

:: 1. Credenciais e API do InvGate
set "url_base=https://presales18.is.cloud.invgate.net"
set "client_id=ObBPLjdLJysi80D6KXHnVIdzhzT7QkVL453iKdLa"
set "client_secret=b2bqApTM8V8HBifiQ6MBBTeZ9wU7zNdgPecrPruoll2K0akgzhhdsLFm1ZRmUJujOQIvuw24HWuKDJzaB1KbS4SXVjvKZaj7aG11YEnEGjTT6pQB698hy7aefqleMeM2"

:: 2. ID do Custom Field no InvGate (Distinguished-Name)
set "id_field_DN=16"

:: ==============================================================================
:: MODO DEBUG
:: ==============================================================================
set "DEBUG="
if /I "%~1"=="-d" (
    set "DEBUG=1"
    echo [DEBUG] Modo Debug Ativado.
)

:: ==============================================================================
:: SECAO 1: EXTRACAO DO DISTINGUISHED-NAME (REGISTRO)
:: ==============================================================================

:: Valor padrao vazio caso a chave nao exista
set "val_DN=empty"

:: Le a chave do registro e extrai apenas o valor (CN=...,DC=net).
:: A linha retornada e: "Distinguished-Name    REG_SZ    CN=...,OU=Tier 2,...,DC=net"
:: tokens=2,* -> %%a=REG_SZ ; %%b=resto da linha (o valor completo, inclusive espacos).
for /f "tokens=2,*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\State\Machine" /v Distinguished-Name 2^>nul ^| findstr /C:"Distinguished-Name"') do (
    set "val_DN=%%b"
)

if defined DEBUG (
    echo [DEBUG] Distinguished-Name : !val_DN!
)

:: ==============================================================================
:: SECAO 2: IDENTIFICACAO DO SISTEMA E AUTENTICACAO
:: ==============================================================================

set "hostname=%COMPUTERNAME%"
for /f "usebackq delims=" %%s in (`powershell -command "(Get-CimInstance Win32_Bios).SerialNumber.Trim()" 2^>nul`) do set "serial_number=%%s"

if defined DEBUG echo [DEBUG] Hostname : !hostname!

:: Obter Token OAuth2 do InvGate
for /f "delims=" %%a in ('curl -s --location "%url_base%/oauth2/token/" ^
    --header "Content-Type: application/x-www-form-urlencoded" ^
    --data-urlencode "client_id=%client_id%" ^
    --data-urlencode "client_secret=%client_secret%" ^
    --data-urlencode "grant_type=client_credentials" ^
    ^| powershell -command "$input | ConvertFrom-Json | Select-Object -ExpandProperty access_token" 2^>nul') do (
    set "token=%%a"
)

if defined DEBUG echo [DEBUG] Autenticando ...

if "!token!"=="" (
    if defined DEBUG echo [DEBUG] Erro de Autenticacao no InvGate. Abortando.
    exit /b
)

:: ==============================================================================
:: SECAO 3: LOCALIZAR ID DO ATIVO (CI)
:: ==============================================================================

set "id_ci="
set "full_url=%url_base%/public-api/assets-lite/?serial=!serial_number!"
for /f "delims=" %%i in ('curl -s --location "!full_url!" --header "Authorization: Bearer !token!" 2^>nul ^| powershell -command "$json = $input | ConvertFrom-Json; if($json.data.Count -gt 0){ $json.data[0].id } else { Write-Host EMPTY }"') do (
    set "res=%%i"
    if not "!res!"=="EMPTY" set "id_ci=!res!"
)

if defined DEBUG echo [DEBUG] CI ID : !id_ci!

if "!id_ci!"=="" (
    if defined DEBUG echo [DEBUG] Ativo nao localizado no InvGate pelo Serial Number !serial_number!. Abortando.
    exit /b
)

:: ==============================================================================
:: SECAO 4: ENVIO DOS DADOS
:: ==============================================================================

if defined DEBUG (
    echo [DEBUG] Enviando dados a CI- !id_ci! ...
)

call :SendToInvGate "%id_field_DN%" "!val_DN!"

if defined DEBUG echo [DEBUG] Processo concluido com sucesso.
exit /b

:: ==============================================================================
:: FUNCOES AUXILIARES
:: ==============================================================================

:SendToInvGate
set "f_id=%~1"
set "f_val=%~2"


if defined DEBUG (
    set "curl_flags=-v"
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] Enviando Custom Field ID: !f_id!
    echo [DEBUG] Valor: "!f_val!"
    echo [DEBUG] Resposta da API:
)

:: Execução do CURL
:: No modo DEBUG, removemos o ">nul" para que a resposta apareça na tela.
if defined DEBUG (
    curl -s -X "POST" "%url_base%/public-api/v2/custom-field-value-cis/" ^
        -H "accept: application/json" ^
        -H "Content-Type: application/json" ^
        -H "Authorization: Bearer !token!" ^
        -d "{\"custom_field_id\": !f_id!, \"ci_id\": !id_ci!, \"ci_type\": \"computer\", \"value\": \"!f_val!\"}"
    echo.
    echo [DEBUG] ---------------------------------------------------
) else (
    :: Modo silencioso para produção
    curl -s -X "POST" "%url_base%/public-api/v2/custom-field-value-cis/" ^
        -H "accept: application/json" ^
        -H "Content-Type: application/json" ^
        -H "Authorization: Bearer !token!" ^
        -d "{\"custom_field_id\": !f_id!, \"ci_id\": !id_ci!, \"ci_type\": \"computer\", \"value\": \"!f_val!\"}" >nul
)

goto :eof
