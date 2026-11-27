
import os
from .db_secrets import get_database_url


def load_database_uri():
    # Lokale Entwicklung
    if os.getenv("DEPLOYMENT_ENV", "local").lower() not in (
        "aws", "production", "prod"
    ):
        uri = os.getenv("POSTGRES_URI")

        if not uri:
            raise ValueError("POSTGRES_URI fehlt")

        return uri

    # AWS Production: Secrets Manager verwenden
    database_url = get_database_url()

    print("Database credentials loaded from Secrets Manager")

    return database_url






# python-Code                    	Bedeutung
# os.getenv("USE_AWS_SSM")	        Entscheidet zwischen lokaler und AWS-Konfiguration
# boto3.client("ssm")	            Erstellt den SSM-Client
# get_parameters_by_path	        Liest die vier SSM-Parameter
# WithDecryption=True	            Entschlüsselt SecureString
# paginator                        	Liest auch mehrere Ergebnisseiten
# URL.create()	                    Baut eine PostgreSQL-Verbindungsadresse sicher zusammen

# Wichtig: URL.create() verarbeitet auch Passwörter mit Sonderzeichen korrekt. Wir müssen deshalb keine Datenbank-URI mit String-Verkettung bauen.

# Für den AWS-Betrieb setzen wir später USE_AWS_SSM=true. Dort wird bei fehlenden Parametern bewusst ein Fehler ausgelöst, statt auf lokale Passwörter zurückzufallen.