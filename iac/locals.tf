locals {
  spacelift_org     = "cko-data-platform"
  worker_pool_name  = "cko-data-platform"
  worker_pools_map  = { for w in data.spacelift_worker_pools.worker_pools.worker_pools : w["name"] => w["worker_pool_id"] }
  worker_pool       = local.worker_pools_map[local.worker_pool_name]
  terraform_version = "1.7.0"
  project_roots     = ["iac/topics"]
}
