# Variables de Configuración
# Es una buena práctica usar variables para el ID del proyecto y la región.
variable "gcp_project_id" {
  description = "ID del proyecto de Google Cloud donde se desplegarán los recursos."
  type        = string
}

variable "gcp_region" {
  description = "Región predeterminada de Google Cloud (ej. us-central1)."
  type        = string
  default     = "us-central1" # Puedes cambiar el valor predeterminado
}

variable "gcp_db_password" {
  description = "Contraseña para el usuario de la base de datos PostgreSQL."
  type        = string
}