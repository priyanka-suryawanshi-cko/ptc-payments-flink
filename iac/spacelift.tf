module "spacelift_stack" {
  source = "github.com/cko-core-terraform/terraform-spacelift-stack.git?ref=6.8.2"

  repository = "${PROJECT}"

  branches = ["main"]

  cko_component_id = "${PROJECT}"
  project_roots    = local.project_roots

  terraform_workspace_config = {
    "qa" = {
      "github_action_deploy" = true
      "autodeploy"           = true
      "policy_attachments"   = [data.spacelift_policy.cko_push.id, data.spacelift_policy.access.id]
      "context_attachments" = [
        data.spacelift_context.git.context_id,
        data.spacelift_context.aws_qa.context_id,
        data.spacelift_context.datadog.context_id,
      ]
    }
    "sbox" = {
      "github_action_deploy" = true
      "autodeploy"           = false
      "policy_attachments"   = [data.spacelift_policy.cko_push.id, data.spacelift_policy.access.id]
      "context_attachments" = [
        data.spacelift_context.git.context_id,
        data.spacelift_context.aws_sbox.context_id,
        data.spacelift_context.datadog.context_id,
      ]
    }
    "prod" = {
      "github_action_deploy" = false
      "autodeploy"           = false
      "policy_attachments"   = [data.spacelift_policy.cko_push.id, data.spacelift_policy.access.id]
      "context_attachments" = [
        data.spacelift_context.git.context_id,
        data.spacelift_context.aws_prod.context_id,
        data.spacelift_context.datadog.context_id,
      ]
    }
  }

  terraform_version       = local.terraform_version
  autoretry               = true
  autodeploy              = true
  administrative          = false
  worker_pool_id          = local.worker_pool
  local_preview           = true
  terraform_workflow_tool = "OPEN_TOFU"
}
