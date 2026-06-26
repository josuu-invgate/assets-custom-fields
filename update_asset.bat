@echo off
setlocal enabledelayedexpansion

:: ==============================================================================
:: AREA DE CONFIGURACAO - RIACHUELO
:: ==============================================================================

:: 1. Credenciais e API do InvGate
set "url_base=https://api.invgate.com"
set "client_id=CLIENT_ID_AQUI"
set "client_secret=CLIENT_SECRET_AQUI"

:: 2. ID do Custom Field no InvGate (Distinguished-Name)
set "id_field_DN=10"

:: ==============================================================================
:: MODO DEBUG
:: ==============================================================================
set "DEBUG="
if /I "%~1"=="-d" (
    set "DEBUG=1"
    echo [DEBUG] Modo Debug Ativado.
)

:: Mascara parcial do secret para nao expor a credencial completa no log
set "secret_mask=%client_secret:~0,6%********%client_secret:~-4%"

if defined DEBUG (
    echo [DEBUG] ===================================================
    echo [DEBUG] CONFIGURACAO
    echo [DEBUG]   url_base      : %url_base%
    echo [DEBUG]   client_id     : %client_id%
    echo [DEBUG]   client_secret : !secret_mask!
    echo [DEBUG]   id_field_DN   : %id_field_DN%
    echo [DEBUG] ===================================================
)

:: ==============================================================================
:: SECAO 1: EXTRACAO DO DISTINGUISHED-NAME (REGISTRO)
:: ==============================================================================

:: Valor padrao vazio caso a chave nao exista
set "val_DN=empty"

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] [REG] Lendo chave do registro:
    echo [DEBUG] [REG]   HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\State\Machine /v Distinguished-Name
    echo [DEBUG] [REG] Saida bruta do reg query:
    reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\State\Machine" /v Distinguished-Name 2>&1
    echo [DEBUG] ---------------------------------------------------
)

:: Le a chave do registro e extrai apenas o valor (CN=...,DC=net).
:: A linha retornada e: "Distinguished-Name    REG_SZ    CN=...,OU=Tier 2,...,DC=net"
:: tokens=2,* -> %%a=REG_SZ ; %%b=resto da linha (o valor completo, inclusive espacos).
for /f "tokens=2,*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\State\Machine" /v Distinguished-Name 2^>nul ^| findstr /C:"Distinguished-Name"') do (
    set "val_DN=%%b"
)

if defined DEBUG (
    echo [DEBUG] [REG] Distinguished-Name extraido : !val_DN!
)

:: ==============================================================================
:: SECAO 2: IDENTIFICACAO DO SISTEMA E AUTENTICACAO
:: ==============================================================================

set "hostname=%COMPUTERNAME%"
for /f "usebackq delims=" %%s in (`powershell -command "(Get-CimInstance Win32_Bios).SerialNumber.Trim()" 2^>nul`) do set "serial_number=%%s"

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] [SYS] Hostname      : !hostname!
    echo [DEBUG] [SYS] Serial Number : !serial_number!
)

:: --- Obter Token OAuth2 do InvGate ---
:: Capturamos o CORPO da resposta num arquivo temporario e o codigo HTTP via -w,
:: para conseguir mostrar exatamente o que o servidor responde quando ha erro.
set "auth_response_file=%TEMP%\invgate_auth_%RANDOM%.json"
set "auth_http="

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] [AUTH] Requisicao de Token OAuth2
    echo [DEBUG] [AUTH]   URL    : %url_base%/oauth2/token/
    echo [DEBUG] [AUTH]   Metodo : POST  ^(Content-Type: x-www-form-urlencoded^)
    echo [DEBUG] [AUTH]   Body   : client_id=%client_id%^&client_secret=!secret_mask!^&grant_type=client_credentials
)

