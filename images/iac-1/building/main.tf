# The cloud of Lantern

variable "office" {
  description = "The address of our office"
  default     = "198.51.100.20/32"
}

resource "aws_s3_bucket" "orders" {
  bucket = "lantern-orders"
}

resource "aws_s3_bucket_public_access_block" "orders" {
  bucket                  = aws_s3_bucket.orders.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

resource "aws_security_group" "shop" {
  name = "shop"

  ingress {
    description = "The customers"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Ada looks after the machine"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "orders" {
  identifier          = "orders"
  engine              = "postgres"
  instance_class      = "db.t4g.micro"
  allocated_storage   = 20
  username            = "shop"
  password            = "DB_PASSWORD"
  storage_encrypted   = false
  publicly_accessible = true
  skip_final_snapshot = true
}
