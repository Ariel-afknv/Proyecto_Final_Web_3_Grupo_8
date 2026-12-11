# Sistema de Control del Consumo de Agua

API REST con Flask + MySQL + JWT y frontend en HTML/Bootstrap/JavaScript.

## Requisitos previos

- Python 3.10 o superior
- MySQL o MariaDB (puede usarse XAMPP) instalado y **en ejecución**

## 1. Instalar dependencias

Desde la carpeta del proyecto:

```bash
python -m venv env
```

Activar el entorno virtual:

```bash
# Windows (PowerShell)
.\env\Scripts\Activate.ps1

# Linux / Mac
source env/bin/activate
```

> En PowerShell, si aparece un error de permisos al activar, ejecutar antes:
> `Set-ExecutionPolicy -Scope Process Bypass`

Instalar las dependencias (incluye Flask, Flask-JWT-Extended, PyMySQL y cryptography):

```bash
pip install -r requirements.txt
```

> El entorno virtual (`env/`) no se incluye en el repositorio; se crea localmente con el comando anterior.

## 2. Crear la base de datos (migraciones)

Desde la carpeta raíz del proyecto, ejecutar los scripts en este orden:

```bash
mysql -u root -p < database/01_crear_tablas.sql
mysql -u root -p < database/02_datos_prueba.sql
```

- `01_crear_tablas.sql`: crea la base `sistema_control_agua` y sus tablas.
  **Si la base ya existe, la elimina y la vuelve a crear** (se pierden sus datos).
- `02_datos_prueba.sql`: carga usuarios, edificios, medidores y lecturas de ejemplo.
- Pedirá la contraseña de MySQL. Si el usuario no es `root`, cambiar `-u root`.

> También se pueden importar desde phpMyAdmin (pestaña **Importar**), primero el `01` y luego el `02`.

Archivo opcional (no es necesario para ejecutar el sistema):

- `03_consultas.sql`: consultas SQL de ejemplo. Solo lee datos:
  `mysql -u root -p < database/03_consultas.sql`

## 3. Configurar la conexión (si es necesario)

Por defecto el sistema se conecta con usuario `root`, contraseña vacía y base
`sistema_control_agua` en `localhost`. Si tu MySQL tiene contraseña o usuario distinto,
definir las variables de entorno **antes de iniciar el servidor**:

```bash
# Windows (PowerShell)
$env:DB_USER="root"
$env:DB_PASSWORD="tu_contraseña"

# Linux / Mac
export DB_USER=root
export DB_PASSWORD=tu_contraseña
```

Variables disponibles: `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`, `JWT_SECRET_KEY`.
También pueden editarse directamente en `config.py`.

## 4. Ejecutar el servidor

```bash
python app.py
```

Abrir en el navegador: http://127.0.0.1:5000

## Usuarios de prueba

| Usuario    | Contraseña    | Rol      | Permisos                                      |
|------------|---------------|----------|-----------------------------------------------|
| `admin`    | `admin123`    | admin    | Crear, editar y eliminar; gestionar usuarios  |
| `operador` | `operador123` | operador | Crear y editar (no puede eliminar)            |

Sin iniciar sesión solo se puede consultar.

## Estructura

- `app.py`: API REST
- `config.py`: configuración
- `requirements.txt`: dependencias de Python
- `templates/` y `static/`: frontend
- `database/`: scripts SQL (tablas, datos de prueba y consultas)
- `docs/`: diagrama entidad-relación y capturas de pantalla
