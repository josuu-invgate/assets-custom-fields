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
set "id_field_Timestamp=05"

:: ==============================================================================
:: MODO DEBUG
:: ==============================================================================
set "DEBUG="
if /I "%~1"=="-d" (
    set "DEBUG=1"
    echo [DEBUG] Modo Debug Ativado.
)

:: ==============================================================================
:: SECAO 1: EXTRACAO DE DADOS E TIMESTAMP
:: ==============================================================================

:: Definir valores padrão
set "val_Boardpass=Sem Data"
set "val_Bagtag=Sem Data"
set "val_ATB_TK180=Sem Data"
set "val_BTP_TK180=Sem Data"

:: Gerar Timestamp (Formato: YYYY-MM-DD HH:mm:ss)
for /f "usebackq delims=" %%t in (`powershell -command "Get-Date -Format 'yyyy-MM-dd'"`) do (
    set "val_Timestamp=%%t"
)

if exist "%properties_file%" (
    if defined DEBUG echo [DEBUG] Lendo arquivo: %properties_file%

    :: Busca para Boardpass
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_Boardpass.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_Boardpass=%%v"

    :: Busca para Bagtag
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_Bagtag.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_Bagtag=%%v"

    :: Busca para ATB-TK180
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_ATB-TK180.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_ATB_TK180=%%v"

    :: Busca para BTP-TK180
    for /f "tokens=2 delims==" %%v in ('findstr /C:"hostaccess.sjpm.SESSION_BTP-TK180.commlink.JSAPI.lineIATA" "%properties_file%" 2^>nul') do set "val_BTP_TK180=%%v"
)

if defined DEBUG (
    echo [DEBUG] Boardpass: !val_Boardpass!
    echo [DEBUG] Bagtag:    !val_Bagtag!
    echo [DEBUG] ATB:       !val_ATB_TK180!
    echo [DEBUG] BTP:       !val_BTP_TK180!
    echo [DEBUG] Time:      !val_Timestamp!
)

:: ==============================================================================
:: SECAO 2: IDENTIFICACAO DO SISTEMA E AUTENTICACAO
:: ==============================================================================

set "hostname=%COMPUTERNAME%"
for /f "usebackq delims=" %%s in (`powershell -command "(Get-CimInstance Win32_Bios).SerialNumber.Trim()" 2^>nul`) do set "serial_number=%%s"

:: Obter Token OAuth2
for /f "delims=" %%a in ('curl -s --location "%url_base%/oauth2/token/" ^
    --header "Content-Type: application/x-www-form-urlencoded" ^
    --data-urlencode "client_id=%client_id%" ^
    --data-urlencode "client_secret=%client_secret%" ^
    --data-urlencode "grant_type=client_credentials" ^
    ^| powershell -command "$input | ConvertFrom-Json | Select-Object -ExpandProperty access_token" 2^>nul') do (
    set "token=%%a"
)

if "!token!"=="" (
    if defined DEBUG echo [DEBUG] Erro de Autenticacao.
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

if "!id_ci!"=="" (
    if defined DEBUG echo [DEBUG] Ativo nao localizado.
    exit /b
)

:: ==============================================================================
:: SECAO 4: ENVIO DOS DADOS (LOOP PARA 5 CAMPOS)
:: ==============================================================================

:: Mapeamento de IDs e Valores para o loop
:: O formato e "ID_DO_CAMPO:VALOR"
for %%A in (
    "%id_field_Boardpass%:%val_Boardpass%"
    "%id_field_Bagtag%:%val_Bagtag%"
    "%id_field_ATB_TK180%:%val_ATB_TK180%"
    "%id_field_BTP_TK180%:%val_BTP_TK180%"
    "%id_field_Timestamp%:%val_Timestamp%"
) do (
    for /f "tokens=1,2 delims=:" %%G in (%%A) do (
        set "f_id=%%G"
        set "f_val=%%H"

        if defined DEBUG echo [DEBUG] Enviando Campo !f_id! com valor !f_val!...

        curl -s -X "POST" "%url_base%/public-api/v2/custom-field-value-cis/" ^
            -H "accept: application/json" ^
            -H "Content-Type: application/json" ^
            -H "Authorization: Bearer !token!" ^
            -d "{\"custom_field_id\": !f_id!, \"ci_id\": !id_ci!, \"ci_type\": \"computer\", \"value\": \"!f_val!\"}" >nul
            
    )
)

if defined DEBUG echo [DEBUG] Processo concluido com sucesso.
exit /b