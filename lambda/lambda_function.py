
import json
import os
import boto3
from datetime import datetime, timezone


def lambda_handler(event, context):

    headers = {
        "Content-Type": "application/json",
        "Access-Control-Allow-Origin": "*"
    }

    try:
        # 1. Verbindung zum AWS Systems Manager
        ssm = boto3.client("ssm")

        # 2. Drei SSM-Parameter abrufen
        response = ssm.get_parameters(
            Names=[
                "/grocerymate/db_host",
                "/grocerymate/db_name",
                "/grocerymate/db_user"
            ],
            WithDecryption=True
        )

        # 3. Pruefen, ob Parameter fehlen
        if response["InvalidParameters"]:
            raise ValueError("SSM-Parameter fehlen")

        # 4. Parameter als Dictionary speichern
        params = {
            p["Name"]: p["Value"]
            for p in response["Parameters"]
        }

        db_host = params["/grocerymate/db_host"]
        db_name = params["/grocerymate/db_name"]
        db_user = params["/grocerymate/db_user"]

        # 5. Statistiken erstellen
        stats = {
            "application": "GroceryMate",
            "total_users": int(
                os.environ.get("TOTAL_USERS", "10")
            ),
            "total_shopping_items": int(
                os.environ.get("TOTAL_ITEMS", "25")
            ),
            "database_status": "simulated",
            "configuration_loaded": bool(
                db_host and db_name and db_user
            ),
            "timestamp": datetime.now(
                timezone.utc
            ).isoformat()
        }

        # 6. Erfolgreiche Antwort zurueckgeben
        return {
            "statusCode": 200,
            "headers": headers,
            "body": json.dumps(stats)
        }

    except Exception as error:
        print(f"Fehler beim Laden der Statistiken: {error}")

        # 7. Fehlerantwort zurueckgeben
        return {
            "statusCode": 500,
            "headers": headers,
            "body": json.dumps({
                "error": "Statistiken konnten nicht geladen werden"
            })
        }

    # boto3

# was bedeutet import ?
# import bedeutet: Wir möchten eine vorhandene Python-Bibliothek benutzen.
#   Bibliotheken
#   json = python-Daten in JSON umwandeln
#   os = umgebungsvariablen lesen
#   datetime = Datum und Uhrzeit verwalten
#   timezone = Zeitzone verwalten



# def bedeutet , ich definiert eien funktion 
# lambda_handler = Name der Funktion, die von AWS Lambda aufgerufen wird
# event enthält Informationen über den Auslöser , zum Beispiel eien HTTP-Anfrage
# context enthält Information über die AWS-Lambda Ausführung

# Was ist stats?
# stats ist eine Variable.
# Die geschweiften Klammern {} erstellen ein Dictionary.
# Ein Dictionary speichert Daten als Schlüssel und Wert.

# 1. os.environ
# Damit kann Python auf Umgebungsvariablen zugreifen.
# Eine Umgebungsvariable ist ein Konfigurationswert, den du außerhalb des Python-Codes festlegen kannst.
# Zum Beispiel:
# TOTAL_USERS = 10


# 2. .get("TOTAL_USERS", "10")
# Das bedeutet:
# Suche die Umgebungsvariable TOTAL_USERS. Falls sie nicht existiert, benutze "10".

# 3. int()
# Umgebungsvariablen werden als Text gelesen.
# #

# Warum brauchen wir return?
# Jetzt haben wir die Daten. AWS API Gateway benötigt aber eine Antwort in einem bestimmten Format.