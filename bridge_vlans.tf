resource "routeros_interface_bridge_vlan" "this" {
  for_each = local.bridge_vlans

  bridge   = lookup(local.bridge_interface_names, each.value.bridge, each.value.bridge)
  vlan_ids = each.value.vlan_ids
  tagged = [
    for interface in each.value.tagged :
    lookup(local.interface_names, interface, interface)
  ]
  untagged = [
    for interface in each.value.untagged :
    lookup(local.interface_names, interface, interface)
  ]
  comment  = each.value.comment
  disabled = each.value.disabled
}
