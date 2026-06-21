# 1. Configure the Terraform Provider for Google Cloud
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "project-fabc43c9-b588-4a3c-b84" # Replace with your GCP Project ID
  region  = "us-central1"
  zone    = "us-central1-a"
}

# 2. Allocate a Static External IP Address (Optional but recommended for consistency)
resource "google_compute_address" "static_ip" {
  name = "ubuntu-vm-static-ip"
}

# 3. Create the Ubuntu Linux Virtual Machine Instance
resource "google_compute_instance" "ubuntu_vm" {
  name         = "ubuntu-linux-vm"
  machine_type = "e2-medium" # Cost-effective general-purpose machine type
  zone         = "us-central1-a"

  # Allows updating machine configurations without manual deletion
  allow_stopping_for_update = true 

  # Configure the Boot Disk with the latest stable Ubuntu LTS
  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64" # Canonical Ubuntu 24.04 LTS
      size  = 20 # Disk size in GB
      type  = "pd-standard"
    }
  }

  # Attach the instance to a network
  network_interface {
    network = "default" # Attaches to your project's default VPC network

    # Including this block allocates a public external IP
    access_config {
      nat_ip = google_compute_address.static_ip.address
    }
  }

  # Add tags for firewall rules (e.g., if you want to allow HTTP traffic later)
  tags = ["http-server", "ssh-server"]

  # Metadata keys can be used to inject SSH keys or startup scripts
  metadata = {
    ssh-keys = "your_username:${file("~/.ssh/id_rsa.pub")}" # Inject local public SSH key
  }

  # Ensures basic Google Cloud metadata API scopes are enabled
  service_account {
    scopes = ["cloud-platform"]
  }
}

# 4. Output the public IP address after deployment
output "vm_public_ip" {
  description = "The public IP address of the newly deployed Ubuntu VM"
  value       = google_compute_address.static_ip.address
}
