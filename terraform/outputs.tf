output "resource_group_name" {
  value       = azurerm_resource_group.main.name
  description = "Name of the Resource Group"
}

output "function_app_name" {
  value       = azurerm_linux_function_app.main.name
  description = "Name of the Function App"
}

output "function_app_url" {
  value       = "https://${azurerm_linux_function_app.main.default_hostname}"
  description = "URL of the Function App"
}

output "storage_account_name" {
  value       = azurerm_storage_account.main.name
  description = "Name of the Storage Account"
}

output "storage_connection_string" {
  value       = azurerm_storage_account.main.primary_connection_string
  description = "Storage Account connection string"
  sensitive   = true
}

output "application_insights_key" {
  value       = azurerm_application_insights.main.instrumentation_key
  description = "Application Insights instrumentation key"
  sensitive   = true
}

# VM outputs deshabilitados - VM no incluida para ahorrar costos
# Para habilitar: renombra spot_vm.tf.disabled a spot_vm.tf y descomenta estos outputs

output "deployment_instructions" {
  value = <<-EOT

  ========================================
  DEPLOYMENT SUCCESSFUL!
  ========================================

  Next steps:

  1. Deploy Functions:
     cd ../functions
     func azure functionapp publish ${azurerm_linux_function_app.main.name}

  2. Get storage connection string:
     terraform output -raw storage_connection_string

  3. Access Function App:
     ${azurerm_linux_function_app.main.default_hostname}

  4. Monitor with Application Insights:
     https://portal.azure.com/#@/resource${azurerm_application_insights.main.id}

  5. Test your Functions:
     curl https://${azurerm_linux_function_app.main.default_hostname}/api/health

  Note: VM disabled to minimize costs (~$0.15/month vs ~$3/month)

  ========================================
  EOT
}
