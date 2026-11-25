# Andamiaje Base de Plataforma de Datos (Terraform + LocalStack)

Infraestructura como Código (IaC) para una plataforma de datos moderna enfocada en **Gobernanza de Estado, Aislamiento de Red y Seguridad IAM bajo el principio de mínimo privilegio**. Todo el entorno se despliega de forma local emulando AWS mediante **LocalStack** y **`tflocal`**.

---

## Arquitectura y Estructura del Proyecto

```text
.
├── bootstrap/               # Infraestructura inicial del Backend Remoto (Bucket S3 + Tabla DynamoDB)
├── modules/
│   ├── network/             # VPC privada, subredes aisladas por AZ y S3 Gateway Endpoint
│   ├── identity/            # Roles y políticas IAM (procesamiento de datos y auditoría)
│   └── storage/             # Bucket S3 del Data Lake cifrado, versionado y restringido a la VPC
├── environments/
│   └── dev/                 # Configuración e instanciación de módulos para el entorno de desarrollo
├── docker-compose.yml       # Servicios locales: LocalStack, PostgreSQL 16 y Apache Flink 1.20
├── .gitignore               # Exclusión de estados locales, caché de Terraform y archivos temporales
└── README.md
```

---

## Requisitos Previos

* **Docker Desktop** con soporte para Docker Compose.
* **Terraform** (`>= 1.5.0`).
* **Python 3** y **`terraform-local` (`tflocal`)**:
  ```powershell
  pip install terraform-local
  ```
* Token gratuito de **LocalStack** (obtenido en [app.localstack.cloud](https://localstack.cloud)).

---

## Guía de Despliegue Paso a Paso

### 1. Configurar el token y levantar los servicios locales
En la raíz del proyecto, exporta tu token de LocalStack en la sesión de la terminal y levanta los contenedores:

**En PowerShell (Windows):**
```powershell
\$env:LOCALSTACK_AUTH_TOKEN="tu-token-aqui"
docker compose up -d
```

**En Bash (Linux/macOS):**
```bash
export LOCALSTACK_AUTH_TOKEN="tu-token-aqui"
docker compose up -d
```

Verifica que los contenedores estén activos y que LocalStack responda:
```powershell
docker compose ps
(Invoke-RestMethod -Uri http://localhost:4566/_localstack/health).services
```

---

### 2. Inicializar el Backend Remoto (`bootstrap`)
Ejecuta el `bootstrap` para crear el bucket S3 (donde se guardará el `terraform.tfstate`) y la tabla DynamoDB (para *state locking*):

```powershell
cd bootstrap
tflocal init
tflocal validate
tflocal apply -auto-approve
```

---

### 3. Desplegar el Entorno de Desarrollo (`environments/dev`)
Una vez creado el backend remoto, entra al entorno `dev` y despliega la red, el almacenamiento y los roles IAM:

```powershell
cd ..\environments\dev
tflocal init
tflocal validate
tflocal plan
tflocal apply -auto-approve
```

---

## Recursos Creados

### 1. Gobernanza y Estado Remoto (`bootstrap` + `backend.tf`)
* **Bucket S3 (`data-platform-tf-state-2026`):** Almacena el estado remoto en `dev/terraform.tfstate` con versionado habilitado, bloqueo de acceso público y cifrado del lado del servidor (`SSE-S3` / `AES256`).
* **Tabla DynamoDB (`data-platform-tf-locks`):** Implementa bloqueo concurrente (*state locking*) mediante la clave `LockID`.

### 2. Módulo de Red (`modules/network`)
* **VPC Privada (`10.0.0.0/16`):** Con resolución y hostnames DNS habilitados.
* **Subredes Privadas:** Creadas dinámicamente con `for_each` en múltiples Zonas de Disponibilidad (`us-east-1a`, `us-east-1b`), con `map_public_ip_on_launch = false` y sin salida directa a internet.
* **S3 Gateway Endpoint:** Asociado directamente a la tabla de rutas privada para permitir tráfico interno hacia S3 sin latencia ni costos de NAT Gateway.

### 3. Módulo de Almacenamiento (`modules/storage`)
* **Bucket S3 del Data Lake:** Configurado con bloqueo total de acceso público, cifrado por defecto (`AES256` + *Bucket Key*), versionado activo y una *Bucket Policy* que exige transporte seguro (`HTTPS`) y restringe las operaciones de datos (`GetObject`, `PutObject`, `DeleteObject`) únicamente al tráfico originado desde la VPC.

### 4. Módulo de Identidad (`modules/identity`)
* **Rol de Procesamiento (`data-processing-role`):** Asumible por servicios de cómputo/streaming (`://amazonaws.com` y `://amazonaws.com` para Apache Flink). Su política permite **únicamente** `s3:ListBucket`, `s3:GetObject` y `s3:PutObject` restringidos al prefijo autorizado (`silver/`).
* **Rol de Auditoría (`control-plane-audit-role`):** Rol de solo lectura de metadatos y configuraciones para tareas de gobernanza y auditoría del plano de control.

---

## Comandos Útiles de Verificación y Limpieza

Consultar las salidas (*outputs*) del entorno desplegado:
```powershell
cd environments\dev
tflocal output
```

Verificar el archivo de estado almacenado en S3 (requiere AWS CLI):
```powershell
aws --endpoint-url=http://localhost:4566 s3 ls s3://data-platform-tf-state-2026/dev/
```

Destruir los recursos del entorno `dev`:
```powershell
cd environments\dev
tflocal destroy -auto-approve
```
