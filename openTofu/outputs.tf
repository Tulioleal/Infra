output "vm_external_ip" {
  value = google_compute_instance.vm_e2_micro_nginx.network_interface[0].access_config[0].nat_ip
  description = "La IP pública para acceder al servidor Nginx."
}

output "db_public_ip" {
  value       = google_sql_database_instance.postgres_instance.public_ip_address
  description = "La IP pública de la instancia de PostgreSQL."
}