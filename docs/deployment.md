# Despliegue de ENARM Contraste

URL: https://enarm.musel.dev/.

La interfaz se publica por SSH en el VPS existente, con el alias local `my-vps`. Tiene un virtual host y certificado propios. nginx sirve los archivos desde `/var/www/enarm-contraste/site-current/`. El servicio independiente `enarm-progress.service` guarda el progreso en SQLite. Requiere Node 22.21 o posterior. El VPS usa Node 24.15. No usa el servicio del temporizador.

El registro DNS `enarm A 145.241.168.188`, TTL 60, se añadió con Chrome MCP en la cuenta Vercel del usuario. Se verificó en el servidor DNS autoritativo y en 1.1.1.1.

## Publicación automática

GitHub Actions ejecuta `check` al subir una rama o abrir una solicitud de cambio. Después de una fusión a `main`, el trabajo `deploy` publica los archivos del mismo trabajo `check` en `enarm.musel.dev`. El trabajo solo se ejecuta en el repositorio principal y con el entorno `production`, que solo admite la rama `main`.

El VPS verifica el commit, hace una copia de SQLite y cambia los enlaces `site-current` y `api-current`. Si falla la comprobación de API o versión, restaura ambos enlaces y reinicia el servicio con la versión anterior. Confirma la publicación en [Actions](https://github.com/musel25/enarm-contraste/actions) y compara [la versión publicada](https://enarm.musel.dev/version.txt) con el commit de `main`.

El entorno `production` usa el secreto `ENARM_DEPLOY_KEY` y las variables `ENARM_DEPLOY_HOST` y `ENARM_DEPLOY_KNOWN_HOSTS`. El usuario SSH `enarm-ci` solo ejecuta el comando `sudo -n /usr/local/sbin/enarm-ci-publish`. El propietario instala ese comando como `root` desde [deploy/ci-publish.sh](../deploy/ci-publish.sh). Una modificación al comando requiere actualizar la copia instalada en el VPS. La publicación automática usa la configuración de nginx y systemd ya instalada.

## Publicación manual

Usa este proceso para recuperar una publicación o aplicar cambios autorizados a la configuración de nginx o systemd.

Requisitos locales: las versiones de Node y Python fijadas en el repositorio, npm, uv 0.8.22, Chromium de Playwright, SSH y rsync. Se puede usar Chrome mediante `CHROME_PATH`. El usuario SSH debe poder ejecutar nginx, instalar archivos en `/var/www` y recargar nginx con `sudo -n`.

```sh
npm ci
uv sync
bash scripts/deploy.sh
```

El script exige un árbol limpio y un commit subido a la rama remota de seguimiento. La compilación genera ambos mazos, audita sus bases SQLite y empaqueta el servicio Node. Después ejecuta las pruebas de Python, Node y navegador. Copia `dist/` al directorio web y `dist-server/` a una versión separada del servicio. No copia PDF, mazos originales, comentarios locales ni credenciales.

Cada publicación crea `/var/www/enarm-contraste/releases/<commit>-<fecha-UTC>-standalone/`. `scripts/setup-domain.sh` prepara únicamente el servidor HTTP de `enarm.musel.dev` y obtiene su certificado con Certbot, mediante el directorio de validación existente. `scripts/deploy.sh` instala `deploy/nginx-enarm.musel.dev.conf`, respalda la configuración previa y cambia `site-current` de forma atómica. Valida nginx antes de recargarlo.

Las comprobaciones validan el commit desde el origen y la URL pública, la página, JavaScript, el manifiesto, ambos mazos, la muestra anterior y la salud del temporizador. Si falla una comprobación remota, se recuperan el enlace y la configuración anteriores del nuevo host. No se modifica la configuración de otros sitios. nginx devuelve 404 para archivos ausentes en `/study/`.

## Servicio y datos persistentes

`api-current` apunta a la versión del servidor, fuera del directorio público. El servicio se ejecuta como `enarm-progress`, escucha solo en 127.0.0.1:4187 y recibe solicitudes mediante `/api/` de nginx. `GET /api/health` comprueba su salud. Las rutas de progreso requieren un código privado en la cabecera Authorization. SQLite conserva solo el hash del código.

Las cuentas viven en la tabla `accounts` de la misma base. Cada fila guarda el usuario, la sal, el verificador scrypt de la contraseña, el código privado cifrado con AES-GCM y el hash del código. No guarda la contraseña ni el código en claro. `POST /api/account/login` devuelve el código solo con la contraseña correcta. El servicio crea la tabla al iniciar y no modifica la tabla `profiles`.

La base vive en `/var/lib/enarm-contraste/progress.sqlite`, con permisos privados. Las publicaciones y sus recuperaciones nunca reemplazan esta base. Cada escritura usa una transacción con revisión esperada. La repetición de una solicitud confirmada devuelve el mismo resultado. Los conflictos devuelven 409. Las importaciones conservan una instantánea previa por perfil.

`enarm-progress-backup.timer` ejecuta una copia en línea cada noche. El despliegue hace otra copia antes de cambiar el servicio. Se conservan las 14 instantáneas más recientes, con fecha y hora distintas, bajo `/var/lib/enarm-contraste/backups/`. Incluyen el contenido confirmado del WAL. No copies solo el archivo SQLite mientras el servicio está activo.

```sh
ssh my-vps 'sudo systemctl status enarm-progress.service --no-pager'
ssh my-vps 'sudo systemctl start enarm-progress-backup.service'
curl -fsS https://enarm.musel.dev/api/health
```

Para restaurar datos, detén el servicio y conserva primero los archivos actuales. Usa una copia validada y restaura su propietario `enarm-progress`. Reinicia el servicio y comprueba el plan con un código conocido. No restaures una copia como parte de una recuperación de código: hacerlo puede borrar respuestas posteriores a esa copia.

## Comprobar la publicación

```sh
curl -fsS https://enarm.musel.dev/version.txt
PLAYWRIGHT_BASE_URL=https://enarm.musel.dev/ npm test
```

La aplicación usa un fragmento para elegir el eje. Por ejemplo: `https://enarm.musel.dev/#ictericia`.

## Recuperar una versión

Las publicaciones conservan las versiones previas. Para recuperar una versión, el operador debe elegir los directorios del sitio y la API del mismo commit en `releases`. Actualiza `api-current` y `site-current` mediante enlaces temporales y `mv -Tf`. Reinicia `enarm-progress.service` y comprueba `/api/health` y `/version.txt`.

## Comentarios y progreso

El plan diario se guarda en el VPS y mantiene una copia en IndexedDB. El código privado queda en el navegador. Permite conectar otro dispositivo al mismo perfil. Los comentarios y las marcas de práctica libre conservan su almacenamiento anterior en el navegador. Los comentarios se comparten con Descargar comentarios o Copiar texto. La publicación no envía comentarios de forma automática.

Al cambiar solo los archivos de la web se conservan los datos locales del navegador. La app usa claves propias con prefijo `enarm-contraste-`. No modifica datos del temporizador ni de otras aplicaciones del mismo dominio.

## Compatibilidad con la primera publicación

La primera muestra permanece en `https://timer.musel.dev/grind/enarm/` y usa el enlace `current`, que este despliegue no cambia. Permite abrir y exportar los comentarios guardados en ese origen. El nuevo subdominio tiene almacenamiento separado; no copia los comentarios de forma automática.
