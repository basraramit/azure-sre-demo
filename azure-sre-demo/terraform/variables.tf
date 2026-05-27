variable "resource_group_name" {
    default = "sre-demo-rg"
}

variable "location" {
    default = "canadaeast"
}

variable "prefix" {
    default = "sredemorb"
}

variable "acr_name" {
    default = "sredemoacrrb"
}

variable "aks_cluster_name" {
    default = "sre-demo-aks"
}

variable "grafana_location" {
    description = "Location for manager Grafana"
    default = "canadacentral"
}

variable "subscription_id" {
    description = "Your Azure subscription ID"
    default = ""
}