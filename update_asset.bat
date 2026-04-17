@echo off
setlocal enabledelayedexpansion

:: ==============================================================================
:: AREA DE CONFIGURACAO
:: ==============================================================================

:: 1. Caminho do arquivo properties local
set "properties_file=C:\pm.properties.txt"

:: 2. Credenciais e API do InvGate
set "url_base=https://your-instance.invgate.net"
set "client_id=YOUR_CLIENT_ID"
set "client_secret=YOUR_CLIENT_SECRET"

:: 3. IDs dos Custom Fields no InvGate (Substitua pelos IDs reais do seu ambiente)
set "id_field_Boardpass=01"
set "id_field_Bagtag=02"
set "id_field_ATB_TK180=03"
set "id_field_BTP_TK180=04"
set "id_field_Hardcopy=05"
set "id_field_Timestamp=06"

:: ==============================================================================
:: MODO DEBUG
:: ==============================================================================
set "DEBUG="
if /I "%~1"=="-d" (
    set "DEBUG=1"
    echo [DEBUG] Modo Debug Ativado.
)

:: ==============================================================================
:: SECAO 1: EXTRACAO DE DADOS
:: ==============================================================================

:: Definir valores padrao como vazios. 
:: O DVN diz: "Remocao do codigo do asset quando nao encontrado"
set "val_Boardpass=empty"
set "val_Bagtag=empty"
set "val_ATB_TK180=empty"
set "val_BTP_TK180=empty"
set "val_Hardcopy=empty"

:: Gerar Timestamp no formato exigido pela API (ISO 8601: YYYY-MM-DDTHH:mm:ssZ)
for /f "usebackq" %%t in (`powershell -command "(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')"`) do (
    set "val_Timestamp=%%t"
)

if exist "%properties_file%" (
    if defined DEBUG echo [DEBUG] Lendo arquivo: %properties_file%

    :: Busca sequencial e resiliente para os 5 tipos de impressoras (DVN Secao 5)
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_Boardpass.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_Boardpass=%%v"
    
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_Bagtag.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_Bagtag=%%v"
    
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_ATB-TK180.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_ATB_TK180=%%v"
    
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_BTP-TK180.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_BTP_TK180=%%v"
    
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_HARDCOPY.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_Hardcopy=%%v"

) else (
    if defined DEBUG echo [DEBUG] Arquivo %properties_file% nao encontrado. Valores serao reportados vazios ao asset.
)

if defined DEBUG (
    echo [DEBUG] Resultados encontrados:
    echo [DEBUG] Boardpass  : !val_Boardpass!
    echo [DEBUG] Bagtag     : !val_Bagtag!
    echo [DEBUG] ATB-TK180  : !val_ATB_TK180!
    echo [DEBUG] BTP-TK180  : !val_BTP_TK180!
    echo [DEBUG] Hardcopy   : !val_Hardcopy!
    echo [DEBUG] Time Stamp : !val_Timestamp!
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
for /f "delims=" %%i in ('curl -s --location "!full_url!" --header "Authorization: Bearer !token!" 2^>nul ^| powershell -command "$json = $input | ConvertFrom-Json; if($json.data.Count -gt 0){ $json.data[0].id } else { write-host 'EMPTY' }"') do (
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
:: Chamando a funcao de envio para cada um dos 5 tipos
call :SendToInvGate "%id_field_Boardpass%" "!val_Boardpass!"
call :SendToInvGate "%id_field_Bagtag%" "!val_Bagtag!"
call :SendToInvGate "%id_field_ATB_TK180%" "!val_ATB_TK180!"
call :SendToInvGate "%id_field_BTP_TK180%" "!val_BTP_TK180!"
call :SendToInvGate "%id_field_Hardcopy%" "!val_Hardcopy!"
call :SendToInvGate "%id_field_Timestamp%" "!val_Timestamp!"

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