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

### Configuração

Veja a "AREA DE CONFIGURACAO" para detalhes de configuração. Inclui caminhos, credenciais de API e IDs de campos.