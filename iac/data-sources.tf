data "aws_secretsmanager_secret_version" "spacelift" {
  secret_id = "spacelift.io"
}

data "spacelift_worker_pools" "worker_pools" {}

data "spacelift_context" "git" {
  context_id = "cko-devops"
}

data "spacelift_context" "aws_qa" {
  context_id = "aws-qa"
}

data "spacelift_context" "aws_sbox" {
  context_id = "aws-sbox"
}

data "spacelift_context" "aws_prod" {
  context_id = "aws-prod"
}

// Datadog
data "spacelift_context" "datadog" {
  context_id = "cdp-datadog"
}

// Push and Trigger policies for the database stacks
data "spacelift_policy" "cko_push" {
  policy_id = "cko-dp-git_push-project-root-and-label-tracking"
}

// Allow access to Kafka github team
data "spacelift_policy" "access" {
  policy_id = "cko-dp-access-all-eng-ro"
}
