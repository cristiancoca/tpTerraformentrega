from collections import Counter
from datetime import datetime, timezone
import json
import random
import time
import uuid
import boto3
from botocore.exceptions import ClientError


class KinesisProducer:

    def __init__(
        self,
        stream_name: str,
        endpoint_url: str = "http://localhost:4566",
        region_name: str = "us-east-1",
    ):
        self.stream_name = stream_name
        self.kinesis = self._get_kinesis_client(endpoint_url, region_name)
        self.shard_counts = Counter()

    def _get_kinesis_client(self, endpoint_url: str, region_name: str):
        """Centraliza la configuración del cliente Boto3 apuntando a LocalStack."""
        return boto3.client(
            "kinesis",
            region_name=region_name,
            endpoint_url=endpoint_url,
            aws_access_key_id="test",
            aws_secret_access_key="test",
        )

    def producer_efficient_batch(
        self, events: list, max_retries: int = 5, base_backoff: float = 0.2
    ) -> int:
        """
        Envía eventos en lotes (batches), usa PartitionKey única para evitar Hot Shards
        y reintenta únicamente los fallos parciales (FailedRecordCount) con
        backoff exponencial (Backpressure).
        """
        pending_records = [
            {
                "Data": (json.dumps(event) + "\n").encode("utf-8"),
                "PartitionKey": str(uuid.uuid4()),
            }
            for event in events
        ]

        attempt = 0
        while pending_records and attempt <= max_retries:
            try:
                response = self.kinesis.put_records(
                    StreamName=self.stream_name,
                    Records=pending_records,
                )

                failed_count = response.get("FailedRecordCount", 0)
                next_retry_batch = []

                for record_input, record_result in zip(
                    pending_records, response.get("Records", [])
                ):
                    if "ErrorCode" in record_result:
                        next_retry_batch.append(record_input)
                    else:
                        self.shard_counts[record_result["ShardId"]] += 1

                if failed_count == 0:
                    return 0

                attempt += 1
                sleep_time = (base_backoff * (2**attempt)) + random.uniform(
                    0, 0.1
                )
                print(
                    f"[Backpressure] {failed_count} registros fallidos. Reintentando en {sleep_time:.2f}s..."
                )
                time.sleep(sleep_time)
                pending_records = next_retry_batch

            except ClientError as exc:
                if exc.response["Error"]["Code"] in (
                    "ProvisionedThroughputExceededException",
                    "ThrottlingException",
                ):
                    attempt += 1
                    time.sleep(
                        (base_backoff * (2**attempt)) + random.uniform(0, 0.1)
                    )
                else:
                    raise

        return len(pending_records)

    def print_shard_distribution(self, total_sent: int, total_failed: int):
        """Imprime la tabla Markdown de distribución por ShardId para el README."""
        print("\n=== DISTRIBUCIÓN DE REGISTROS POR SHARD ===")
        print(f"Total enviados: {total_sent} | Fallidos: {total_failed}\n")
        print("| ShardId | Cantidad de Registros | Porcentaje |")
        print("| :--- | :---: | :---: |")
        for shard_id, count in sorted(self.shard_counts.items()):
            pct = (count / total_sent) * 100
            print(f"| `{shard_id}` | {count} | {pct:.1f}% |")


if __name__ == "__main__":
    STREAM_NAME = "dev-dataplatform-2026-ingestion-stream"
    TOTAL_RECORDS = 100
    BATCH_SIZE = 25

    producer = KinesisProducer(STREAM_NAME)
    total_failed = 0

    for batch_start in range(0, TOTAL_RECORDS, BATCH_SIZE):
        batch_events = [
            {
                "record_id": i + 1,
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
            for i in range(
                batch_start, min(batch_start + BATCH_SIZE, TOTAL_RECORDS)
            )
        ]
        total_failed += producer.producer_efficient_batch(batch_events)

    producer.print_shard_distribution(TOTAL_RECORDS, total_failed)
