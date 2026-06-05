resource "routeros_ip_dhcp_server_network" "this" {
  for_each = local.dhcp_networks

  address         = each.value.address
  gateway         = each.value.gateway
  netmask         = each.value.netmask
  dns_server      = each.value.dns_server
  wins_server     = each.value.wins_server
  domain          = each.value.domain
  ntp_server      = each.value.ntp_server
  caps_manager    = each.value.caps_manager
  dhcp_option     = each.value.dhcp_option
  dhcp_option_set = each.value.dhcp_option_set
  comment         = each.value.comment
}
