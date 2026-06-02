resource "routeros_ip_address" "this" {
  for_each = local.ip_addresses

  interface = each.value.interface
  address   = each.value.address
  network   = each.value.network
  comment   = each.value.comment
  disabled  = each.value.disabled
  vrf       = each.value.vrf
}
