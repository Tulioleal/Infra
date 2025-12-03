# Especifica la versión requerida del proveedor de Google.
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0" # Usa la última versión principal estable
    }
  }
}

# Configura el proveedor con las variables definidas.
provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

# 2. Obtener la Imagen del SO (Ubuntu 22.04 LTS)
data "google_compute_image" "ubuntu_2204" {
  family  = "ubuntu-2204-lts"
  project = "ubuntu-os-cloud"
}

# 3. Creación de la VM e2-micro con Startup Script
resource "google_compute_instance" "vm_e2_micro_nginx" {
  name         = "mi-servidor-nginx-e2"
  machine_type = "e2-micro"
  # Define la zona usando la variable de región + '-a'
  zone         = "${var.gcp_region}-a"

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu_2204.self_link
    }
  }

  network_interface {
    network = "default" # Usar la red por defecto
    
    access_config {
      # Asigna una IP pública efímera
    }
  }

  # Script de Inicio: Instala Nginx y configura la página HTML
  metadata = {
    startup-script = <<-EOT
      #!/bin/bash
      
      # Actualizar paquetes e instalar Nginx
      sudo apt-get update -y
      sudo apt-get install -y nginx
      sudo apt install postgresql-client -y

      # Crear una página HTML personalizada
      echo "<html><body><h1>¡Exito! Terraform desplego Nginx en GCP.</h1><h2>Aleluya</h2></body></html>" | sudo tee /var/www/html/index.html
      
      # Asegurar que Nginx esté corriendo y se inicie automáticamente
      sudo systemctl start nginx
      sudo systemctl enable nginx
    EOT
  }

  # Etiqueta para que la regla de firewall aplique a esta VM
  tags = ["http-server-tag"]
}

# 4. Creación de la Regla de Firewall (Permitir HTTP en Puerto 80)
resource "google_compute_firewall" "allow_http_traffic" {
  name    = "allow-http-80-for-nginx-vm"
  network = "default" 

  allow {
    protocol = "tcp"
    ports    = ["80"] # Tráfico HTTP
  }

  # Acceso desde cualquier IP (Internet)
  source_ranges = ["0.0.0.0/0"] 

  # Aplica solo a las VMs con la etiqueta 'http-server-tag'
  target_tags = ["http-server-tag"]
}

# 5. Configuración de la Instancia PostgreSQL (Cloud SQL)
resource "google_sql_database_instance" "postgres_instance" {
  database_version = "POSTGRES_15"
  name             = "mi-db-postgres-app"
  region           = var.gcp_region # Región solicitada

  settings {
    tier = "db-f1-micro"

    ip_configuration {
      ipv4_enabled = true
      
      # Permite conexiones desde cualquier IP (0.0.0.0/0)
      authorized_networks {
        value = "0.0.0.0/0" 
      }
    }
  }
  deletion_protection = false 
}

# Crear Base de Datos "mi_app"
resource "google_sql_database" "mi_app_db" {
  name     = "mi_app"
  instance = google_sql_database_instance.postgres_instance.name
}

# Crear Usuario "appuser"
resource "google_sql_user" "appuser" {
  name     = "appuser"
  instance = google_sql_database_instance.postgres_instance.name
  password = var.gcp_db_password
}

# 6. Salidas (Outputs)

output "vm_external_ip" {
  value = google_compute_instance.vm_e2_micro_nginx.network_interface[0].access_config[0].nat_ip
  description = "La IP pública para acceder al servidor Nginx."
}

output "db_public_ip" {
  value       = google_sql_database_instance.postgres_instance.public_ip_address
  description = "La IP pública de la instancia de PostgreSQL."
}