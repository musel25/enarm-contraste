# Configurar T3 Code y Antigravity

Si solo quieres estudiar, abre [ENARM Contraste](https://enarm.musel.dev/) en el navegador. Para trabajar en el repositorio con un agente, sigue estos pasos en cada equipo.

1. Abre la carpeta que clonaste en T3 Code. En **Settings → Providers → Antigravity**, comprueba que el proveedor esté instalado y activo. Inicia sesión con tu propia cuenta de Google. [Guía de T3 Code](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-antigravity.md)
2. Abre un chat nuevo con Antigravity. Envía este mensaje:

   > Lee AGENTS.md y setup.md. Ayúdame a configurar este equipo. Comprueba qué herramientas ya están disponibles y añade las que necesite. Conserva la configuración existente y dime cuándo debo iniciar sesión.

3. Para preparar o ejecutar la aplicación local, sigue la [guía de desarrollo](docs/development.md).

## Enviar cambios

1. Acepta la invitación al repositorio con tu propia cuenta de GitHub. Si usas GitHub CLI, comprueba la cuenta con `gh auth status`. Usa `gh auth login` si necesitas iniciar sesión.
2. Pide al agente que siga [AGENTS.md](AGENTS.md). Debe actualizar `main`, crear una rama para el cambio, ejecutar las pruebas, subir la rama y abrir una solicitud de cambio a `main`.
3. Pide al propietario del repositorio que revise y fusione la solicitud cuando pase la comprobación `check`. GitHub Actions publica el cambio en el VPS después de la fusión. Revisa el trabajo `deploy` en [Actions](https://github.com/musel25/enarm-contraste/actions).

## Herramientas MCP

- **Context7** para consultar documentación de bibliotecas al trabajar con el código. Es la primera herramienta que conviene añadir para ese trabajo. [Configuración de Context7 para Antigravity](https://context7.com/docs/resources/all-clients#remote-server-connection-5)
- **GitHub** si necesitas consultar incidencias o solicitudes de cambio desde el chat. Empieza con el servidor de solo lectura en `https://api.githubcopilot.com/mcp/readonly`. [Configuración del MCP de GitHub](https://github.com/github/github-mcp-server/blob/main/docs/remote-server.md#url-path-parameters)

El perfil de Antigravity que administra T3 Code tiene su propio archivo MCP. En una instalación predeterminada está en `~/.t3/userdata/providers/antigravity/<hash>/config/mcp_config.json`. `~` es tu carpeta de usuario, también en Windows. T3 usa el SHA-256 del identificador de la instancia como nombre de carpeta. Si hay varias instancias, el agente puede localizar la correcta con el identificador que figura en `providerInstances` de `~/.t3/userdata/settings.json`. [Perfil de T3 Code](https://github.com/pingdotgg/t3code/blob/main/apps/server/src/provider/antigravityAuthSupport.ts#L184-L196)

Si el archivo falta o está vacío, inicialízalo con `{"mcpServers": {}}`. Conserva las entradas existentes en `mcpServers`. Para Context7, añade una entrada `context7` con `serverUrl` igual a `https://mcp.context7.com/mcp`. Si necesitas una clave, agrégala en `headers.Authorization` con el formato `Bearer TU_CLAVE` en el archivo local. Las claves y los archivos de inicio de sesión deben quedar fuera de Git. [Formato de configuración MCP](https://antigravity.google/docs/mcp)

## Skills y comprobación

Una *skill* es una carpeta de instrucciones para una tarea repetida. Para usar una skill compartida en este proyecto, coloca la carpeta completa en `.agents/skills/<nombre>/`. Para usarla en todos tus proyectos de Antigravity, colócala en `~/.gemini/config/skills/<nombre>/`. Incluye `SKILL.md` y los archivos que usa. [Ubicaciones de skills en T3 Code](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-antigravity.md#skills-and-attachments)

Abre un chat nuevo de Antigravity en T3 Code después de los cambios. Si añadiste una skill, comprueba que aparece entre las skills del chat y pruébala. Si añadiste Context7, pídele al agente que use Context7 para buscar la documentación de `useState` en React. Si añadiste GitHub, pídele que use ese MCP para leer una solicitud de cambio de un repositorio al que tienes acceso. Comprueba que el chat muestra las llamadas y sus resultados.
