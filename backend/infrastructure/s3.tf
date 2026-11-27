
# ==========================================
# GroceryMate - S3 Bucket
# ==========================================

# 1. S3 Bucket erstellen
resource "aws_s3_bucket" "avatars" {
  bucket_prefix = "grocerymate-avatars-"

  tags = {
    Name        = "grocerymate-avatars"
    Environment = "Dev"
  }
}

# 2. Öffentlichen Zugriff blockieren
resource "aws_s3_bucket_public_access_block" "avatars" {
  bucket = aws_s3_bucket.avatars.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 3. Versionierung aktivieren
resource "aws_s3_bucket_versioning" "avatars" {
  bucket = aws_s3_bucket.avatars.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 4. S3-Verschlüsselung aktivieren
resource "aws_s3_bucket_server_side_encryption_configuration" "avatars" {
  bucket = aws_s3_bucket.avatars.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}






/*
1 Block
resorce : Terraform soll eine AWS-Resource verwalten
aws_s3_bucket: Resource Typ: S3 Bucket
avatars: Interner Name innerhalb von Terraform
bucket_prefix: Anfang des Bucket-Names
tags: Zusätzliche information zur Ressources
Environment ="Dev"=> Der Bucket gehört zur Entwicklungsumgebung
2 block 
block_public_acls: Verhindert neuen öffentlichen ACL_Berechtigen 
block _public_policy: Verhindert neue öffentliche Bucket-Policy
ignore_public_acls: Ignoriert öffentliche ACL_Berechtigungen
restrict_public_buckets: Beschränkung öffentlicher Zugriff bei öffentliche Policies 

Alle vier stehen auf true, damit der öffentliche Zugriff blockiert wird.



*/