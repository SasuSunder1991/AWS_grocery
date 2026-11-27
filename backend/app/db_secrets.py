
import json
import os

import boto3
from sqlalchemy.engine import URL


def get_database_url():
    client = boto3.client(
        "secretsmanager",
        region_name=os.getenv("AWS_REGION", "eu-central-1")
    )

    response = client.get_secret_value(
        SecretId="grocerymate/prod/db-credentials"
    )

    credentials = json.loads(response["SecretString"])

    database_url = URL.create(
        drivername="postgresql+psycopg2",
        username=credentials["username"],
        password=credentials["password"],
        host=credentials["host"],
        port=int(credentials["port"]),
        database=credentials["dbname"]
    )

    print("Database credentials loaded from AWS Secrets Manager")

    return database_url



# boto3.cilent verbindet sich mit AWS Secrets Manager
# get secret value() ruft deine GroceryMate-Secret ab
# json.loads () wandelt das JSON in eine Phython ab
# URL.create() erstellt eine gültige PostgreSQL-Verbindungsadresse und verarbeitet Sonderzeichen im Passwort korrekt.