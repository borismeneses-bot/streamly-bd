# Streamly — Proyecto Final de Base de Datos

Sistema de base de datos relacional para una plataforma de streaming de
contenido digital (tipo Netflix), desarrollado para el curso de Base de
Datos — TECSUP Arequipa.

Incluye:
- Modelo relacional con **10 tablas** normalizadas hasta 3FN (Oracle SQL).
- Informe final en Word, formato APA (`docs/Informe_Final_Streamly.docx`).
- Página web (Flask + HTML/CSS/JS) que muestra el catálogo, planes,
  cuenta de usuario, el informe y el diagrama ER, **leyendo datos en vivo
  desde Oracle**.

```
proyecto_netflix/
├── sql/
│   ├── 01_crear_tablas.sql       ← Crea las 10 tablas con PK, FK y CHECK
│   ├── 02_insertar_datos.sql     ← Datos de ejemplo para probar el sistema
│   └── 03_vistas_indices.sql     ← Vistas, índices y consultas de apoyo
├── web/
│   ├── app.py                    ← Backend Flask (API + páginas)
│   ├── requirements.txt
│   ├── .env.example               ← Plantilla de credenciales (copiar a .env)
│   ├── templates/                ← Páginas HTML (Jinja2)
│   └── static/                   ← CSS, JS e imágenes
└── docs/
    └── Informe_Final_Streamly.docx
```

---

## 1. Crear la base de datos en Oracle

Necesitas un Oracle accesible (cualquiera de estas opciones funciona):

- **Oracle XE local** (gratis, se instala en tu laptop o en una VM).
- **Oracle Cloud Free Tier** (Autonomous Database, gratis, accesible desde
  internet — recomendado para que el grupo no dependa de una sola laptop).

### Opción recomendada: Oracle Cloud Free Tier
1. Crea una cuenta gratuita en https://www.oracle.com/cloud/free/
2. Crea una instancia **Autonomous Database** (tipo "Always Free").
3. Descarga el **wallet** (credenciales de conexión) desde la consola.
4. Anota el nombre del servicio de conexión (ej. `midb_high`).

### Ejecutar los scripts
Conéctate con SQL Developer, SQL*Plus, o la consola web de Oracle (SQL Worksheet) y ejecuta en este orden:

```sql
@01_crear_tablas.sql
@02_insertar_datos.sql
@03_vistas_indices.sql
```

Verifica que las 10 tablas existan:
```sql
SELECT table_name FROM user_tables ORDER BY table_name;
```

---

## 2. Configurar y correr la página web (Flask)

### Paso a paso
```bash
cd web
python3 -m venv venv
source venv/bin/activate        # En Windows: venv\Scripts\activate

pip install -r requirements.txt

cp .env.example .env
# Edita .env y coloca tu DB_USER, DB_PASSWORD y DB_DSN reales
```

Si usas Oracle Cloud con wallet, descomprime el wallet en una carpeta (ej.
`web/wallet/`) y en `DB_DSN` usa el alias TNS (ej. `midb_high`), además de
definir la variable de entorno `TNS_ADMIN` apuntando a esa carpeta antes de
correr la app:

```bash
export TNS_ADMIN=$(pwd)/wallet     # Linux/Mac
set TNS_ADMIN=%cd%\wallet          # Windows (cmd)
```

### Levantar el servidor
```bash
python app.py
```
Abre `http://localhost:5000` en el navegador. Deberías ver el catálogo
cargado directamente desde tus tablas Oracle.

---

## 3. Subir el proyecto a GitHub

```bash
git init
git add .
git commit -m "Proyecto final: base de datos Streamly"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/streamly-bd.git
git push -u origin main
```

**Importante:** el archivo `.env` (con tus contraseñas reales) **nunca**
se sube a GitHub — el `.gitignore` incluido ya lo excluye. Solo se sube
`.env.example` como plantilla para que cualquier compañero sepa qué
variables necesita.

---

## 4. Publicar la web en internet (para verla sin tu laptop)

La forma más simple y gratuita para una app Flask + Oracle es **Render**
(render.com) o **PythonAnywhere**. Pasos con Render:

1. Crea una cuenta gratuita en https://render.com y conecta tu repositorio
   de GitHub.
2. Crea un **Web Service** nuevo, selecciona el repo `streamly-bd`.
3. Configura:
   - **Root directory:** `web`
   - **Build command:** `pip install -r requirements.txt`
   - **Start command:** `gunicorn app:app`
4. En la sección **Environment**, agrega las variables `DB_USER`,
   `DB_PASSWORD`, `DB_DSN` (las mismas de tu `.env`, pero nunca subas el
   archivo en sí).
5. Si usas Oracle Cloud con wallet, sube los archivos del wallet como
   "Secret Files" en Render y ajusta `TNS_ADMIN` en las variables de entorno.
6. Dale "Deploy". Render te da una URL pública (ej.
   `https://streamly-bd.onrender.com`) que cualquiera puede abrir, sin
   necesidad de tu laptop encendida.

> Nota: necesitas agregar `gunicorn` a `requirements.txt` para producción
> (ya está listado).

### Alternativa más simple (sin servidor propio)
Si por tiempo del curso no llegan a desplegar Flask, GitHub sí puede
mostrar el **código y el informe** sin instalar nada: cualquier persona
con el link del repositorio puede leer los scripts SQL, el código Python,
y descargar el Word — eso ya cumple "verlo sin estar en tu laptop".

---

## 5. Preguntas frecuentes para la exposición

**¿Por qué Flask y no PHP?** Flask es Python, un lenguaje más simple de
leer para el grupo, y se conecta a Oracle con la librería oficial
`oracledb` sin necesidad de drivers adicionales complicados.

**¿Cómo se conecta el HTML con Oracle?** El HTML nunca habla directo con
Oracle. El navegador le pide datos a Flask (rutas `/api/...`), Flask
ejecuta el SQL contra Oracle, y devuelve la respuesta en formato JSON que
el JavaScript del navegador (`static/js/main.js`) usa para pintar las
tarjetas de películas, planes, etc.

**¿Qué pasa si cambian las tablas?** Solo se debe ajustar la consulta SQL
dentro de `app.py` (o la vista en `03_vistas_indices.sql`); el HTML no
necesita tocarse porque consume JSON genérico.
