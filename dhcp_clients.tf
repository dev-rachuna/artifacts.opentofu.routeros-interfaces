resource "routeros_ip_dhcp_client" "this" {
  for_each = local.dhcp_clients

  interface              = each.value.interface
  add_default_route      = each.value.add_default_route
  default_route_distance = each.value.default_route_distance
  use_peer_dns           = each.value.use_peer_dns
  use_peer_ntp           = each.value.use_peer_ntp
  comment                = each.value.comment
  disabled               = each.value.disabled
  script                 = each.value.script
}
