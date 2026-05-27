output "resource_group_name" {
    value = azurerm_resource_group.main.name
    description = "Use this in Github Secret: AKS_RESOURCE_GROUP"
}

output "acr_login_server" {
  value       = azurerm_container_registry.acr.login_server
  description = "Use this in GitHub Secret: ACR_LOGIN_SERVER"
}

output "aks_cluster_name" {
  value       = azurerm_kubernetes_cluster.aks.name
  description = "Use this in GitHub Secret: AKS_CLUSTER_NAME"
}

output "get_credentials_command" {
  value = "az aks get-credentials --resource-group ${azurerm_resource_group.main.name} --name ${azurerm_kubernetes_cluster.aks.name}"
  description = "Run this after terraform apply to configure kubectl"
}

output "app_insights_connection_string" {
  value     = azurerm_application_insights.main.connection_string
  sensitive = true
  description = "Inject as APPLICATIONINSIGHTS_CONNECTION_STRING env var in deployment.yaml"
}

output "grafana_endpoint" {
  value       = azurerm_dashboard_grafana.main.endpoint
  description = "Your Azure Managed Grafana URL"
}