# Configurar T3 Code y Antigravity

Si solo quieres estudiar, abre [ENARM Contraste](https://enarm.musel.dev/) en el navegador. Para trabajar en el repositorio con un agente, sigue estos pasos en cada equipo.

1. Abre la carpeta que clonaste en T3 Code. En **Settings → Providers → Antigravity**, comprueba que el proveedor esté instalado y activo. Inicia sesión con tu propia cuenta de Google. [Guía de T3 Code](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-antigravity.md)
2. Abre un chat nuevo con Antigravity. Envía este mensaje:

   > Lee AGENTS.md y setup.md. Ayúdame a configurar este equipo. Comprueba qué herramientas ya están disponibles y añade las que necesite. Conserva la configuración existente y dime cuándo debo iniciar sesión.

3. Para preparar o ejecutar la aplicación local, sigue la [guía de desarrollo](docs/development.md).

## Herramientas MCP

- **Context7** para consultar documentación de bibliotecas al trabajar con el código. Es la primera herramienta que conviene añadir para ese trabajo. [Configuración de Context7](https://github.com/upstash/context7#installation)
- **GitHub** si necesitas consultar incidencias o solicitudes de cambio desde el chat. Empieza con acceso de solo lectura. [MCP oficial de GitHub](https://github.com/github/github-mcp-server)

El perfil de Antigravity que administra T3 Code tiene su propio archivo MCP. En una instalación predeterminada está en `~/.t3/userdata/providers/antigravity/<instancia>/config/mcp_config.json`. `~` es tu carpeta de usuario, también en Windows. Si hay varias instancias, identifica la que usa el chat antes de editar el archivo. Conserva las entradas existentes en `mcpServers`. Para Context7, añade una entrada `context7` con `serverUrl` igual a `https://mcp.context7.com/mcp`. Si necesitas una clave, guárdala en la configuración local según la guía de Context7. Las claves y los archivos de inicio de sesión deben quedar fuera de Git. [Perfil de T3 Code](https://github.com/pingdotgg/t3code/blob/main/apps/server/src/provider/antigravityAuthSupport.ts#L184-L196) · [Formato de configuración MCP](https://antigravity.google/docs/mcp)

## Skills y comprobación

Una *skill* es una carpeta de instrucciones para una tarea repetida. Para usar una skill compartida en este proyecto, coloca la carpeta completa en `.agents/skills/<nombre>/`. Para usarla en todos tus proyectos de Antigravity, colócala en `~/.gemini/config/skills/<nombre>/`. Incluye `SKILL.md` y los archivos que usa. [Ubicaciones de skills en T3 Code](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-antigravity.md#skills-and-attachments)

Abre un chat nuevo de Antigravity en T3 Code después de los cambios. Si añadiste una skill, comprueba que aparece entre las skills del chat y pruébala. Si añadiste Context7, pídele al agente que use Context7 para buscar la documentación de `useState` en React. Comprueba que el chat muestra una llamada a Context7 y su resultado.
