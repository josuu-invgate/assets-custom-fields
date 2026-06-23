# Assets Custom Fields Updater / Actualizador de Campos Personalizados de Activos / Atualizador de Campos Personalizados de Ativos

## English

This project provides a batch script to update custom fields in InvGate for assets based on data extracted from a local properties file.

### Description

The `update_asset.bat` script reads configuration from "AREA DE CONFIGURACAO", extracts printer information from a properties file, and updates corresponding custom fields in InvGate via API. It handles fields like Boardpass, Bagtag, ATB-TK180, BTP-TK180, Hardcopy, and a timestamp.

### Requirements

- Windows environment
- curl (usually available in Windows 10+)
- PowerShell
- Access to InvGate instance

### Setup

1. Clone or download the repository.
2. Edit the "AREA DE CONFIGURACAO" area with your InvGate credentials and custom field IDs.
3. Ensure the properties file path is correct in the "AREA DE CONFIGURACAO" area.
4. Once it has been modified with the credential, custom field IDs. and the file path, save the file.
5. use the script deployment software that you preferedto deploy the script. 

### Usage

Run `update_asset.bat` to update the asset.

For debug mode: `update_asset.bat -d`

### Generating an EXE for deployment

Once the script has been tested and approved, it can be packaged as a standalone `.exe` using the included `criar_exe.bat` script. This uses **iexpress**, a tool built into Windows — no additional software required.

1. Make sure `update_asset.bat` and `criar_exe.bat` are in the same folder.
2. Run `criar_exe.bat` with a double-click.
3. The file `update_asset.exe` will be generated in the same folder.
4. Deploy `update_asset.exe` to the target machines using your preferred software deployment tool.

> The generated `.exe` is self-contained and can be executed silently without a visible CMD window.

### Deploying via Microsoft Intune (Win32 App)

To deploy via Intune, use the included `criar_intunewin.bat` script to package the app in `.intunewin` format using Microsoft's official **Win32 Content Prep Tool** (downloaded automatically if not present).

**Recommended order:**
```
1. Test update_asset.bat locally
2. Run criar_exe.bat   → generates update_asset.exe
3. Run criar_intunewin.bat → generates update_asset.intunewin
4. Upload to Intune
```

**Intune configuration (after upload):**
| Field | Value |
|---|---|
| App type | Windows app (Win32) |
| Install command | `cmd /c update_asset.exe` |
| Run as | System |
| Architecture | 64-bit |
| Detection rule | Per your environment |

### Configuration

See "AREA DE CONFIGURACAO" area for configuration details. It includes paths, API credentials, and field IDs.

---

## Español

Este proyecto proporciona un script por lotes para actualizar campos personalizados en InvGate para activos basados en datos extraídos de un archivo de propiedades local.

### Descripción

El script `update_asset.bat` lee la configuración de "AREA DE CONFIGURACAO", extrae información de impresoras de un archivo de propiedades y actualiza los campos personalizados correspondientes en InvGate a través de API. Maneja campos como Boardpass, Bagtag, ATB-TK180, BTP-TK180, Hardcopy y una marca de tiempo.

### Requisitos

- Entorno Windows
- curl (generalmente disponible en Windows 10+)
- PowerShell
- Acceso a instancia de InvGate

### Configuración

1. Clona o descarga el repositorio.
2. Edita la "AREA DE CONFIGURACAO" con tus credenciales de InvGate y IDs de campos personalizados.
3. Asegúrate de que la ruta del archivo de propiedades sea correcta en la "AREA DE CONFIGURACAO".
4. Una vez modificado con las credenciales, IDs de campos personalizados y la ruta del archivo, guarda el archivo.
5. Usa el software de despliegue de scripts que prefieras para desplegar el script.

### Uso

Ejecuta `update_asset.bat` para actualizar el activo.

Para modo debug: `update_asset.bat -d`

### Generación de EXE para despliegue

Una vez que el script ha sido probado y aprobado, puede empaquetarse como `.exe` usando el script incluido `criar_exe.bat`. Utiliza **iexpress**, una herramienta nativa de Windows — sin instalación adicional.

1. Asegúrate de que `update_asset.bat` y `criar_exe.bat` estén en la misma carpeta.
2. Ejecuta `criar_exe.bat` con doble clic.
3. El archivo `update_asset.exe` se generará en la misma carpeta.
4. Despliega `update_asset.exe` en los equipos destino usando tu herramienta de despliegue preferida.

