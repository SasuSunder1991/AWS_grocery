# GroceryMate – AWS Cloud & DevOps Project

[![GroceryMate CI](https://github.com/SasuSunder1991/AWS_grocery/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SasuSunder1991/AWS_grocery/actions/workflows/ci.yml)
[![GroceryMate CD](https://github.com/SasuSunder1991/AWS_grocery/actions/workflows/deploy.yml/badge.svg?branch=main)](https://github.com/SasuSunder1991/AWS_grocery/actions/workflows/deploy.yml)
![AWS](https://img.shields.io/badge/AWS-eu--central--1-FF9900?logo=amazonwebservices&logoColor=white)
![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA?logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Container-Docker-2496ED?logo=docker&logoColor=white)

**Cloud-Infrastruktur, automatisierte Deployments und sicherheitsorientierter Betrieb eines Online-Lebensmittelshops auf AWS.**

DevOps- und Cloud-Engineering-Projekt im Rahmen meiner Weiterbildung bei Masterschool / MSIT.
Die bestehende GroceryMate-Anwendung wurde von mir für den Betrieb in AWS eingerichtet, containerisiert und mit Infrastructure as Code, Monitoring sowie einer CI/CD-Pipeline erweitert.

**Autorin der DevOps-Erweiterungen:** Sapna Sunder  
**AWS-Region:** Frankfurt (`eu-central-1`)  
**Projektstand:** 19. Dezember 2026

[Live-Demo des Shops](https://d1ms1pyzm6r355.cloudfront.net/store) · [CI/CD-Workflows](https://github.com/SasuSunder1991/AWS_grocery/actions) · [Erfolgreiches Deployment #16](https://github.com/SasuSunder1991/AWS_grocery/actions/runs/50470393098)

> Lern- und Demo-Umgebung, kein kommerzieller Shop. Beim abschließenden Funktionstest wurden 318 Produkte einschließlich Bildern, Preisen und Kategorien über die Website geladen. Anmeldung, Favoriten, Warenkorb und Checkout sind Funktionen der ursprünglichen Anwendung; ihr vollständiger Test in der neuesten AWS-Version steht noch aus.

## Inhaltsverzeichnis

- [Projektziele](#projektziele)
- [Architektur](#architektur)
- [Technologien und AWS-Services](#technologien-und-aws-services)
- [CI/CD-Pipeline](#cicd-pipeline)
- [Setup und Konfiguration](#setup-und-konfiguration)
- [Monitoring und Betrieb](#monitoring-und-betrieb)
- [Sicherheit](#sicherheit)
- [Troubleshooting und Lessons Learned](#troubleshooting-und-lessons-learned)
- [Testnachweise](#testnachweise)
- [Kosten und Grenzen](#kosten-und-grenzen)
- [Repository-Struktur](#repository-struktur)
- [Weiterentwicklung](#weiterentwicklung)
- [Quellen und Credits](#quellen-und-credits)

## Projektziele

- Bereitstellung der React-/Flask-Anwendung auf AWS über HTTPS.
- Reproduzierbare Infrastruktur mit Terraform und zentralem Terraform-State.
- Private Anwendungs- und Datenbank-Subnetze, getrennte Security Groups und kontrollierter Internetzugriff.
- Betrieb der App in Docker-Containern mit ECR und Auto Scaling über zwei Availability Zones.
- Automatisierte Code- und Infrastrukturprüfung, Image-Build und freigabepflichtiges Deployment mit GitHub Actions.
- Sichere Verwaltung der Datenbankzugangsdaten sowie Beobachtbarkeit und nachvollziehbare Fehlerdiagnose.


## Architektur

```mermaid
flowchart TB

    USER["🌐 Internet / Nutzer"]

    subgraph AWS["AWS Cloud"]
        CF["🟣 Amazon CloudFront"]

        subgraph REGION["AWS Region Frankfurt – eu-central-1"]

            subgraph VPC["VPC – 10.0.0.0/16"]

                IGW["🔗 Internet Gateway"]

                subgraph PUBLIC["Public Subnets"]
                    ALB["🟣 Application Load Balancer<br/>AZ A + AZ B<br/>ALB-SG: nur CloudFront"]
                    NAT["🟠 NAT-Instanz<br/>EC2 t3.micro – AZ A"]
                end

                subgraph PRIVATE["Private Subnets"]

                    subgraph ASG["Auto Scaling Group – 2 Instanzen"]

                        subgraph AZA["AZ A – eu-central-1a<br/>10.0.3.0/24"]
                            EC2A["🟠 Amazon EC2<br/>Docker / Gunicorn<br/>App-SG"]
                        end

                        subgraph AZB["AZ B – eu-central-1b<br/>10.0.4.0/24"]
                            EC2B["🟠 Amazon EC2<br/>Docker / Gunicorn<br/>App-SG"]
                        end

                    end

                    DB[("🟣 Amazon RDS<br/>PostgreSQL – Single-AZ<br/>DB-SG")]
                end
            end

            subgraph SERVICES["Regionale AWS-Dienste"]
                ECR["🟠 Amazon ECR<br/>Docker Images"]
                SECRET["🔴 Secrets Manager<br/>DB-Zugangsdaten"]
                IAM["🔴 AWS IAM<br/>Rollen und Berechtigungen"]
                S3["🟢 Amazon S3<br/>Terraform State / Avatare"]
                CW["🟣 CloudWatch<br/>Monitoring und Alarme"]
                SNS["🟣 Amazon SNS<br/>E-Mail-Benachrichtigungen"]
            end
        end
    end

    GITHUB["🐙 GitHub Actions<br/>CI/CD + Terraform"]

    USER -->|HTTPS 443| CF
    CF -->|HTTP 80| IGW
    IGW --> ALB

    ALB -->|HTTP 5000| EC2A
    ALB -->|HTTP 5000| EC2B

    EC2A -->|PostgreSQL 5432| DB
    EC2B -->|PostgreSQL 5432| DB

    EC2A -.->|Internet| NAT
    EC2B -.->|Internet| NAT

    NAT -.-> IGW
    IGW -.-> ECR
    IGW -.-> SECRET

    IAM -.->|EC2-Rolle| ASG

    ASG -.->|Metriken| CW
    ALB -.->|Metriken| CW
    DB -.->|Metriken| CW
    CW -->|Alarme| SNS

    GITHUB -->|Docker Image Push| ECR
    GITHUB -.->|OIDC| IAM
    GITHUB -->|Terraform State| S3
    GITHUB -.->|Terraform Deployment| ASG

    style AWS fill:#ffffff,stroke:#232f3e,stroke-width:2px
    style REGION fill:#f8fafc,stroke:#318c9a
    style VPC fill:#faf5ff,stroke:#8c4fff,stroke-width:2px
    style PUBLIC fill:#eaf5e5,stroke:#65a30d
    style PRIVATE fill:#e8f7fa,stroke:#0891b2
    style ASG fill:#fff4e5,stroke:#ff9900,stroke-dasharray:5 5
    style AZA fill:#ffffff,stroke:#0891b2
    style AZB fill:#ffffff,stroke:#0891b2
    style SERVICES fill:#f8fafc,stroke:#94a3b8

    classDef compute fill:#fff0db,stroke:#ff9900,color:#222
    classDef network fill:#f1e6ff,stroke:#8c4fff,color:#222
    classDef security fill:#ffe4e6,stroke:#dd344c,color:#222
    classDef storage fill:#e5f4dc,stroke:#3f8624,color:#222
    classDef monitoring fill:#fce7f3,stroke:#db2777,color:#222

    class EC2A,EC2B,NAT,ECR compute
    class CF,ALB,IGW,DB network
    class SECRET,IAM security
    class S3 storage
    class CW,SNS monitoring
```


## Technologien und AWS-Services

| Technologie / AWS-Dienst | Aufgabe | Relevante Datei |
|---|---|---|
| React, JavaScript | Shop-Frontend | [frontend/](frontend/) |
| Python, Flask, Gunicorn | REST-API und Auslieferung des Frontends | [backend/](backend/), [Dockerfile](backend/Dockerfile) |
| PostgreSQL / Amazon RDS | Persistente Produkt- und Benutzerdaten; private DB, verschlüsselt, db.t4g.micro, 1 Tag Backup-Aufbewahrung | [rds.tf](backend/infrastructure/rds.tf) |
| CloudFront | HTTPS am öffentlichen Einstiegspunkt, deaktivierter Cache für dynamische Inhalte | [cloudfront.tf](backend/infrastructure/cloudfront.tf) |
| Application Load Balancer | Lastverteilung, HTTP-Health-Check auf `/` | [alb.tf](backend/infrastructure/alb.tf) |
| EC2 / Auto Scaling Group | Zwei Amazon-Linux-2023-Instanzen (t2.micro), Rolling Instance Refresh | [autoscaling.tf](backend/infrastructure/autoscaling.tf), [launch_template.tf](backend/infrastructure/launch_template.tf) |
| VPC / NAT-EC2 | Zwei öffentliche und zwei private Subnetze, Internet-Routing; NAT-Instanz t3.micro | [vpc.tf](backend/infrastructure/vpc.tf) |
| Amazon ECR | Repository für versionierte Docker-Images | [deploy.yml](.github/workflows/deploy.yml), [user_data.sh](backend/infrastructure/user_data.sh) |
| IAM / OpenID Connect | Temporäre AWS-Zugänge und getrennte Rollen für CI, CD und EC2 | [github_oidc.tf](backend/infrastructure/github_oidc.tf), [ec2_profile.tf](backend/infrastructure/ec2_profile.tf) |
| AWS Secrets Manager | Datenbankkonfiguration zur Laufzeit, lesender Zugriff über EC2-Rolle | [secrets_access.tf](backend/infrastructure/secrets_access.tf), [db_secrets.py](backend/app/db_secrets.py) |
| S3 | Verschlüsselter Terraform-Remote-State mit Locking; versionierter privater Bucket für Avatare | [main.tf](backend/infrastructure/main.tf), [s3.tf](backend/infrastructure/s3.tf) |
| CloudWatch / SNS | Dashboard, Log Group, Metrikfilter, Alarme und E-Mail-Abonnements | [cloudwatch.tf](backend/infrastructure/cloudwatch.tf), [dashboard.tf](backend/infrastructure/dashboard.tf), [alarms.tf](backend/infrastructure/alarms.tf) |
| GitHub Actions / Terraform | CI/CD und Infrastructure as Code | [.github/workflows/](.github/workflows/), [backend/infrastructure/](backend/infrastructure/) |

Separate Lernmodule für SSM Parameter Store und Lambda/API Gateway sind im Repository vorhanden. Sie sind nicht Bestandteil des aktuellen Shop-Deployments.

## CI/CD-Pipeline

```mermaid
flowchart LR
    PR["Feature Branch / Pull Request"] --> CI["CI: Lint, Tests, Docker Build"]
    PR --> TF["Terraform fmt, init, validate"]
    TF --> PLAN["Terraform Plan für vertrauenswürdigen PR"]
    CI --> MERGE["Merge nach main"]
    PLAN --> MERGE
    MERGE --> MAIN["CI auf main erfolgreich"]
    MAIN --> ECR["Docker Build & Push zu ECR"]
    ECR --> REVIEW["Production-Freigabe"]
    REVIEW --> P["Terraform Plan"]
    P --> D{"Löschung oder Ersatz geplant?"}
    D -->|Ja| STOP["Deployment blockieren"]
    D -->|Nein| APPLY["Terraform Apply"]
    APPLY --> REFRESH["Rolling Instance Refresh"]
    REFRESH --> TEST["Smoke-Test des Shops"]
```

### Continuous Integration – [ci.yml](.github/workflows/ci.yml)

- Trigger: Pull Requests und Pushes auf `main`.
- Python 3.11, Dependency-Installation, Flake8 und Pytest.
- Docker-Build zur Prüfung, ohne ein Image zu veröffentlichen.
- `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`.
- AWS-gestützter Terraform-Plan nur für den im Workflow zugelassenen PR aus dem eigenen Repository.

### Continuous Delivery/Deployment – [deploy.yml](.github/workflows/deploy.yml)

- Start nach erfolgreicher CI für einen Push auf `main`.
- Checkout exakt des geprüften Commits.
- Anmeldung an AWS über GitHub OIDC; Build und Push nach Amazon ECR.
- Eindeutiger Image-Tag: Commit-SHA, Workflow-Run-ID und Run-Attempt.
- Manuelle Freigabe über das GitHub-Environment `production`.
- Terraform-Plan als gespeicherte Datei; Prüfung auf alle Lösch- und Ersetzungsaktionen.
- Apply nur bei `ENABLE_TERRAFORM_APPLY=true` und bestandener Löschschutzprüfung.
- Anschließend aktualisiert die Auto Scaling Group die App-Instanzen anhand der neuen Launch-Template-Version.

**Warum diese Schutzmaßnahmen?** Ein Code-Merge allein darf keine bestehenden AWS-Ressourcen unkontrolliert löschen. Produktion wird separat freigegeben und Terraform Apply läuft ausschließlich mit dem geprüften Plan. Der aktuelle Smoke-Test nach Deployment erfolgt manuell.

## Setup und Konfiguration

### Voraussetzungen

| Werkzeug | Anforderung |
|---|---|
| AWS CLI | Version 2 und temporär authentifiziert am richtigen AWS-Account |
| Terraform | mindestens 1.10.0; AWS Provider 5.100.0 laut Lock-Datei des Hauptmoduls |
| Docker | Image-Build und Container-Tests |
| Git | Repository und Feature-Branches |
| Python | 3.11 für die CI; aktuelles Container-Basisimage Python 3.9 |
| PostgreSQL | Für lokale Entwicklung mit einer separaten Testdatenbank |

### 1. Repository klonen und AWS-Identität prüfen

```bash
git clone https://github.com/SasuSunder1991/AWS_grocery.git
cd AWS_grocery
aws sts get-caller-identity
```

**Hinweis:** Dieses Repository verwaltet eine bestehende AWS-Lernumgebung und ist derzeit an den Ziel-Account gebunden. Ein frischer AWS-Account benötigt Anpassungen an Region, State-Bucket, ECR-Repository, IAM-Rollen und Trust Policies, Secret-Konfiguration, bestehenden Ressourcen und AMI-Referenzen. Nicht ungeprüft gegen einen anderen oder einen produktiven Account ausführen.

### 2. Voraussetzungen in AWS und GitHub

Im Ziel-Account müssen insbesondere der S3-State-Bucket, das ECR-Repository `grocerymate-backend`, die EC2-Instanzrolle, die GitHub-OIDC-Rollen und das bestehende Datenbank-Secret vorbereitet sein. Die initiale Datenbank muss mit dem passenden Schema und Daten befüllt sein.

| Typ | Name | Zweck |
|---|---|---|
| GitHub Variable | `AWS_REGION` | Zielregion |
| GitHub Variable | `APP_ENVIRONMENT` | CI-Testkonfiguration |
| GitHub Variable | `AWS_CI_ROLE_ARN` | Rolle für den PR-Plan |
| GitHub Variable | `AWS_OIDC_ROLE_ARN` | Rolle für ECR-Login und Image-Push |
| GitHub Variable | `AWS_PRODUCTION_ROLE_ARN` | Rolle für Infrastrukturänderungen |
| GitHub Secret | `POSTGRES_URI` | CI-Testdatenbank (keine Produktionszugangsdaten) |
| Environment | `terraform-plan` | Zugriffskontrolle für den Terraform-Plan |
| Environment | `production` | Freigabe durch Reviewer, Deployment aus `main` |
| Production-Variable | `ENABLE_TERRAFORM_APPLY` | Aktiviert das Apply bei Wert `true` |

Keine Zugangsdaten, Secret-Werte, Terraform-State- oder Plan-Dateien ins Repository einchecken.

### 3. Terraform lokal nur prüfen

```bash
cd backend/infrastructure
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -var="app_image_tag=<bestehender-ecr-image-tag>"
```

Den Image-Tag durch einen tatsächlich vorhandenen ECR-Tag ersetzen. Ohne expliziten Tag wird der Default aus `variables.tf` verwendet, der älter als die letzte CD-Auslieferung sein kann. Eine lokale Planung dient der Kontrolle; Produktions-Deployments erfolgen über die Pipeline. Bei `destroy` oder `forces replacement` zuerst die Ursache klären.

### 4. Lokal entwickeln

Für einen lokalen Test eine eigene PostgreSQL-Datenbank mit einem Benutzer ohne Superuser-Rechte anlegen und bei Bedarf den mit der ursprünglichen App gelieferten [SQL-Dump](backend/app/sqlite_dump_clean.sql) ausschließlich in die lokale Testdatenbank importieren. Keine Produktionsdaten dafür verwenden.

Im Verzeichnis `backend/` eine virtuelle Umgebung und eine nicht eingecheckte `.env` vorbereiten:

```bash
cd backend
python -m venv .venv
# macOS/Linux: source .venv/bin/activate
# Windows PowerShell: .\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Beispiel für `backend/.env` (Platzhalter durch lokale Werte ersetzen):

```dotenv
DEPLOYMENT_ENV=local
POSTGRES_URI=postgresql://grocery_user:<lokales-passwort>@localhost:5432/grocerymate
JWT_SECRET_KEY=<lokal-generierter-zufaelliger-schluessel>
```

```bash
python run.py
```

Die lokale App ist unter `http://localhost:5000` erreichbar. Der vorhandene Backend-Code lädt bei Bedarf den veröffentlichten Frontend-Build der ursprünglichen Anwendung von GitHub. Der Flask-Entwicklungsserver ist nur für lokale Tests vorgesehen; auf AWS startet der Container Gunicorn. Für die eigenen React-Änderungen gibt es außerdem das Build-Skript in [frontend/package.json](frontend/package.json). Diese Kurz-Anleitung wurde nicht erneut in einer leeren Umgebung getestet.

## Monitoring und Betrieb

- **CloudWatch Dashboard:** EC2-, ALB-, Target-Group- und RDS-Metriken.
- **CloudWatch Log Group:** `/aws/grocerymate/application` mit 30 Tagen Aufbewahrung.
- **Alarme:** hohe CPU-Last, ALB-5xx-Fehler, ungesunde Targets und Anwendungsfehler via Metrikfilter.
- **SNS:** E-Mail-Benachrichtigungen bei Alarmen, sofern das Abonnement bestätigt ist.
- **CloudTrail:** Auswertung von AWS-API-Ereignissen und IAM-Zugriffsfehlern beim Troubleshooting.
- **Health-Endpunkt:** `GET /health` prüft die Backend- und Datenbankverbindung mittels SQL-Abfrage.

Die CloudWatch-Ressourcen und Berechtigungen sind im Terraform-Code definiert. Die durchgängige Weiterleitung von Container-Logs und Agent-Metriken auf neu gestarteten EC2-Instanzen muss noch verifiziert und gegebenenfalls automatisiert werden.

## Sicherheit

| Maßnahme | Umsetzung |
|---|---|
| HTTPS | Browser → CloudFront verschlüsselt; CloudFront → ALB derzeit HTTP |
| Netzwerkisolation | Produktiver ALB erlaubt CloudFront-Origin-Netze; App-Port 5000 nur vom ALB; DB-Port 5432 nur von der App-Security-Group |
| Datenbank | Private Subnetze, `publicly_accessible=false`, verschlüsselter Storage, Terraform `prevent_destroy` |
| Datenträger und State | EBS-Verschlüsselung für App und NAT; verschlüsselter S3-Backend-State mit Locking |
| AWS-Authentifizierung | GitHub OIDC und temporäre Anmeldedaten statt statischer AWS-Schlüssel in der Pipeline |
| Secrets | Runtime-Zugriff auf das DB-Secret über die EC2-Rolle; kein DB-Passwort als Docker-Environment im Startskript |
| Deployment-Gates | Getrennte Rollen, Production-Freigabe, Löschschutz und keine absichtliche Ausgabe des vollständigen Plans in CI-Logs |

Offene Punkte: sichere JWT-Schlüsselbereitstellung für den AWS-Container und Authentifizierung testen, IAM-Zusatzberechtigungen als Code konsolidieren, Repository auf versehentlich versionierte Logs/DB-Dumps und sensible Artefakte prüfen, Origin-Verbindung auf HTTPS umstellen.

## Troubleshooting und Lessons Learned

Während der Umsetzung und des Deployments traten echte Infrastruktur-, IAM- und Anwendungsfehler auf:

| Fehler / Symptom | Analyse | Lösung |
|---|---|---|
| Shop lädt keine Produkte, obwohl die Datenbank Daten enthält | HTTPS-Frontend verwendete eine HTTP-Backend-URL; Browser blockierte bzw. scheiterte an API-Anfragen | `PUBLIC_BASE_URL` im Launch Template auf die HTTPS-CloudFront-Adresse gesetzt und im Container verwendet; Origin Request Policy ergänzt |
| Flask-Entwicklungsserver im AWS-Container | Entwicklungsserver ist nicht für den Produktionsbetrieb ausgelegt | Dockerfile auf Gunicorn umgestellt |
| Terraform CI/CD scheitert mit AccessDenied | Fehlende Leseoperationen für Secrets Manager und IAM | Gezielt benötigte Lese-Berechtigungen für CI-Plan und Produktionsrolle ergänzt |
| CD meldet Erfolg, aber Terraform Apply wird übersprungen | Production-Variable zum Aktivieren des Apply fehlte | `ENABLE_TERRAFORM_APPLY=true` im geschützten Production-Environment gesetzt |
| Terraform Apply schlägt beim NAT-Update fehl | CloudTrail zeigt verweigerte `StopInstances`- und danach `ModifyInstanceAttribute`-Aufrufe | Stop/Start/Modify-Berechtigungen auf die betroffene NAT-Instanz begrenzt |
| Terraform plant unerwartet 1 Löschung und 1 Erstellung | Nach dem fehlgeschlagenen Update war die NAT-Instanz gestoppt; ihre automatisch zugewiesene öffentliche IP-Adresse fehlte | NAT-Instanz wieder gestartet, Plan erneut geprüft und Deployment ohne Ressourcenaustausch abgeschlossen |
| Lokaler Terraform-Plan findet keine AWS-Credentials | Lokale CLI-Anmeldung bzw. temporäre Credentials waren für den Provider nicht verfügbar | Temporäre AWS-Credentials für die aktuelle Terminal-Sitzung bereitgestellt; keine dauerhaften Schlüssel erzeugt |

**Ergebnis des letzten Deployments (19.12.2026):** `0 to add, 3 to change, 0 to destroy`. Der Löschschutz wurde bestanden, Terraform Apply war erfolgreich und im Shop wurden alle 318 Produkte angezeigt.

Was ich gelernt habe:

- Ein grüner CI-Check ist noch kein erfolgreicher Produktionsrollout.
- Fehlermeldungen aus CloudTrail und dem Terraform-Plan nutzen, statt Berechtigungen auf Verdacht auszuweiten.
- Bei `forces replacement` anhalten und zuerst Drift bzw. Ressourcenzustand prüfen.
- Nach einem teilweise fehlgeschlagenen Apply den tatsächlichen AWS-Zustand prüfen.
- Das Frontend muss nach einem Rollout separat geprüft werden; die Erreichbarkeit der API allein reicht nicht aus.

## Testnachweise

| Test | Ergebnis / Stand |
|---|---|
| CI: Python-Lint, Unit-Tests, Docker-Build und Terraform-Prüfungen | erfolgreich für die zusammengeführte Korrektur |
| CD: Image-Build und Push, Terraform Plan, Löschschutz, Apply | erfolgreich – [GroceryMate CD #16](https://github.com/SasuSunder1991/AWS_grocery/actions/runs/50470393098) |
| Produkt-API und Shop | 318 Produkte am 19.12.2026 bestätigt |
| Sichtprüfung | Produktbilder, Kategorien und Preise im Frontend sichtbar |
| Authentifizierung, Warenkorb, Favoriten, Checkout | vollständiger Test des neuen Deployments noch ausstehend |
| Automatisierter Smoke-Test und Wiederherstellungstest | als nächste Verbesserung vorgesehen |

Manueller Smoke-Test (PowerShell):

```powershell
$baseUrl = "https://d1ms1pyzm6r355.cloudfront.net"
Invoke-RestMethod "$baseUrl/health"
(Invoke-RestMethod "$baseUrl/api/products/all_products").Count
```

Danach `/store` im Browser laden und sichtbare Produkte prüfen. Die Befehle sind als wiederholbare Testanleitung gedacht; die erwartete Produktanzahl am dokumentierten Testdatum war 318.

## Kosten und Grenzen

Kostenrelevante Komponenten sind EC2 (zwei App-Instanzen und eine NAT-Instanz), RDS, EBS, ALB, öffentliche IPv4-Adresse, CloudFront, S3, ECR, CloudWatch und Datentransfer. Die tatsächlichen Monatskosten hängen von Laufzeit, Nutzung, Region und AWS-Guthaben ab.

Die NAT-Instanz und eine bewusst auf Single-AZ konfigurierte RDS-Datenbank sind Entscheidungen für die Lernumgebung. Bei einem Ausfall dieser Komponenten kann die Anwendung beeinträchtigt werden. Eine feste Kostensumme wird ohne belegte Abrechnung nicht angegeben. Maßgeblich sind AWS Cost Explorer und AWS Budgets.

## Repository-Struktur

```text
AWS_grocery/
├── .github/workflows/
│   ├── ci.yml                 # Quality Gate und Terraform-Prüfung
│   ├── deploy.yml             # ECR und Production-Deployment
│   └── practice.yml           # Lernworkflow
├── backend/
│   ├── app/                   # Flask API, Datenbankzugriff und Tests
│   ├── Dockerfile             # Container mit Gunicorn
│   ├── requirements.txt
│   └── infrastructure/        # Hauptstack in Terraform
├── frontend/                  # React-Quellcode
├── infrastructure-ssm/        # Separates SSM-/Secrets-Lernmodul
├── infrastructure-lambda/     # Separates Lambda-/API-Gateway-Lernmodul
├── lambda/                    # Lambda-Funktionscode
└── README.md
```

## Weiterentwicklung

- [ ] Automatisierten `/health`- und Produkt-API-Smoke-Test nach dem Instance Refresh in die CD-Pipeline integrieren.
- [ ] JWT-Secret sicher zur Laufzeit bereitstellen; Login-, Warenkorb- und Favoriten-End-to-End-Tests ergänzen.
- [ ] Python-Containerbasis aktualisieren; reproduzierbaren Frontend-Build in das Image integrieren.
- [ ] CloudWatch-Logweiterleitung inklusive Neustart und SNS-Alarmierung end-to-end prüfen.
- [ ] Manuelle IAM-Policies in Terraform erfassen; Least Privilege und Origin-Schutz weiter verbessern.
- [ ] Account-spezifische Werte parametrisieren und unnötige Logs, Backups sowie Lab-Artefakte aus dem Quellcodebestand entfernen.
- [ ] Ausfallsicherheit und Kosten abwägen: RDS Multi-AZ, redundanter NAT-Zugang oder VPC-Endpunkte; Backup-Restore testen.
- [ ] TLS-Verschlüsselung bis zum ALB ergänzen und ASG-Rollout mit Ausfalltest dokumentieren.

## Quellen und Credits

Die ursprüngliche E-Commerce-Anwendung **GroceryMate** stammt von [Alejandro Roman Ibanez (Masterschool)](https://github.com/AlejandroRomanIbanez/AWS_grocery). Mein Schwerpunkt ist die AWS-Cloud-Infrastruktur, die Automatisierung, der Betrieb und die Weiterentwicklung des Deployments.

Das ursprüngliche Projekt beschreibt die MIT-Lizenz in seiner README. Die Lizenzbedingungen des Ausgangsprojekts sind bei Weiterverwendung zu beachten.

