resource "routeros_interface_bridge_port" "this" {
  for_each = local.bridge_ports

  bridge            = lookup(local.bridge_interface_names, each.value.bridge, each.value.bridge)
  interface         = lookup(local.interface_names, each.value.interface, each.value.interface)
  pvid              = each.value.pvid
  comment           = each.value.comment
  disabled          = each.value.disabled
  frame_types       = each.value.frame_types
  ingress_filtering = each.value.ingress_filtering
  hw                = each.value.hw
  edge              = each.value.edge
  bpdu_guard        = each.value.bpdu_guard
  trusted           = each.value.trusted
  multicast_router  = each.value.multicast_router
}
