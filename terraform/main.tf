terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  # Solo registrar Resource Providers necesarios (más rápido)
  skip_provider_registration = true
}

# Random strings for unique names
resource "random_string" "unique" {
  length  = 8
  special = false
  upper   = false
}

resource "random_password" "sql_password" {
  length  = 16
  special = true
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "${var.project_name}-rg"
  location = var.location

  tags = {
    Environment = var.environment
    Project     = "azure-serverless-scraper"
    ManagedBy   = "Terraform"
  }
}

# Storage Account
resource "azurerm_storage_account" "main" {
  name                     = "${var.project_name}st${random_string.unique.result}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    Environment = var.environment
    Project     = "web-scraper"
  }
}

# Storage Queue for heavy jobs
resource "azurerm_storage_queue" "heavy_jobs" {
  name                 = "heavy-scraping-jobs"
  storage_account_name = azurerm_storage_account.main.name
}

# Storage Container for scraped data
resource "azurerm_storage_container" "scraped_data" {
  name                  = "scraped-data"
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"
}

# App Service Plan (Consumption)
resource "azurerm_service_plan" "main" {
  name                = "${var.project_name}-plan"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Linux"
  sku_name            = "Y1" # Consumption Plan

  tags = {
    Environment = var.environment
  }
}

# Function App
resource "azurerm_linux_function_app" "main" {
  name                = "${var.project_name}-func-${random_string.unique.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  storage_account_name       = azurerm_storage_account.main.name
  storage_account_access_key = azurerm_storage_account.main.primary_access_key
  service_plan_id            = azurerm_service_plan.main.id

  site_config {
    application_stack {
      python_version = "3.9"
    }

    cors {
      allowed_origins = ["*"]
    }
  }

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME"       = "python"
    "AzureWebJobsStorage"            = azurerm_storage_account.main.primary_connection_string
    "APPINSIGHTS_INSTRUMENTATIONKEY" = azurerm_application_insights.main.instrumentation_key
    "AZURE_SUBSCRIPTION_ID"          = data.azurerm_client_config.current.subscription_id
    "RESOURCE_GROUP_NAME"            = azurerm_resource_group.main.name
    "SPOT_VM_NAME"                   = "${var.project_name}-spot-vm"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = var.environment
  }
}

# Application Insights
resource "azurerm_application_insights" "main" {
  name                = "${var.project_name}-insights"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  application_type    = "web"

  tags = {
    Environment = var.environment
  }
}

# Azure SQL Database (Serverless) - OPCIONAL, comentado para ahorrar costos
# Descomenta si necesitas usar SQL Database

# resource "azurerm_mssql_server" "main" {
#   name                         = "${var.project_name}-sql-${random_string.unique.result}"
#   resource_group_name          = azurerm_resource_group.main.name
#   location                     = azurerm_resource_group.main.location
#   version                      = "12.0"
#   administrator_login          = "sqladmin"
#   administrator_login_password = random_password.sql_password.result
#
#   tags = {
#     Environment = var.environment
#   }
# }
#
# resource "azurerm_mssql_database" "main" {
#   name      = "${var.project_name}-db"
#   server_id = azurerm_mssql_server.main.id
#
#   sku_name = "GP_S_Gen5_1" # Serverless: 1 vCore
#
#   auto_pause_delay_in_minutes = 60 # Auto-pause después de 1 hora
#   min_capacity                = 0.5
#   max_capacity                = 1
#
#   tags = {
#     Environment = var.environment
#   }
# }

# Get current Azure client config
data "azurerm_client_config" "current" {}
