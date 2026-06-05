resource "routeros_interface_ethernet" "this" {
  for_each = var.ethernet_interfaces

  factory_name     = each.value.factory_name
  name             = each.value.name
  comment          = each.value.comment
  disabled         = each.value.disabled
  mtu              = each.value.mtu
  arp              = each.value.arp
  auto_negotiation = each.value.auto_negotiation
  poe_out          = each.value.poe_out
}
