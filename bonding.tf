resource "routeros_interface_bonding" "this" {
  for_each = var.bonding_interfaces

  name = each.value.name
  slaves = [
    for slave in each.value.slaves :
    lookup(local.ethernet_interface_names, slave, slave)
  ]

  mode                 = each.value.mode
  comment              = each.value.comment
  disabled             = each.value.disabled
  mtu                  = each.value.mtu
  arp                  = each.value.arp
  lacp_rate            = each.value.lacp_rate
  transmit_hash_policy = each.value.transmit_hash_policy
  min_links            = each.value.min_links
  primary              = each.value.primary == null ? null : lookup(local.ethernet_interface_names, each.value.primary, each.value.primary)
  link_monitoring      = each.value.link_monitoring
  mii_interval         = each.value.mii_interval
  up_delay             = each.value.up_delay
  down_delay           = each.value.down_delay
}
