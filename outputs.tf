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

output "dhcp_clients" {
  description = "DHCP client resources created by this module."
  value = {
    for key, client in routeros_ip_dhcp_client.this : key => {
      id        = client.id
      interface = client.interface
    }
  }
}

output "dhcp_servers" {
  description = "DHCP server resources created by this module."
  value = {
    for key, server in routeros_ip_dhcp_server.this : key => {
      id        = server.id
      name      = server.name
      interface = server.interface
    }
  }
}

output "dhcp_pools" {
  description = "DHCP pool resources created by this module."
  value = {
    for key, pool in routeros_ip_pool.this : key => {
      id   = pool.id
      name = pool.name
    }
  }
}

output "dhcp_networks" {
  description = "DHCP server network resources created by this module."
  value = {
    for key, network in routeros_ip_dhcp_server_network.this : key => {
      id      = network.id
      address = network.address
    }
  }
}

output "dhcp_leases" {
  description = "DHCP lease resources created by this module."
  value = {
    for key, lease in routeros_ip_dhcp_server_lease.this : key => {
      id          = lease.id
      address     = lease.address
      mac_address = lease.mac_address
    }
  }
}
