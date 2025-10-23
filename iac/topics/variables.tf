variable "environment" {}

variable "role_arn" {
  description = "Pulled from SPL"
}

variable "team" {
  default = "${TEAM}"
}

variable "service" {
  default = "topics"
}

variable "region" {
  default = "eu-west-1"
}

variable "restart_nonce" {
  description = "Nonce to restart the Flink application"
  type        = string
  default     = ""
}

variable "job_manager_memory" {
  description = "Memory for the job manager"
  type        = string
  default     = "2048m"
}

variable "job_manager_cpu" {
  description = "CPU for the job manager in cores"
  type        = number
  default     = 1
}

variable "taskmanager_memory" {
  description = "Memory for the task manager"
  type        = string
  default     = "4096m"
}

variable "taskmanager_cpu" {
  description = "CPU for the task manager in cores"
  type        = number
  default     = 1
}

variable "taskmanager_slots" {
  description = "Number of slots per task manager"
  type        = number
  default     = 2
}

variable "taskmanager_instances" {
  description = "Number of task manager instances"
  type        = number
  default     = 2
}

variable "flink_application_name" {
  description = "Name of the Flink application"
  type        = string
  default     = "${PROJECT}"
}

variable "image" {
  description = "Docker image for the Flink application"
  type        = string
  default     = "cko-dp/flink"
}

variable "image_tag" {
  description = "Docker image tag for the Flink application"
  type        = string
  default     = "1_20-v0.6.3-sql"
}

variable "max_instances_per_node" {
  description = "Maximum number of task manager instances per node"
  type        = number
  default     = 0
}

variable "mount_job_folder" {
  description = "Whether to mount the job folder"
  type        = bool
  default     = false
}

variable "language" {
  description = "Programming language used in the Flink job (e.g., 'java', 'sql', 'python')"
  type        = string
  default     = "sql"
}

variable "write_buffer_size" {
  description = "Write buffer size for the Flink job"
  type        = string
  default     = "65536"
}

variable "checkpointing_interval" {
  description = "Checkpointing interval for the Flink job"
  type        = string
  default     = "20m"
}

variable "checkpointing_min_pause" {
  description = "Minimum pause between checkpoints for the Flink job"
  type        = string
  default     = "20m"
}

variable "initial_savepoint_path" {
  description = "Initial savepoint path for the Flink job"
  type        = string
  default     = null
}

variable "savepoint_redeploy_nonce" {
  description = "Nonce to trigger redeployment from savepoint"
  type        = number
  default     = null
}

variable "args" {
  description = "Arguments for the Flink job"
  type        = list(string)
  default     = []
}

variable "jar_uri" {
  description = "URI of the JAR file for the Flink job"
  type        = string
  # Default for the Flink SQL runner jar
  default = "local:///opt/flink/job/main.jar"
}

variable "entry" {
  description = "Entry point for the Flink job"
  type        = string
  # Default for the Flink SQL runner
  default = "com.checkout.task.Runner"
}

variable "upgrade_mode" {
  description = "Upgrade mode for the Flink job (e.g., 'stateless', 'savepoint', 'last-state')"
  type        = string
  default     = "last-state"
}

variable "classloader_parent_first_patterns_additional" {
  description = "Additional classloader parent first patterns"
  type        = string
  default     = ""
}

variable "state_size_limit" {
  description = "State size limit for the Flink job"
  type        = string
  default     = "8Gi"
}

variable "env" {
  description = "Environment variables for the Flink job"
  type = list(object({
    name  = string
    value = string
  }))
  default = [
    {
      name  = "FLINK_PROPERTIES"
      value = "classloader.check-leaked-classloader: false"
    }
  ]
}

variable "additional_fields" {
  description = "Additional fields for the Flink job"
  type        = map(any)
  default     = null
}

variable "log_configuration" {
  description = "Log configuration for the Flink application"
  type = object({
    log4j2ConsoleProperties = optional(string, null)
  })
  default = {
    log4j2ConsoleProperties = null
  }
}
