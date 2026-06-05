resource "routeros_ip_dhcp_server_lease" "this" {
  for_each = local.dhcp_leases

  address                = each.value.address
  mac_address            = each.value.mac_address
  server                 = each.value.server
  client_id              = each.value.client_id
  address_lists          = each.value.address_lists
  allow_dual_stack_queue = each.value.allow_dual_stack_queue
  always_broadcast       = each.value.always_broadcast
  dhcp_option            = each.value.dhcp_option
  dhcp_option_set        = each.value.dhcp_option_set
  disabled               = each.value.disabled
  lease_time             = each.value.lease_time
  rate_limit             = each.value.rate_limit
  use_src_mac            = each.value.use_src_mac
  comment                = each.value.comment
}
