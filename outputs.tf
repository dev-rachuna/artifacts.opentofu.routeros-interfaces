output "interface_names" {
  description = "Resolved RouterOS names of interfaces managed by this module."
  value       = local.interface_names
}

output "ip_addresses" {
  description = "IPv4 address resources created by this module."
  value = {
    for key, address in routeros_ip_address.this : key => {
      id        = address.id
      interface = address.interface
      address   = address.address
    }
  }
}
