resource "routeros_ip_pool" "this" {
  for_each = local.dhcp_pools

  name      = each.value.name
  ranges    = each.value.ranges
  next_pool = each.value.next_pool
  comment   = each.value.comment
}
