@echo off
setlocal enabledelayedexpansion

:: ==============================================================================
:: CRIAR_EXE.BAT
:: ------------------------------------------------------------------------------
:: Descrição  : Converte o arquivo update_asset.bat em um executável (.exe)
::              utilizando o iexpress, ferramenta nativa do Windows.
::              Nenhuma instalação adicional é necessária.
::
:: Uso        : Basta executar este arquivo com duplo clique ou pelo terminal.
::              O arquivo update_asset.exe será gerado na mesma pasta.
::
:: Pré-requisito : O arquivo update_asset.bat deve estar na mesma pasta
::                 que este script.
::
:: Autor      : Gerado para uso interno / distribuição ao cliente
:: ==============================================================================

echo.
echo ============================================================
echo   Gerador de EXE - update_asset
echo ============================================================
echo.

:: ------------------------------------------------------------------------------
:: PASSO 1: Determinar a pasta onde este script está sendo executado
:: ------------------------------------------------------------------------------
:: A variável %~dp0 retorna o caminho completo da pasta do script,
:: incluindo a barra final (ex: C:\Users\...\assets-custom-fields\)
set "PASTA_SCRIPT=%~dp0"

:: Remover a barra final do caminho para uso nos campos do iexpress
set "PASTA=%PASTA_SCRIPT:~0,-1%"

:: Definir os caminhos completos dos arquivos de entrada e saída
set "ARQUIVO_BAT=%PASTA%\update_asset.bat"
set "ARQUIVO_EXE=%PASTA%\update_asset.exe"
set "ARQUIVO_SED=%PASTA%\iexpress_config.sed"

echo [1/4] Verificando arquivos necessarios...

:: ------------------------------------------------------------------------------
:: PASSO 2: Verificar se o arquivo .bat de origem existe
:: ------------------------------------------------------------------------------
if not exist "%ARQUIVO_BAT%" (
    echo.
    echo [ERRO] O arquivo update_asset.bat nao foi encontrado em:
    echo        %PASTA%
    echo.
    echo        Certifique-se de que criar_exe.bat e update_asset.bat
    echo        estao na mesma pasta e tente novamente.
    echo.
    pause
    exit /b 1
)

echo        OK - update_asset.bat encontrado.
echo.
echo [2/4] Criando arquivo de configuracao do iexpress...

:: ------------------------------------------------------------------------------
:: PASSO 3: Gerar o arquivo .SED (Self Extraction Directive)
:: ------------------------------------------------------------------------------
:: O iexpress utiliza um arquivo .SED como "receita" para construir o .exe.
:: O formato correto exige três seções bem definidas:
::
::   [Options]    -> Referencia as variáveis com %NomeDaVar% (não os valores diretos)
::   [Strings]    -> Define os valores reais de cada variável, incluindo FILE0
::   [SourceFiles]  -> Lista as pastas de origem
::   [SourceFiles0] -> Lista os arquivos a empacotar usando %FILE0%
::
:: Campos importantes:
::   TargetName   -> Caminho completo do .exe gerado
::   FriendlyName -> Nome exibido no processo de empacotamento
::   AppLaunched  -> Comando executado ao rodar o .exe
::   FILE0        -> Nome do arquivo .bat a empacotar (definido em [Strings])
:: ------------------------------------------------------------------------------
(
    echo [Version]
    echo Class=IEXPRESS
    echo SEDVersion=3
    echo [Options]
    echo PackagePurpose=InstallApp
    echo ShowInstallProgramWindow=0
    echo HideExtractAnimation=1
    echo UseLongFileName=1
    echo InsideCompressed=0
    echo CAB_FixedSize=0
    echo CAB_ResvCodeSigning=0
    echo RebootMode=N
    echo InstallPrompt=%%InstallPrompt%%
    echo DisplayLicense=%%DisplayLicense%%
    echo FinishMessage=%%FinishMessage%%
    echo TargetName=%%TargetName%%
    echo FriendlyName=%%FriendlyName%%
    echo AppLaunched=%%AppLaunched%%
    echo PostInstallCmd=%%PostInstallCmd%%
    echo AdminQuietInstCmd=%%AdminQuietInstCmd%%
    echo UserQuietInstCmd=%%UserQuietInstCmd%%
    echo SourceFiles=SourceFiles
    echo [Strings]
    echo InstallPrompt=
    echo DisplayLicense=
    echo FinishMessage=
    echo TargetName=%ARQUIVO_EXE%
    echo FriendlyName=Update Asset - InvGate
    echo AppLaunched=powershell -WindowStyle Hidden -NonInteractive -Command "cmd /c update_asset.bat"
    echo PostInstallCmd=^<None^>
    echo AdminQuietInstCmd=
    echo UserQuietInstCmd=
    echo FILE0="update_asset.bat"
    echo [SourceFiles]
    echo SourceFiles0=%PASTA%\
    echo [SourceFiles0]
    echo %%FILE0%%=
) > "%ARQUIVO_SED%"

echo        OK - Configuracao criada em: iexpress_config.sed
echo.
echo [3/4] Executando iexpress para gerar o .exe...
echo        Aguarde, isso pode levar alguns segundos...
echo.

:: ------------------------------------------------------------------------------
:: PASSO 4: Executar o iexpress em modo silencioso
:: ------------------------------------------------------------------------------
:: /Q  -> Modo silencioso (sem interface gráfica do iexpress)
:: /M  -> Não exibe mensagens de erro do iexpress (erros capturados abaixo)
::
:: IMPORTANTE: O iexpress nao lida bem com paths entre aspas quando ha espacos.
:: A solucao e mudar para a pasta do script e passar apenas o nome do arquivo .sed,
:: evitando que o iexpress concatene o diretorio atual com o path absoluto.
:: ------------------------------------------------------------------------------
pushd "%PASTA%"
iexpress /Q /M iexpress_config.sed
popd

:: ------------------------------------------------------------------------------
:: PASSO 5: Verificar se o .exe foi gerado com sucesso
:: ------------------------------------------------------------------------------
if exist "%ARQUIVO_EXE%" (
    echo [4/4] Limpando arquivos temporarios...
    del /q "%ARQUIVO_SED%" 2>nul
    echo        OK - Arquivo temporario removido.
    echo.
    echo ============================================================
    echo   SUCESSO!
    echo   Executavel gerado em:
    echo   %ARQUIVO_EXE%
    echo ============================================================
    echo.
    echo   Distribua o arquivo update_asset.exe ao cliente.
    echo   Ele pode ser executado com duplo clique ou via terminal.
    echo.
) else (
    echo.
    echo ============================================================
    echo   [ERRO] O arquivo .exe nao foi gerado.
    echo ============================================================
    echo.
    echo   Possiveis causas:
    echo   - iexpress nao encontrado neste sistema
    echo   - Permissao insuficiente para gravar na pasta de destino
    echo   - Caminho do arquivo contem caracteres especiais
    echo.
    echo   Arquivo de configuracao mantido para analise:
    echo   %ARQUIVO_SED%
    echo.
)

pause