for /f "delims=" %%h in ('curl -s -o "!auth_response_file!" -w "%%{http_code}" --location "%url_base%/oauth2/token/" ^
    --header "Content-Type: application/x-www-form-urlencoded" ^
    --data-urlencode "client_id=%client_id%" ^
    --data-urlencode "client_secret=%client_secret%" ^
    --data-urlencode "grant_type=client_credentials"') do set "auth_http=%%h"

if defined DEBUG (
    echo [DEBUG] [AUTH]   HTTP Status: !auth_http!
    echo [DEBUG] [AUTH]   Resposta bruta do servidor:
    echo [DEBUG] -------------------- BODY --------------------------
    if exist "!auth_response_file!" ( type "!auth_response_file!" ) else ( echo ^(sem corpo / curl nao executou^) )
    echo.
    echo [DEBUG] ---------------------------------------------------
)

:: Extrai o token a partir da resposta salva
set "token="
for /f "delims=" %%a in ('type "!auth_response_file!" 2^>nul ^| powershell -command "$input | ConvertFrom-Json | Select-Object -ExpandProperty access_token" 2^>nul') do set "token=%%a"

del "!auth_response_file!" 2>nul

if defined DEBUG (
    if "!token!"=="" (
        echo [DEBUG] [AUTH]   Token: ^(VAZIO - falha ao extrair access_token^)
    ) else (
        echo [DEBUG] [AUTH]   Token obtido: !token:~0,12!... ^(truncado^)
    )
)

if "!token!"=="" (
    if defined DEBUG echo [DEBUG] [AUTH] Erro de Autenticacao no InvGate ^(HTTP !auth_http!^). Veja a resposta bruta acima. Abortando.
    exit /b
)

:: ==============================================================================
:: SECAO 3: LOCALIZAR ID DO ATIVO (CI)
:: ==============================================================================

set "id_ci="
set "full_url=%url_base%/public-api/assets-lite/?serial=!serial_number!"
set "ci_response_file=%TEMP%\invgate_ci_%RANDOM%.json"
set "ci_http="

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] [CI] Buscando ativo pelo Serial Number
    echo [DEBUG] [CI]   URL           : !full_url!
    echo [DEBUG] [CI]   Authorization : Bearer !token:~0,12!...
)

for /f "delims=" %%h in ('curl -s -o "!ci_response_file!" -w "%%{http_code}" --location "!full_url!" --header "Authorization: Bearer !token!"') do set "ci_http=%%h"

if defined DEBUG (
    echo [DEBUG] [CI]   HTTP Status: !ci_http!
    echo [DEBUG] [CI]   Resposta bruta:
    echo [DEBUG] -------------------- BODY --------------------------
    if exist "!ci_response_file!" ( type "!ci_response_file!" ) else ( echo ^(sem corpo / curl nao executou^) )
    echo.
    echo [DEBUG] ---------------------------------------------------
)

for /f "delims=" %%i in ('type "!ci_response_file!" 2^>nul ^| powershell -command "$json = $input | ConvertFrom-Json; if($json.data.Count -gt 0){ $json.data[0].id } else { Write-Host EMPTY }" 2^>nul') do (
    set "res=%%i"
    if not "!res!"=="EMPTY" set "id_ci=!res!"
)

del "!ci_response_file!" 2>nul

if defined DEBUG echo [DEBUG] [CI]   CI ID extraido: !id_ci!

if "!id_ci!"=="" (
    if defined DEBUG echo [DEBUG] [CI] Ativo nao localizado no InvGate pelo Serial Number !serial_number! ^(HTTP !ci_http!^). Abortando.
    exit /b
)

:: ==============================================================================
:: SECAO 4: ENVIO DOS DADOS
:: ==============================================================================

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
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
set "payload={\"custom_field_id\": !f_id!, \"ci_id\": !id_ci!, \"ci_type\": \"computer\", \"value\": \"!f_val!\"}"

if defined DEBUG (
    echo [DEBUG] ---------------------------------------------------
    echo [DEBUG] [SEND] Enviando Custom Field
    echo [DEBUG] [SEND]   URL          : %url_base%/public-api/v2/custom-field-value-cis/
    echo [DEBUG] [SEND]   Metodo       : POST
    echo [DEBUG] [SEND]   Custom Field : !f_id!
    echo [DEBUG] [SEND]   Valor        : "!f_val!"
    echo [DEBUG] [SEND]   Payload      : !payload!
    echo [DEBUG] [SEND]   Resposta da API:
    echo [DEBUG] -------------------- BODY --------------------------
    curl -s -w "\n[DEBUG] [SEND]   HTTP Status: %%{http_code}\n" -X "POST" "%url_base%/public-api/v2/custom-field-value-cis/" ^
        -H "accept: application/json" ^
        -H "Content-Type: application/json" ^
        -H "Authorization: Bearer !token!" ^
        -d "!payload!"
    echo.
    echo [DEBUG] ---------------------------------------------------
) else (
    :: Modo silencioso para produção
    curl -s -X "POST" "%url_base%/public-api/v2/custom-field-value-cis/" ^
        -H "accept: application/json" ^
        -H "Content-Type: application/json" ^
        -H "Authorization: Bearer !token!" ^
        -d "!payload!" >nul
)

goto :eof
