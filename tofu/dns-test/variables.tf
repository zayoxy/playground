variable "dns_master_zone" {
  default     = "example.com."
  type        = string
  description = "Zone of the domain to use for each DNS record"
}

variable "dns_update_key_secret" {
  type        = string
  sensitive   = true
  nullable    = false
  description = "Base64-encoded TSIG secret shared by BIND9 and the DNS provider"

  validation {
    condition     = can(regex("^[A-Za-z0-9+/]{43}=$", var.dns_update_key_secret))
    error_message = "Provide a 32-byte Base64-encoded secret (generate with openssl rand -base64 32)."
  }
}
