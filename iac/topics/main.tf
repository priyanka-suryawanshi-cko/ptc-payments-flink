module "tags" {
  source        = "git@github.com/cko-core-terraform/terraform-aws-tags.git?ref=1.3.0"
  service       = var.service
  environment   = var.environment
  product       = var.flink_application_name
  product_group = var.team
  team          = var.team
}

data "aws_caller_identity" "current" {}

data "aws_msk_cluster" "agora_msk" {
  cluster_name = "agora-msk-${local.environment[data.aws_caller_identity.current.account_id]}"
}

data "aws_secretsmanager_secret" "kafka_connect" {
  name = "AmazonMSK_kafka-connect"
}

data "aws_secretsmanager_secret_version" "kafka_connect" {
  secret_id = data.aws_secretsmanager_secret.kafka_connect.id
}

data "aws_eks_cluster" "cluster" {
  name = "data-platform-eks-${local.environment[data.aws_caller_identity.current.account_id]}"
}

locals {
  environment = {
    851429951072 = "dev"
    711533748762 = "qa"
    686496747715 = "sbox"
    851392519502 = "prod"
  }
}

module "flink_application" {
  source = "github.com/cko-data-platform/cdp-streaming-platform//terraform_modules/flink_application?ref=v0.6.3"
  helm_values = {
    image        = var.image
    image_tag    = var.image_tag
    environment  = var.environment
    name         = var.flink_application_name
    namespace    = var.team
    team         = var.team
    restartNonce = var.restart_nonce
    tags = {
      team    = var.team
      cluster = data.aws_eks_cluster.cluster.name
    }
    Taskmanagers = {
      slots               = var.taskmanager_slots
      memory              = var.taskmanager_memory
      cpu                 = var.taskmanager_cpu
      instances           = var.taskmanager_instances
      maxInstancesPerNode = var.max_instances_per_node
      mountJobFolder      = var.mount_job_folder
    }
    Jobmanager = {
      memory = var.job_manager_memory
      cpu    = var.job_manager_cpu
    }
    Job = {
      restFlameGraphEnabled                    = true
      language                                 = var.language
      writeBufferSize                          = var.write_buffer_size
      checkpointingInterval                    = var.checkpointing_interval
      checkpointingMinPause                    = var.checkpointing_min_pause
      initialSavepointPath                     = var.initial_savepoint_path
      savepointRedeployNonce                   = var.savepoint_redeploy_nonce
      args                                     = var.args
      jarUri                                   = var.jar_uri
      entry                                    = var.entry
      upgradeMode                              = var.upgrade_mode
      classloaderParentFirstPatternsAdditional = var.classloader_parent_first_patterns_additional
      state                                    = { sizeLimit = var.state_size_limit }
      env                                      = var.env
      additional_fields                        = var.additional_fields
    }
    LogConfiguration = var.log_configuration
  }
}
