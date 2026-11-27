
import logging
import shutil
import tempfile
import zipfile
from logging.handlers import RotatingFileHandler
import os
import socket
from flask import Flask, send_from_directory, render_template, request
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
from flask_jwt_extended import JWTManager
from sqlalchemy import text
from flask_migrate import Migrate
from dotenv import load_dotenv
from datetime import timedelta
import requests
from dateutil import parser

from .ssm_config import load_database_uri


# ==========================================
# Environment Configuration
# ==========================================

DEPLOYMENT_ENV = os.getenv(
    "DEPLOYMENT_ENV", "local"
).lower()

# Local environment only
# Production must not load secrets from .env
if DEPLOYMENT_ENV not in ("aws", "production", "prod"):
    load_dotenv()

db = SQLAlchemy()

GITHUB_USERNAME = "AlejandroRomanIbanez"
REPO_NAME = "AWS_grocery"

FRONTEND_BUILD_ZIP = "frontend-build.zip"

FRONTEND_BUILD_PATH = os.path.abspath(
    os.path.join(
        os.path.dirname(__file__),
        "../../frontend/build"
    )
)

TMP_ZIP_PATH = os.path.join(
    tempfile.gettempdir(),
    "frontend-build.zip"
)

GITHUB_RELEASE_URL = (
    f"https://github.com/{GITHUB_USERNAME}/"
    f"{REPO_NAME}/releases/latest/download/"
    f"{FRONTEND_BUILD_ZIP}"
)


# ==========================================
# Database Configuration
# ==========================================

class Config:
    """GroceryMate application configuration."""

    POSTGRES_URI = load_database_uri()

    if not POSTGRES_URI:
        raise ValueError(
            "Database configuration is missing."
        )

    SQLALCHEMY_DATABASE_URI = POSTGRES_URI
    SQLALCHEMY_TRACK_MODIFICATIONS = False

    JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")
    JWT_ACCESS_TOKEN_EXPIRES = timedelta(hours=4)

    @classmethod
    def is_rds(cls):
        """Check whether AWS production is enabled."""
        return DEPLOYMENT_ENV in (
            "aws", "production", "prod"
        )

    @classmethod
    def is_local_postgres(cls):
        return not cls.is_rds()


def detect_environment():
    if Config.is_rds():
        print("Running on AWS RDS (Production)")
    else:
        print("Running in Local PostgreSQL")

    # Never print a database URI containing passwords
    print("Database configuration loaded")


detect_environment()


# ==========================================
# Frontend Functions
# ==========================================

def fetch_frontend():
    """
    Fetches the latest frontend build from
    GitHub Releases.
    """

    if os.path.exists(FRONTEND_BUILD_PATH):
        print(
            "Frontend build is already present. "
            "Checking for updates..."
        )

        latest_release_timestamp = (
            get_github_release_timestamp()
        )

        local_build_timestamp = (
            get_local_build_timestamp()
        )

        if (
            latest_release_timestamp
            and local_build_timestamp
        ):
            if (
                local_build_timestamp
                >= latest_release_timestamp
            ):
                print("Frontend build is up to date.")
                return

            print(
                "Frontend build is outdated. "
                "Fetching the latest version..."
            )
    else:
        print(
            "Frontend build not found. "
            "Fetching the latest version..."
        )

    try:
        response = requests.get(
            GITHUB_RELEASE_URL,
            stream=True
        )

        if response.status_code == 200:

            with open(TMP_ZIP_PATH, "wb") as f:
                f.write(response.content)

            frontend_dir = os.path.dirname(
                FRONTEND_BUILD_PATH
            )

            os.makedirs(
                frontend_dir,
                exist_ok=True
            )

            temp_extract_path = os.path.join(
                frontend_dir,
                "temp_extract"
            )

            shutil.rmtree(
                temp_extract_path,
                ignore_errors=True
            )

            os.makedirs(temp_extract_path)

            with zipfile.ZipFile(
                TMP_ZIP_PATH, "r"
            ) as zip_ref:
                zip_ref.extractall(temp_extract_path)

            if os.path.exists(FRONTEND_BUILD_PATH):
                shutil.rmtree(FRONTEND_BUILD_PATH)

            os.makedirs(FRONTEND_BUILD_PATH)

            if os.path.exists(
                os.path.join(
                    temp_extract_path,
                    "build",
                    "index.html"
                )
            ):
                source_dir = os.path.join(
                    temp_extract_path,
                    "build"
                )

                print(
                    "Found build directory in zip, "
                    "using its contents"
                )

            elif os.path.exists(
                os.path.join(
                    temp_extract_path,
                    "index.html"
                )
            ):
                source_dir = temp_extract_path

                print(
                    "Found files at root of zip, "
                    "moving them to build directory"
                )

            else:
                raise Exception(
                    "Could not find index.html "
                    "in the extracted content"
                )

            for item in os.listdir(source_dir):

                source = os.path.join(
                    source_dir, item
                )

                dest = os.path.join(
                    FRONTEND_BUILD_PATH, item
                )

                if os.path.isdir(source):
                    shutil.copytree(source, dest)
                else:
                    shutil.copy2(source, dest)

            print(
                "Frontend files successfully "
                "moved to build directory"
            )

            if not os.path.exists(
                os.path.join(
                    FRONTEND_BUILD_PATH,
                    "index.html"
                )
            ):
                raise Exception(
                    "Failed to find index.html "
                    "in final build directory"
                )

            shutil.rmtree(temp_extract_path)
            os.remove(TMP_ZIP_PATH)

            print(
                "Frontend build downloaded "
                "and extracted successfully"
            )

        else:
            print(
                "Failed to download frontend build. "
                f"Status Code: {response.status_code}"
            )

    except Exception as e:
        print(f"Error fetching frontend: {e}")

        if "temp_extract_path" in locals():
            shutil.rmtree(
                temp_extract_path,
                ignore_errors=True
            )

        if os.path.exists(TMP_ZIP_PATH):
            os.remove(TMP_ZIP_PATH)

        raise


