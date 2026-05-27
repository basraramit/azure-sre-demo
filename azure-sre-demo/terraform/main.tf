terraform{
    required_version = ">= 1.6.0"
    required_providers {
        azurerm = {
            source = "hashicorp/azurerm"
            version = "~> 4.0"
        }
    }
}

provider "azurerm" {
    features {
        resource_group {
            prevent_deletion_if_contains_resources = false
        }
    }
    subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "main" {
    name = var.resource_group_name
    location = var.location
    tags = {
        project = "sre-demo"
        managed_by = "terraform"
    }
}

resource "azurerm_container_registry" "acr" {
    name = var.acr_name
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    sku = "Basic"
    admin_enabled = false
    tags = azurerm_resource_group.main.tags
}

resource "azurerm_log_analytics_workspace" "main" {
    name = "${var.prefix}-logs"
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    sku = "PerGB2018"
    retention_in_days = 30
    tags = azurerm_resource_group.main.tags
}

resource "azurerm_kubernetes_cluster" "aks" {
    name = var.aks_cluster_name
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    dns_prefix = var.prefix
    kubernetes_version = "1.35.4"
    oidc_issuer_enabled = true
    workload_identity_enabled = true

    default_node_pool {
        name = "default"
        vm_size = "Standard_B2als_v2"
        auto_scaling_enabled = true
        min_count = 1
        max_count = 3
        os_disk_size_gb = 30
    }

    identity {
        type = "SystemAssigned"
    }


    #Conect AKS to Log Analytics 
    oms_agent {
        log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
        }

        network_profile {
            network_plugin = "azure"
            load_balancer_sku = "standard"
        }

        tags = azurerm_resource_group.main.tags
}

resource "azurerm_role_assignment" "aks_acr_pull" {
    principal_id = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
    role_definition_name = "AcrPull"
    scope = azurerm_container_registry.acr.id
    skip_service_principal_aad_check = true
}

resource "azurerm_application_insights" "main" {
    name = "${var.prefix}-appinsights"
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    workspace_id = azurerm_log_analytics_workspace.main.id
    application_type = "java"
    tags = azurerm_resource_group.main.tags
}

resource "azurerm_dashboard_grafana" "main" {
    name = "${var.prefix}-grafana"
    resource_group_name = azurerm_resource_group.main.name
    location = var.grafana_location
    grafana_major_version = 11
    sku = "Standard"

    identity {
        type = "SystemAssigned"
    }
}

resource "azurerm_role_assignment" "grafana_monitoring_reader" {
    scope = "/subscriptions/${data.azurerm_subscription.current.subscription_id}"
    role_definition_name = "Monitoring Reader"
    principal_id = azurerm_dashboard_grafana.main.identity[0].principal_id
}

data "azurerm_subscription" "current" {}
