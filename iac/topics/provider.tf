terraform {
  required_version = ">= 0.15"
  backend "s3" {}
  required_providers {
    kafka = {
      source  = "Mongey/kafka"
      version = "0.5.4"
    }
  }
}


provider "aws" {
  region = "eu-west-1"
  assume_role {
    role_arn     = var.role_arn
    session_name = "Terraform"
  }
}


provider "kafka" {
  bootstrap_servers = split(",", data.aws_msk_cluster.agora_msk.bootstrap_brokers_sasl_scram)
  sasl_mechanism    = "scram-sha512"
  sasl_username     = "kafka-connect"
  sasl_password     = jsondecode(data.aws_secretsmanager_secret_version.kafka_connect.secret_string)["password"]
}
