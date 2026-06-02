locals {
  ethernet_interface_names = {
    for key, interface in routeros_interface_ethernet.this : key => interface.name
  }

  bridge_interface_names = {
    for key, interface in routeros_interface_bridge.this : key => interface.name
  }

  vlan_parent_interface_names = merge(
    local.ethernet_interface_names,
    local.bridge_interface_names,
  )

  vlan_interface_names = {
    for key, interface in routeros_interface_vlan.this : key => interface.name
  }

  interface_names = merge(
    local.ethernet_interface_names,
    local.bridge_interface_names,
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
}
