# 🔗 LinkCorto — Acortador de URLs

> **Proyecto Final · Materia: Telemática · Ingeniería en Sistemas e Informática**

[![Deploy](https://github.com/TU_USUARIO/telematica-linkcorto/actions/workflows/deploy.yml/badge.svg)](https://github.com/TU_USUARIO/telematica-linkcorto/actions)

---

## 📋 Descripción

**LinkCorto** es un servicio web de acortamiento de URLs desplegado como un servicio telemático escalable usando contenedores Docker sobre infraestructura AWS aprovisionada con Terraform.

**Stack tecnológico:**
- **Backend:** Python 3.12 + Flask + Gunicorn
- **Base de datos:** SQLite (con volumen persistente)
- **Proxy inverso:** Nginx
- **Contenedores:** Docker + Docker Compose
- **Infraestructura:** AWS EC2 (Terraform)
- **CI/CD:** GitHub Actions

**Características del servicio:**
- Acortar URLs largas a códigos de 6 caracteres
- Contador de clics por enlace
- API REST con estadísticas (`/api/stats`)
- Endpoint de salud (`/health`)
- Despliegue continuo automático con cada push a `main`

---

## 🏗️ Arquitectura

```
Internet
   │
   ▼
[Nginx :80]          ← Reverse proxy / SSL termination
   │
   ▼
[Flask/Gunicorn :5000] ← Aplicación principal
   │
   ▼
[SQLite /data/urls.db] ← Persistencia (volumen Docker)
```

Los dos contenedores (`nginx` y `app`) se comunican en una red interna de Docker llamada `webnet`. El volumen `db_data` garantiza que los datos persisten aunque el contenedor se reinicie.

---

## 🚀 Despliegue rápido (local)

### Requisitos previos
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado
- [Git](https://git-scm.com/) instalado

### Pasos

```bash
# 1. Clonar el repositorio
git clone https://github.com/TU_USUARIO/telematica-linkcorto.git
cd telematica-linkcorto

# 2. Levantar los contenedores
docker compose up -d --build

# 3. Verificar que estén corriendo
docker compose ps

# 4. Abrir en el navegador
# http://localhost
```

Para detener el servicio:
```bash
docker compose down
```

Para ver los logs en tiempo real:
```bash
docker compose logs -f
```

---

## ☁️ Despliegue en AWS con Terraform

### Requisitos previos
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5 instalado
- [AWS CLI](https://aws.amazon.com/cli/) configurado con tus credenciales
- Un **Key Pair** creado en la consola de AWS EC2

### Paso 1 — Configurar credenciales AWS

```bash
aws configure
# Ingresa: Access Key ID, Secret Access Key, región (us-east-1), formato (json)
```

### Paso 2 — Crear el Key Pair en AWS

1. Ve a la consola de AWS → EC2 → Key Pairs
2. Crea un par de claves con nombre `linkcorto-key`
3. Descarga el archivo `linkcorto-key.pem`
4. Dale permisos seguros: `chmod 400 linkcorto-key.pem`

### Paso 3 — Editar variables (opcional)

Edita `terraform/variables.tf` si quieres cambiar la región o el tipo de instancia.

También puedes crear un archivo `terraform/terraform.tfvars`:
```hcl
aws_region    = "us-east-1"
instance_type = "t2.micro"
key_name      = "linkcorto-key"
repo_url      = "https://github.com/TU_USUARIO/telematica-linkcorto.git"
```

### Paso 4 — Inicializar y aplicar Terraform

```bash
cd terraform

# Inicializa los providers
terraform init

# Vista previa de lo que se va a crear
terraform plan

# Crea la infraestructura en AWS (escribe 'yes' cuando pregunte)
terraform apply
```

Al finalizar verás los outputs:
```
app_url          = "http://1.2.3.4"
server_public_ip = "1.2.3.4"
ssh_command      = "ssh -i linkcorto-key.pem ec2-user@1.2.3.4"
```

> **Nota:** El user_data tarda ~2-3 minutos en instalar Docker y levantar los contenedores. Espera antes de acceder a la URL.

### Paso 5 — Destruir la infraestructura (evitar costos)

```bash
terraform destroy
```

---

## 🔄 CI/CD con GitHub Actions

El despliegue continuo está configurado en `.github/workflows/deploy.yml`.

**Flujo:**
1. Haces `git push` a la rama `main`
2. GitHub Actions ejecuta las pruebas automáticamente
3. Si pasan, se conecta al servidor EC2 via SSH
4. Hace `git pull` y reinicia los contenedores con la nueva versión

### Configurar los Secrets en GitHub

Ve a tu repositorio → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**

| Secret | Valor |
|--------|-------|
| `EC2_HOST` | IP pública de tu instancia EC2 |
| `EC2_SSH_KEY` | Contenido completo del archivo `.pem` |

---

## 📡 Endpoints de la API

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `GET` | `/` | Interfaz principal |
| `POST` | `/shorten` | Acortar una URL |
| `GET` | `/<code>` | Redirigir al URL original |
| `GET` | `/api/stats` | Estadísticas en JSON |
| `GET` | `/health` | Estado del servicio |

### Ejemplo de respuesta `/api/stats`
```json
{
  "total_urls": 42,
  "total_clicks": 187,
  "top_urls": [
    { "code": "aB3xKp", "original": "https://ejemplo.com", "clicks": 55 }
  ]
}
```

---

## 📁 Estructura del proyecto

```
telematica-linkcorto/
├── app/
│   ├── app.py              # Aplicación Flask principal
│   ├── requirements.txt    # Dependencias Python
│   ├── entrypoint.sh       # Script de inicio del contenedor
│   ├── Dockerfile          # Imagen Docker de la aplicación
│   └── templates/
│       ├── index.html      # Interfaz principal
│       └── 404.html        # Página de error 404
├── nginx/
│   └── nginx.conf          # Configuración del reverse proxy
├── terraform/
│   ├── main.tf             # Recursos AWS (EC2, Security Group)
│   ├── variables.tf        # Variables configurables
│   └── outputs.tf          # Salidas (IP, URL, SSH)
├── .github/
│   └── workflows/
│       └── deploy.yml      # Pipeline de CI/CD
├── docker-compose.yml      # Orquestación de contenedores
├── .gitignore
└── README.md               # Este archivo
```

---

## 🔧 Modificar la aplicación

Para agregar nuevas funcionalidades, edita `app/app.py` y sigue este ciclo:

```bash
# 1. Haz tus cambios en app/app.py

# 2. Reconstruye el contenedor localmente para probar
docker compose up --build

# 3. Si funciona, sube los cambios a GitHub
git add .
git commit -m "feat: descripción de tu cambio"
git push origin main

# 4. GitHub Actions desplegará automáticamente
```

---

## 👤 Autor

- **Nombre:** [Tu nombre completo]
- **Universidad:** [Nombre de tu universidad]
- **Materia:** Telemática — Tercer Semestre
- **Año:** 2024

---

## 📄 Licencia

MIT License — libre para usar, modificar y distribuir.
