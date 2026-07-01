# Main.tf (terraform main file) for the IaC deployment

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# features {} is required by azurerm even when empty.
# It enables default behaviors that would otherwise need to be opted into.
provider "azurerm" {
  features {}
}

# Azure resource group
resource "azurerm_resource_group" "rg" {
  name     = "rg-lab04-tf-javen"  
  location = "East US"
}

# Virtual network deployed here
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-terraform"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

# Subnet within our virtual network... all IaC baby!!
resource "azurerm_subnet" "subnet" {
  name                 = "snet-backend"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}


# This creates an empty NSG — rules would be added in a real deployment.
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}



 
