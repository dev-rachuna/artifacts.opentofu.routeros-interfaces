resource "routeros_interface_vlan" "this" {
  for_each = var.vlan_interfaces

  name            = each.value.name
  interface       = lookup(local.vlan_parent_interface_names, each.value.interface, each.value.interface)
  vlan_id         = each.value.vlan_id
  disabled        = each.value.disabled
  arp             = each.value.arp
  mtu             = each.value.mtu
  use_service_tag = each.value.use_service_tag
  mvrp            = each.value.mvrp
}