def get_github_release_timestamp():
    """
    Get the timestamp of the latest release.
    """

    release_api_url = (
        f"https://api.github.com/repos/"
        f"{GITHUB_USERNAME}/{REPO_NAME}/releases/latest"
    )

    try:
        response = requests.get(release_api_url)

        if response.status_code == 200:
            timestamp_iso = response.json().get(
                "published_at"
            )

            if timestamp_iso:
                return int(
                    parser.parse(timestamp_iso).timestamp()
                )

    except Exception as e:
        print(
            f"Error fetching GitHub release timestamp: {e}"
        )

    return None


def get_local_build_timestamp():
    """Get local frontend build timestamp."""

    try:
        return os.path.getmtime(
            FRONTEND_BUILD_PATH
        )
    except Exception:
        return None


# ==========================================
# Flask Application
# ==========================================

def create_app():
    """
    Creates and configures GroceryMate.
    """

    fetch_frontend()

    app = Flask(
        __name__,
        static_folder="../../frontend/build/static",
        template_folder=os.path.join(
            os.path.dirname(__file__),
            "../../frontend/build"
        )
    )

    CORS(
        app,
        resources={r"/*": {"origins": "*"}}
    )

    app.config.from_object(Config)

    db.init_app(app)

    with app.app_context():
        database_uri = app.config[
            "SQLALCHEMY_DATABASE_URI"
        ]

        if str(database_uri).startswith("sqlite"):
            db.session.execute(
                text("PRAGMA foreign_keys=ON")
            )

    JWTManager(app)
    Migrate(app, db)
    setup_logging(app)

    from .routes.auth_routes import auth_bp
    from .routes.user_routes import user_bp
    from .routes.product_routes import product_bp
    from .routes.health_routes import health_bp
    from .routes.config_routes import config_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(user_bp)
    app.register_blueprint(product_bp)
    app.register_blueprint(health_bp)
    app.register_blueprint(config_bp)

    def inject_backend_url():
        """Get backend URL from current request."""

        proto = request.headers.get(
            "X-Forwarded-Proto",
            request.scheme
        )

        host = request.headers.get(
            "X-Forwarded-Host",
            request.host
        )

        print(
            f"Resolved URL - Proto: {proto}, Host: {host}"
        )

        return f"{proto}://{host}"

    @app.route("/", defaults={"path": ""})
    @app.route("/<path:path>")
    def serve_react_app(path):

        if (
            path != ""
            and os.path.exists(
                os.path.join(app.static_folder, path)
            )
        ):
            return send_from_directory(
                app.static_folder, path
            )

        backend_url = inject_backend_url()

        return render_template(
            "index.html",
            backend_url=backend_url
        )

    return app


# ==========================================
# Logging
# ==========================================

def setup_logging(app):
    """
    Set up rotating application log files.
    """

    if not os.path.exists("logs"):
        os.mkdir("logs")

    log_file = "logs/app.log"

    file_handler = RotatingFileHandler(
        log_file,
        maxBytes=1024 * 1024,
        backupCount=5
    )

    file_handler.setLevel(logging.INFO)

    formatter = logging.Formatter(
        "%(asctime)s - %(name)s - "
        "%(levelname)s - %(message)s"
    )

    file_handler.setFormatter(formatter)

    app.logger.addHandler(file_handler)
    app.logger.setLevel(logging.INFO)