> El `.exe` generado es autónomo y puede ejecutarse de forma silenciosa sin ventana CMD visible.

### Despliegue vía Microsoft Intune (Win32 App)

Para desplegar vía Intune, usa el script incluido `criar_intunewin.bat`. Empaqueta la app en formato `.intunewin` usando la herramienta oficial de Microsoft (**Win32 Content Prep Tool**), descargada automáticamente si no está presente.

**Orden recomendado:**
```
1. Probar update_asset.bat localmente
2. Ejecutar criar_exe.bat      → genera update_asset.exe
3. Ejecutar criar_intunewin.bat → genera update_asset.intunewin
4. Subir a Intune
```

**Configuración en Intune (al subir el paquete):**
| Campo | Valor |
|---|---|
| Tipo de app | Windows app (Win32) |
| Comando instalar | `cmd /c update_asset.exe` |
| Ejecutar como | System |
| Arquitectura | 64-bit |
| Regla de detección | Según tu entorno |

### Configuración

Ver la "AREA DE CONFIGURACAO" para detalles de configuración. Incluye rutas, credenciales de API e IDs de campos.

---

## Português

Este projeto fornece um script em lote para atualizar campos personalizados no InvGate para ativos com base em dados extraídos de um arquivo de propriedades local.

### Descrição

O script `update_asset.bat` lê a configuração de "AREA DE CONFIGURACAO", extrai informações de impressoras de um arquivo de propriedades e atualiza os campos personalizados correspondentes no InvGate via API. Ele lida com campos como Boardpass, Bagtag, ATB-TK180, BTP-TK180, Hardcopy e um timestamp.

### Requisitos

- Ambiente Windows
- curl (geralmente disponível no Windows 10+)
- PowerShell
- Acesso à instância InvGate

### Configuração

1. Clone ou baixe o repositório.
2. Edite a "AREA DE CONFIGURACAO" com suas credenciais do InvGate e IDs de campos personalizados.
3. Certifique-se de que o caminho do arquivo de propriedades esteja correto na "AREA DE CONFIGURACAO".
4. Uma vez modificado com as credenciais, IDs de campos personalizados e o caminho do arquivo, salve o arquivo.
5. Use o software de implantação de scripts que preferir para implantar o script.

### Uso

Execute `update_asset.bat` para atualizar o ativo.

Para modo debug: `update_asset.bat -d`

### Geração do EXE para implantação

Após o script ser testado e aprovado, ele pode ser empacotado como `.exe` utilizando o script incluso `criar_exe.bat`. Ele usa o **iexpress**, ferramenta nativa do Windows — sem necessidade de instalação adicional.

1. Certifique-se de que `update_asset.bat` e `criar_exe.bat` estejam na mesma pasta.
2. Execute `criar_exe.bat` com um duplo clique.
3. O arquivo `update_asset.exe` será gerado na mesma pasta.
4. Implante o `update_asset.exe` nos computadores de destino usando a ferramenta de implantação de sua preferência.

> O `.exe` gerado é autônomo e pode ser executado de forma silenciosa, sem janela do CMD visível.

### Implantação via Microsoft Intune (Win32 App)

Para implantar via Intune, utilize o script incluso `criar_intunewin.bat`. Ele empacota o app no formato `.intunewin` usando a ferramenta oficial da Microsoft (**Win32 Content Prep Tool**), baixada automaticamente caso não esteja presente.

**Ordem recomendada:**
```
1. Testar o update_asset.bat localmente
2. Executar criar_exe.bat       → gera update_asset.exe
3. Executar criar_intunewin.bat → gera update_asset.intunewin
4. Fazer upload no Intune
```

**Configuração no Intune (ao fazer upload do pacote):**
| Campo | Valor |
|---|---|
| Tipo de app | Windows app (Win32) |
| Comando de instalação | `cmd /c update_asset.exe` |
| Executar como | System |
| Arquitetura | 64-bit |
| Regra de detecção | Conforme seu ambiente |

### Configuração

Veja a "AREA DE CONFIGURACAO" para detalhes de configuração. Inclui caminhos, credenciais de API e IDs de campos.