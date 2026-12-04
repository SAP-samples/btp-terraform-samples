output "genai_envs" {
  description = "Environment variables for AI Core and HANA Cloud. Contains credentials."
  value       = join("\n", [module.ai_setup.ai_core_envs, module.hana_cloud_setup.hana_cloud_envs])
  sensitive   = true
}
