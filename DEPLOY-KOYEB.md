# Guía para subir el Panel de Buró Empresarial a Koyeb

Este panel ya está listo para desplegarse. Sigue estos pasos en orden.

> **Lo más importante:** Buró de Crédito **solo responde a IPs autorizadas**. El
> panel funcionará al 100% solo cuando la **IP de salida del servidor** esté
> dada de alta con Buró. Por eso antes funcionaba en Koyeb (su IP estaba
> autorizada) y dejó de funcionar al perder esa cuenta.

---

## Paso 0 — Seguridad (hazlo ya)
Como te robaron la cuenta anterior de Koyeb, **quien la tenga puede ver tus
credenciales de Buró**. Pide a Buró que **rote tu `client_secret` y la
contraseña** de `freddy024`. Cuando te den las nuevas, actualízalas en las
variables de entorno (Paso 3).

---

## Paso 1 — Subir el código a GitHub
Koyeb despliega desde un repositorio Git.

```bash
cd panel-buro-empresarial
git init
git add .
git commit -m "Panel de Buró listo para deploy"
# Crea un repo PRIVADO en github.com y luego:
git remote add origin https://github.com/TU_USUARIO/panel-buro.git
git branch -M main
git push -u origin main
```

> El archivo `.env` **no se sube** (está en `.gitignore`). Las credenciales se
> configuran como variables de entorno en Koyeb (Paso 3). Usa un repo **privado**.

---

## Paso 2 — Crear el servicio en Koyeb
1. Entra a https://app.koyeb.com → **Create App**.
2. Elige **GitHub** y selecciona tu repo `panel-buro`.
3. Build: deja que detecte el **Dockerfile** (ya está incluido en el proyecto).
4. **Exposed port / health check:** `3000`.
5. Región: elige una (recuerda la IP de salida de esa región para el Paso 4).

---

## Paso 3 — Configurar las variables de entorno en Koyeb
En la sección **Environment variables** del servicio, agrega (marca como
*Secret* las sensibles):

| Variable | Valor |
|---|---|
| `NODE_ENV` | `production` |
| `JWT_SECRET` | (genera uno largo y aleatorio) |
| `ADMIN_USERNAME` | el usuario con el que entrarás al panel |
| `ADMIN_PASSWORD` | una contraseña fuerte |
| `BURO_CLIENT_ID` | tu API Key de Buró |
| `BURO_CLIENT_SECRET` | tu client secret de Buró (el **nuevo**, ver Paso 0) |
| `BURO_USERNAME` | `freddy024` |
| `BURO_PASSWORD` | tu password de Buró (el **nuevo**) |
| `BURO_GRANT_TYPE` | `password` |
| `BURO_API_BASE_URL` | `https://apim.burodecredito.com.mx` |
| `BURO_TOKEN_URL` | `https://apim-ssg.burodecredito.com.mx:9443/auth/oauth/v2/token` |
| `DATABASE_URL` | (opcional, ver más abajo) |

> Genera el `JWT_SECRET` con:
> `node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"`

---

## Paso 4 — Autorizar la IP de Koyeb con Buró (el paso clave)
1. En Koyeb, busca la **IP de salida estática (egress/static IP)** de tu
   servicio/región (en la documentación de Koyeb o en la config del servicio).
2. Dale esa IP a Buró y pide que la **autoricen** para tu cuenta.
3. Hasta que Buró confirme la autorización, las consultas darán error
   `ECONNREFUSED ...:9443` (es el firewall de Buró, no un bug del panel).

---

## Paso 5 — Verificar `grant_type`
El panel está configurado con `grant_type=password` (porque Buró te dio
usuario y contraseña). Si al consultar el token Buró responde con un error de
tipo de concesión, cambia en Koyeb la variable `BURO_GRANT_TYPE` a
`client_credentials` y vuelve a desplegar. (No requiere tocar código.)

---

## Paso 6 — Probar
1. Abre la URL pública que te da Koyeb (`https://tu-app.koyeb.app`).
2. Inicia sesión con `ADMIN_USERNAME` / `ADMIN_PASSWORD`.
3. Consulta un RFC. Si la IP ya está autorizada, verás los datos de Buró.

---

## Base de datos (opcional — historial de consultas)
El panel **funciona sin base de datos** (solo no guarda historial). Si quieres
historial:
1. Crea una MySQL gratuita/administrada (Aiven, Railway, PlanetScale, etc.).
2. Pon su cadena en `DATABASE_URL`
   (`mysql://usuario:pass@host:3306/basededatos`).
3. Crea las tablas ejecutando, una vez, con esa `DATABASE_URL`:
   `npm run db:push`
