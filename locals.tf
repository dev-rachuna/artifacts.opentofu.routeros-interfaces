locals {
  ethernet_interface_names = {
    for key, interface in routeros_interface_ethernet.this : key => interface.name
  }

  bridge_interface_names = {
    for key, interface in routeros_interface_bridge.this : key => interface.name
  }

  bonding_interface_names = {
    for key, interface in routeros_interface_bonding.this : key => interface.name
  }

  vlan_parent_interface_names = merge(
    local.ethernet_interface_names,
    local.bridge_interface_names,
    local.bonding_interface_names,
  )

  vlan_interface_names = {
    for key, interface in routeros_interface_vlan.this : key => interface.name
  }

  interface_names = merge(
    local.ethernet_interface_names,
    local.bridge_interface_names,
    local.bonding_interface_names,
    local.vlan_interface_names,
  )

  bridge_ports = merge(concat(
    [{}],
    [
      for bridge_key, bridge in var.bridges : {
        for port_key, port in bridge.bridge_ports :
        "${bridge_key}.${port_key}" => merge(port, {
          bridge = bridge_key
        })
      }
    ],
  )...)

  bridge_vlans = merge(concat(
    [{}],
    [
      for bridge_key, bridge in var.bridges : {
        for vlan_key, vlan in bridge.bridge_vlans :
        "${bridge_key}.${vlan_key}" => merge(vlan, {
          bridge = bridge_key
        })
      }
    ],
  )...)

  ip_addresses = merge(concat(
    [{}],
    [
      for interface_key, interface in routeros_interface_ethernet.this : {
        for address_key, address in var.ethernet_interfaces[interface_key].ip_addresses :
        "ethernet.${interface_key}.${address_key}" => merge(address, {
          interface = interface.name
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_bonding.this : {
        for address_key, address in var.bonding_interfaces[interface_key].ip_addresses :
        "bonding.${interface_key}.${address_key}" => merge(address, {
          interface = interface.name
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_bridge.this : {
        for address_key, address in var.bridges[interface_key].ip_addresses :
        "bridge.${interface_key}.${address_key}" => merge(address, {
          interface = interface.name
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_vlan.this : {
        for address_key, address in var.vlan_interfaces[interface_key].ip_addresses :
        "vlan.${interface_key}.${address_key}" => merge(address, {
          interface = interface.name
        })
      }
    ],
  )...)

  dhcp_clients = merge(concat(
    [{}],
    [
      for interface_key, interface in routeros_interface_ethernet.this : {
        ("ethernet.${interface_key}") = merge(var.ethernet_interfaces[interface_key].dhcp_client, {
          interface = interface.name
        })
      } if var.ethernet_interfaces[interface_key].dhcp_client != null
    ],
    [
      for interface_key, interface in routeros_interface_bonding.this : {
        ("bonding.${interface_key}") = merge(var.bonding_interfaces[interface_key].dhcp_client, {
          interface = interface.name
        })
      } if var.bonding_interfaces[interface_key].dhcp_client != null
    ],
    [
      for interface_key, interface in routeros_interface_bridge.this : {
        ("bridge.${interface_key}") = merge(var.bridges[interface_key].dhcp_client, {
          interface = interface.name
        })
      } if var.bridges[interface_key].dhcp_client != null
    ],
    [
      for interface_key, interface in routeros_interface_vlan.this : {
        ("vlan.${interface_key}") = merge(var.vlan_interfaces[interface_key].dhcp_client, {
          interface = interface.name
        })
      } if var.vlan_interfaces[interface_key].dhcp_client != null
    ],
  )...)

  dhcp_pool_raw = merge(concat(
    [{}],
    [
      for interface_key, interface in var.ethernet_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for pool_key, pool in server.dhcp_pools :
          "ethernet.${interface_key}.${server_key}.${pool_key}" => merge(pool, {
            name = coalesce(pool.name, "pool-ethernet-${interface_key}-${server_key}-${pool_key}")
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bonding_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for pool_key, pool in server.dhcp_pools :
          "bonding.${interface_key}.${server_key}.${pool_key}" => merge(pool, {
            name = coalesce(pool.name, "pool-bonding-${interface_key}-${server_key}-${pool_key}")
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bridges : merge([
        for server_key, server in interface.dhcp_server : {
          for pool_key, pool in server.dhcp_pools :
          "bridge.${interface_key}.${server_key}.${pool_key}" => merge(pool, {
            name = coalesce(pool.name, "pool-bridge-${interface_key}-${server_key}-${pool_key}")
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.vlan_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for pool_key, pool in server.dhcp_pools :
          "vlan.${interface_key}.${server_key}.${pool_key}" => merge(pool, {
            name = coalesce(pool.name, "pool-vlan-${interface_key}-${server_key}-${pool_key}")
          })
        }
      ]...)
    ],
  )...)

  dhcp_pool_names = {
    for key, pool in local.dhcp_pool_raw : key => pool.name
  }

  dhcp_pools = {
    for key, pool in local.dhcp_pool_raw : key => merge(pool, {
      next_pool = (
        pool.next_pool == null
        ? null
        : lookup(local.dhcp_pool_names, "${join(".", slice(split(".", key), 0, 3))}.${pool.next_pool}", lookup(local.dhcp_pool_names, pool.next_pool, pool.next_pool))
      )
    })
  }

  dhcp_servers = merge(concat(
    [{}],
    [
      for interface_key, interface in routeros_interface_ethernet.this : {
        for server_key, server in var.ethernet_interfaces[interface_key].dhcp_server :
        "ethernet.${interface_key}.${server_key}" => merge(server, {
          address_pool = (
            server.address_pool != null
            ? lookup(local.dhcp_pool_names, "ethernet.${interface_key}.${server_key}.${server.address_pool}", lookup(local.dhcp_pool_names, server.address_pool, server.address_pool))
            : length(server.dhcp_pools) == 1
            ? local.dhcp_pool_names["ethernet.${interface_key}.${server_key}.${keys(server.dhcp_pools)[0]}"]
            : null
          )
          interface = interface.name
          name      = coalesce(server.name, "dhcp-${interface.name}-${server_key}")
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_bonding.this : {
        for server_key, server in var.bonding_interfaces[interface_key].dhcp_server :
        "bonding.${interface_key}.${server_key}" => merge(server, {
          address_pool = (
            server.address_pool != null
            ? lookup(local.dhcp_pool_names, "bonding.${interface_key}.${server_key}.${server.address_pool}", lookup(local.dhcp_pool_names, server.address_pool, server.address_pool))
            : length(server.dhcp_pools) == 1
            ? local.dhcp_pool_names["bonding.${interface_key}.${server_key}.${keys(server.dhcp_pools)[0]}"]
            : null
          )
          interface = interface.name
          name      = coalesce(server.name, "dhcp-${interface.name}-${server_key}")
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_bridge.this : {
        for server_key, server in var.bridges[interface_key].dhcp_server :
        "bridge.${interface_key}.${server_key}" => merge(server, {
          address_pool = (
            server.address_pool != null
            ? lookup(local.dhcp_pool_names, "bridge.${interface_key}.${server_key}.${server.address_pool}", lookup(local.dhcp_pool_names, server.address_pool, server.address_pool))
            : length(server.dhcp_pools) == 1
            ? local.dhcp_pool_names["bridge.${interface_key}.${server_key}.${keys(server.dhcp_pools)[0]}"]
            : null
          )
          interface = interface.name
          name      = coalesce(server.name, "dhcp-${interface.name}-${server_key}")
        })
      }
    ],
    [
      for interface_key, interface in routeros_interface_vlan.this : {
        for server_key, server in var.vlan_interfaces[interface_key].dhcp_server :
        "vlan.${interface_key}.${server_key}" => merge(server, {
          address_pool = (
            server.address_pool != null
            ? lookup(local.dhcp_pool_names, "vlan.${interface_key}.${server_key}.${server.address_pool}", lookup(local.dhcp_pool_names, server.address_pool, server.address_pool))
            : length(server.dhcp_pools) == 1
            ? local.dhcp_pool_names["vlan.${interface_key}.${server_key}.${keys(server.dhcp_pools)[0]}"]
            : null
          )
          interface = interface.name
          name      = coalesce(server.name, "dhcp-${interface.name}-${server_key}")
        })
      }
    ],
  )...)

  dhcp_server_names = {
    for key, server in routeros_ip_dhcp_server.this : key => server.name
  }

  dhcp_networks = merge(concat(
    [{}],
    [
      for interface_key, interface in var.ethernet_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for network_key, network in server.dhcp_networks :
          "ethernet.${interface_key}.${server_key}.${network_key}" => network
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bonding_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for network_key, network in server.dhcp_networks :
          "bonding.${interface_key}.${server_key}.${network_key}" => network
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bridges : merge([
        for server_key, server in interface.dhcp_server : {
          for network_key, network in server.dhcp_networks :
          "bridge.${interface_key}.${server_key}.${network_key}" => network
        }
      ]...)
    ],
    [
      for interface_key, interface in var.vlan_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for network_key, network in server.dhcp_networks :
          "vlan.${interface_key}.${server_key}.${network_key}" => network
        }
      ]...)
    ],
  )...)

  dhcp_leases = merge(concat(
    [{}],
    [
      for interface_key, interface in var.ethernet_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for lease_key, lease in server.dhcp_leases :
          "ethernet.${interface_key}.${server_key}.${lease_key}" => merge(lease, {
            server = lease.server == null ? local.dhcp_server_names["ethernet.${interface_key}.${server_key}"] : lookup(local.dhcp_server_names, lease.server, lease.server)
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bonding_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for lease_key, lease in server.dhcp_leases :
          "bonding.${interface_key}.${server_key}.${lease_key}" => merge(lease, {
            server = lease.server == null ? local.dhcp_server_names["bonding.${interface_key}.${server_key}"] : lookup(local.dhcp_server_names, lease.server, lease.server)
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.bridges : merge([
        for server_key, server in interface.dhcp_server : {
          for lease_key, lease in server.dhcp_leases :
          "bridge.${interface_key}.${server_key}.${lease_key}" => merge(lease, {
            server = lease.server == null ? local.dhcp_server_names["bridge.${interface_key}.${server_key}"] : lookup(local.dhcp_server_names, lease.server, lease.server)
          })
        }
      ]...)
    ],
    [
      for interface_key, interface in var.vlan_interfaces : merge([
        for server_key, server in interface.dhcp_server : {
          for lease_key, lease in server.dhcp_leases :
          "vlan.${interface_key}.${server_key}.${lease_key}" => merge(lease, {
            server = lease.server == null ? local.dhcp_server_names["vlan.${interface_key}.${server_key}"] : lookup(local.dhcp_server_names, lease.server, lease.server)
          })
        }
      ]...)
    ],
  )...)
}
