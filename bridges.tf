resource "routeros_interface_bridge" "this" {
  for_each = var.bridges

  name           = each.value.name
  comment        = each.value.comment
  disabled       = each.value.disabled
  mtu            = each.value.mtu
  protocol_mode  = each.value.protocol_mode
  vlan_filtering = each.value.vlan_filtering
  dhcp_snooping  = each.value.dhcp_snooping
  igmp_snooping  = each.value.igmp_snooping
}
