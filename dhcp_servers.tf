resource "routeros_ip_dhcp_server" "this" {
  for_each = local.dhcp_servers

  depends_on = [routeros_ip_pool.this]

  name                      = each.value.name
  interface                 = each.value.interface
  address_pool              = each.value.address_pool
  lease_time                = each.value.lease_time
  add_arp                   = each.value.add_arp
  always_broadcast          = each.value.always_broadcast
  authoritative             = each.value.authoritative
  bootp_support             = each.value.bootp_support
  delay_threshold           = each.value.delay_threshold
  insert_queue_before       = each.value.insert_queue_before
  relay                     = each.value.relay
  use_framed_as_classless   = each.value.use_framed_as_classless
  use_radius                = each.value.use_radius
  comment                   = each.value.comment
  disabled                  = each.value.disabled
  dynamic_lease_identifiers = each.value.dynamic_lease_identifiers
}
