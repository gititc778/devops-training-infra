terraform {
  required_version = "1.15.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15"
    }
  }

  # State is kept locally for now (terraform.tfstate in this folder).
  # Switch to an azurerm backend later if the state needs to be shared.
}
