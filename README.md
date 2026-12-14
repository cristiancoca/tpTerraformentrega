# Plataforma de Datos Moderna: Andamiaje Base e Ingesta Real-Time (Terraform + LocalStack)

Infraestructura como Código (IaC) para una plataforma de datos moderna enfocada en **Gobernanza de Estado, Aislamiento de Red, Seguridad IAM bajo el principio de mínimo privilegio e Ingesta Streaming Near Real-Time**. Todo el entorno se despliega de forma local emulando AWS mediante **LocalStack** y **`tflocal`**.

---

## Arquitectura y Estructura del Proyecto

```text
.
├── bootstrap/               # Infraestructura inicial del Backend Remoto (Bucket S3 + Tabla DynamoDB)
├── modules/
│   ├── network/             # VPC privada, subredes aisladas por AZ y S3 Gateway Endpoint
│   ├── identity/            # Roles y políticas IAM (procesamiento de datos y auditoría)
│   ├── storage/             # Bucket S3 del Data Lake cifrado, versionado y restringido a la VPC
│   └── kinesis/             # Kinesis Data Stream (KDS), Firehose (KDF) hacia S3 Bronze y alarmas CloudWatch
├── environments/
│   └── dev/                 # Configuración e instanciación de módulos para el entorno de desarrollo
├── scripts/
│   └── producer.py          # Productor simulado en Python (Boto3) con control de Hot Shards y Backpressure
├── docker-compose.yml       # Servicios locales: LocalStack, PostgreSQL 16 y Apache Flink 1.20
├── .gitignore               # Exclusión de estados locales, caché de Terraform y archivos temporales
└── README.md
```

---

## Requisitos Previos

* **Docker Desktop** con soporte para Docker Compose.
* **Terraform** (`>= 1.5.0`).
* **Python 3** con `boto3` y **`terraform-local` (`tflocal`)**:
  ```powershell
  pip install terraform-local boto3
  ```
