@echo off
setlocal enabledelayedexpansion

:: ==============================================================================
:: CRIAR_INTUNEWIN.BAT
:: ------------------------------------------------------------------------------
:: Descrição  : Empacota o update_asset (.exe ou .bat) no formato .intunewin,
::              pronto para ser implantado via Microsoft Intune como Win32 App.
::
:: Ferramenta : Utiliza o IntuneWinAppUtil.exe, ferramenta oficial da Microsoft.
::              Se não estiver na pasta, o script faz o download automaticamente
::              do repositório oficial:
::              https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool
::
:: Uso        : Execute este arquivo com duplo clique ou pelo terminal.
::              O arquivo update_asset.intunewin será gerado na mesma pasta.
::
:: Pré-requisito : update_asset.exe (preferencial) ou update_asset.bat
::                 devem estar na mesma pasta que este script.
::
:: Deploy no Intune (após gerar o .intunewin):
::   - Tipo de app      : Windows app (Win32)
::   - Comando instalar : cmd /c update_asset.bat  (ou update_asset.exe)
::   - Executar como    : System
::   - Arquitetura      : 64-bit
:: ==============================================================================

echo.
echo ============================================================
echo   Gerador de .intunewin - update_asset
echo ============================================================
echo.

:: ------------------------------------------------------------------------------
:: PASSO 1: Determinar a pasta de trabalho
:: ------------------------------------------------------------------------------
set "PASTA=%~dp0"
set "PASTA=%PASTA:~0,-1%"

set "INTUNE_TOOL=%PASTA%\IntuneWinAppUtil.exe"
set "ARQUIVO_SAIDA=%PASTA%\update_asset.intunewin"

echo [1/4] Verificando arquivo de origem...

:: ------------------------------------------------------------------------------
:: PASSO 2: Determinar qual arquivo empacotar
:: ------------------------------------------------------------------------------
:: Prioridade: .exe > .bat
:: O .exe é preferencial pois não depende de cmd.exe para ser invocado pelo Intune.
:: ------------------------------------------------------------------------------
set "ARQUIVO_FONTE="

if exist "%PASTA%\update_asset.exe" (
    set "ARQUIVO_FONTE=update_asset.exe"
    echo        OK - Usando update_asset.exe ^(recomendado^)
) else if exist "%PASTA%\update_asset.bat" (
    set "ARQUIVO_FONTE=update_asset.bat"
    echo        AVISO - update_asset.exe nao encontrado. Usando update_asset.bat
    echo        Dica: Execute criar_exe.bat primeiro para gerar o .exe.
) else (
    echo.
    echo [ERRO] Nenhum arquivo de origem encontrado.
    echo        Certifique-se de que update_asset.exe ou update_asset.bat
    echo        estao na mesma pasta que este script.
    echo.
    pause
    exit /b 1
)

echo.
echo [2/4] Verificando IntuneWinAppUtil.exe...

:: ------------------------------------------------------------------------------
:: PASSO 3: Verificar ou baixar o IntuneWinAppUtil.exe
:: ------------------------------------------------------------------------------
:: O IntuneWinAppUtil.exe é a ferramenta oficial da Microsoft para empacotar
:: aplicativos Win32 para o Intune. Caso não esteja presente na pasta,
:: o script realiza o download direto do repositório oficial no GitHub.
:: ------------------------------------------------------------------------------
if exist "%INTUNE_TOOL%" (
    echo        OK - IntuneWinAppUtil.exe ja esta presente na pasta.
) else (
    echo        IntuneWinAppUtil.exe nao encontrado. Iniciando download...
    echo        Fonte: github.com/microsoft/Microsoft-Win32-Content-Prep-Tool
    echo.

    powershell -command ^
        "try { ^
            $url = 'https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool/raw/master/IntuneWinAppUtil.exe'; ^
            $dest = '%INTUNE_TOOL%'; ^
            Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing; ^
            Write-Host 'Download concluido.' ^
        } catch { ^
            Write-Host ('ERRO: ' + $_.Exception.Message); ^
            exit 1 ^
        }"

    if not exist "%INTUNE_TOOL%" (
        echo.
        echo [ERRO] Falha no download do IntuneWinAppUtil.exe.
        echo.
        echo        Baixe manualmente em:
        echo        https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool
        echo.
        echo        Coloque o IntuneWinAppUtil.exe na pasta:
        echo        %PASTA%
        echo.
        pause
        exit /b 1
    )

    echo        OK - Download concluido.
)

echo.
echo [3/4] Empacotando %ARQUIVO_FONTE% no formato .intunewin...
echo        Aguarde...
echo.

:: ------------------------------------------------------------------------------
:: PASSO 4: Executar o empacotamento
:: ------------------------------------------------------------------------------
:: Parametros do IntuneWinAppUtil:
::   -c  -> Pasta de origem (onde estao os arquivos a empacotar)
::   -s  -> Arquivo principal a executar (entry point do pacote)
::   -o  -> Pasta de destino do .intunewin gerado
::   -q  -> Modo silencioso (sem perguntas interativas)
:: ------------------------------------------------------------------------------
"%INTUNE_TOOL%" -c "%PASTA%" -s "%ARQUIVO_FONTE%" -o "%PASTA%" -q

:: ------------------------------------------------------------------------------
:: PASSO 5: Verificar resultado
:: ------------------------------------------------------------------------------
if exist "%ARQUIVO_SAIDA%" (
    echo [4/4] Pacote gerado com sucesso.
    echo.
    echo ============================================================
    echo   SUCESSO!
    echo   Pacote gerado em:
    echo   %ARQUIVO_SAIDA%
    echo ============================================================
    echo.
    echo   Proximos passos no Intune:
    echo   -------------------------------------------------------
    echo   1. Acesse: Intune ^> Apps ^> Windows ^> Add
    echo   2. Tipo de app    : Windows app ^(Win32^)
    echo   3. Selecione o arquivo: update_asset.intunewin
    echo   4. Comando instalar   : powershell -WindowStyle Hidden
    echo                           -NonInteractive -Command
    echo                           "cmd /c %ARQUIVO_FONTE%"
    echo   5. Executar como      : System
    echo   6. Configure a regra de deteccao conforme seu ambiente
    echo   -------------------------------------------------------
    echo.
    echo   IMPORTANTE: O comando acima garante execucao silenciosa,
    echo   sem janela CMD visivel para o usuario final.
    echo.
) else (
    echo.
    echo ============================================================
    echo   [ERRO] O arquivo .intunewin nao foi gerado.
    echo ============================================================
    echo.
    echo   Possiveis causas:
    echo   - Permissao insuficiente para gravar na pasta de destino
    echo   - IntuneWinAppUtil.exe corrompido ^(delete e tente novamente^)
    echo   - Caminho do arquivo contem caracteres especiais
    echo.
)

pause