* Token gratuito de **LocalStack** (obtenido en [app.localstack.cloud](https://localstack.cloud)).

---

## Guía de Despliegue Paso a Paso

### 1. Configurar el token y levantar los servicios locales
En la raíz del proyecto, exporta tu token de LocalStack en la sesión de la terminal y levanta los contenedores:

**En PowerShell (Windows):**
```powershell
$env:LOCALSTACK_AUTH_TOKEN="tu-token-aqui"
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
Una vez creado el backend remoto, entra al entorno `dev` y despliega la red, el almacenamiento, los roles IAM y la capa de ingesta streaming:

```powershell
cd ..\environments\dev
tflocal init
tflocal validate
tflocal plan
tflocal apply -auto-approve
```

---

## Recursos Creados y Decisiones de Arquitectura

### 1. Gobernanza y Estado Remoto (`bootstrap` + `backend.tf`)
* **Bucket S3 (`data-platform-tf-state-2026`):** Almacena el estado remoto en `dev/terraform.tfstate` con versionado habilitado, bloqueo de acceso público y cifrado del lado del servidor (`SSE-S3` / `AES256`).
* **Tabla DynamoDB (`data-platform-tf-locks`):** Implementa bloqueo concurrente (*state locking*) mediante la clave `LockID`.

### 2. Módulo de Red (`modules/network`)
* **VPC Privada (`10.0.0.0/16`):** Con resolución y hostnames DNS habilitados.
* **Subredes Privadas:** Creadas dinámicamente con `for_each` en múltiples Zonas de Disponibilidad (`us-east-1a`, `us-east-1b`), con `map_public_ip_on_launch = false` y sin salida directa a internet.
* **S3 Gateway Endpoint:** Asociado directamente a la tabla de rutas privada para permitir tráfico interno hacia S3 sin latencia ni costos de NAT Gateway.

### 3. Módulo de Almacenamiento (`modules/storage`)
* **Bucket S3 del Data Lake (`dev-dataplatform-2026-data-lake`):** Configurado con bloqueo total de acceso público, cifrado por defecto (`AES256` + *Bucket Key*), versionado activo y una *Bucket Policy* que exige transporte seguro (`HTTPS`) y restringe las operaciones de datos (`GetObject`, `PutObject`, `DeleteObject`) al tráfico originado desde la VPC (`aws:SourceVpc`), permitiendo mediante `aws:ViaAWSService` que servicios gestionados como Kinesis Data Firehose persistan datos en la capa *Bronze* sin exponer el bucket al exterior.

### 4. Módulo de Identidad (`modules/identity`)
* **Rol de Procesamiento (`data-processing-role`):** Asumible por servicios de cómputo/streaming( para Apache Flink). Su política permite **únicamente** `s3:ListBucket`, `s3:GetObject` y `s3:PutObject` restringidos al prefijo autorizado (`silver/`).
* **Rol de Auditoría (`control-plane-audit-role`):** Rol de solo lectura de metadatos y configuraciones para tareas de gobernanza y auditoría del plano de control.

### 5. Módulo de Ingesta Real-Time (`modules/kinesis`)
* **Kinesis Data Stream (`dev-dataplatform-2026-ingestion-stream`):** Configurado en modo **`PROVISIONED`** con **2 shards** (dimensionado para un throughput objetivo de `2 MB/s` de entrada a razón de `1 MB/s` por shard), cifrado en reposo con KMS (`alias/aws/kinesis`) y métricas detalladas habilitadas a nivel de shard.
* **Kinesis Data Firehose (`dev-dataplatform-2026-s3-delivery-stream`):** Vía de entrega gestionada (*near real-time*) que consume del stream y persiste los eventos crudos en la capa **Bronze** de S3 bajo particionado dinámico estilo Hive (`ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/`) y ruta aislada de errores (`ingesta-errors/`).
  * **Compresión `GZIP`:** Reduce hasta en un 80–90% el tamaño de los eventos JSON repetitivos en S3, disminuyendo costos de almacenamiento y transferencia manteniendo compatibilidad nativa con motores analíticos (Athena, Spark, Glue).
  * **Buffering de Desarrollo:** Configurado con `buffering_size = 5` MB y `buffering_interval = 60` segundos para obtener feedback rápido durante las pruebas locales.
* **Observabilidad:** Alarmas en CloudWatch (`WriteProvisionedThroughputExceeded` y `ReadProvisionedThroughputExceeded`) monitoreando posibles cuellos de botella en ventanas de 60 segundos.

---

## Consideraciones de Entorno: LocalStack vs. AWS Productivo

Al desplegar esta arquitectura sobre **LocalStack (plan Hobby)** existen diferencias puntuales respecto a un entorno productivo en AWS que fueron contempladas en el diseño:

1. **Medición de distribución por Shard:** LocalStack no genera todas las métricas internas de CloudWatch por shard para Kinesis. Por este motivo, el script `producer.py` captura el `ShardId` devuelto en cada respuesta de `put_records` y calcula la distribución porcentual directamente en ejecución para verificar la ausencia de *Hot Shards*.
2. **Aislamiento de VPC en Bucket Policies:** El motor IAM gratuito de LocalStack evalúa de forma simplificada las condiciones de red (`aws:SourceVpc`). En la *Bucket Policy* de `modules/storage` se utiliza la combinación `StringNotEqualsIfExists` (`aws:SourceVpc`) junto con `BoolIfExists` (`aws:ViaAWSService = "false"`) para garantizar que el código sea 100% compatible con AWS real sin bloquear las entregas de Firehose.
3. **Permisos de cifrado KMS:** En AWS productivo se resuelve el ARN exacto de la llave mediante el bloque `data "aws_kms_key" "kinesis"` (`key_id = "alias/aws/kinesis"`). Dado que LocalStack Hobby no registra automáticamente dicho alias al crear el stream, el bloque `data` se mantiene comentado en `modules/kinesis/main.tf` y la política IAM utiliza `resources = ["*"]` para permitir la ejecución local sin errores.
4. **Prefijos dinámicos en Firehose:** En AWS real, Firehose interpola las expresiones `!{timestamp:yyyy}` directamente en la ruta de S3 y añade la extensión `.gz`. En LocalStack Hobby, el prefijo se escribe de forma literal seguido del timestamp estándar (`.../2026/12/09/16/...`) sin extensión en el nombre del objeto.

---

## Validación de Ingesta Real-Time

### 1. Prueba unitaria mediante AWS CLI (`put-record`)
Configuración de variables de entorno de sesión y envío de un registro de prueba directamente al stream en LocalStack:

```powershell
$env:AWS_DEFAULT_REGION="us-east-1"
$env:AWS_ACCESS_KEY_ID="test"
$env:AWS_SECRET_ACCESS_KEY="test"

aws --endpoint-url=http://localhost:4566 kinesis put-record `
  --stream-name dev-dataplatform-2026-ingestion-stream `
  --partition-key "test-cli-001" `
  --data '{"record_id": 0, "source": "aws-cli", "event": "healthcheck"}' `
  --cli-binary-format raw-in-base64-out
```

Salida obtenida:
```json
{
    "ShardId": "shardId-000000000000",
    "SequenceNumber": "49680988534119143103372463319990398154358151214213890050",
    "EncryptionType": "KMS"
}
```

---

### 2. Prueba de carga y balanceo de Shards (`producer.py`)
El productor en Python envía **100 registros** en lotes de 25 (`put_records`) utilizando `UUIDv4` como `PartitionKey` aleatoria para evitar *Hot Shards*, agregando delimitador de salto de línea (`\n`) por evento JSON e implementando *exponential backoff + jitter* ante posibles fallos parciales (`FailedRecordCount`).

Ejecución:
```powershell
python scripts/producer.py
```
Distribución obtenida por `ShardId` (49.0% vs 51.0%, confirmando un balanceo uniforme sin *Hot Shards*):

**Total enviados:** 100 | **Fallidos:** 0

| ShardId | Cantidad de Registros | Porcentaje |
| :--- | :---: | :---: |
| `shardId-000000000000` | 49 | 49.0% |
| `shardId-000000000001` | 51 | 51.0% |

---

### 3. Verificación de persistencia en S3 Bronze (Firehose)
Tras cumplirse el intervalo de buffer de **60 segundos**, se verifica la creación de los objetos persistidos por Firehose dentro del bucket del Data Lake (`dev-dataplatform-2026-data-lake`):

```powershell
aws --endpoint-url=http://localhost:4566 s3 ls s3://dev-dataplatform-2026-data-lake/ingesta/ --recursive
```

Salida obtenida:
```text
2026-12-09 13:48:56         51 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-48-56-785bc024-c9af-41a5-912a-ca0171f8c623
2026-12-09 13:50:27        732 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-27-2824e2da-b6e8-46e9-85ff-366d3fb9ff7a
2026-12-09 13:50:27        934 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-27-7d9c5f2e-e443-476d-9b60-65438cf60074
2026-12-09 13:50:28       1675 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-28-27729e14-afb5-46ba-8ab6-d556f947feb9
2026-12-09 13:50:28       1675 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-28-f69c17a7-728f-45ad-a19a-d8269afb18e7
2026-12-09 13:50:29        670 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-29-2bd8462b-28e7-48e7-8df6-a4d433cf5bf2
2026-12-09 13:50:29       1006 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/09/16/dev-dataplatform-2026-s3-delivery-stream-2026-12-09-16-50-29-6f16c1b9-b053-4678-97e7-733137f10eda
```

---

## Comandos Útiles de Verificación y Limpieza

Consultar las salidas (*outputs*) del entorno desplegado:
```powershell
cd environments\dev
tflocal output
```

Verificar el archivo de estado almacenado en S3:
```powershell
aws --endpoint-url=http://localhost:4566 s3 ls s3://data-platform-tf-state-2026/dev/
```

Destruir los recursos del entorno `dev`:
```powershell
cd environments\dev
tflocal destroy -auto-approve
```
