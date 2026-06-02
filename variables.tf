variable "ethernet_interfaces" {
  description = "Physical ethernet interfaces managed by the module. The map key is a stable local identifier."
  type = map(object({
    factory_name     = string
    name             = string
    comment          = optional(string)
    disabled         = optional(bool)
    mtu              = optional(number)
    arp              = optional(string)
    auto_negotiation = optional(bool)
    ip_addresses = optional(map(object({
      address  = string
      network  = optional(string)
      comment  = optional(string)
      disabled = optional(bool)
      vrf      = optional(string)
    })), {})
  }))
  default = {}

  validation {
    condition     = length(distinct([for interface in values(var.ethernet_interfaces) : interface.factory_name])) == length(var.ethernet_interfaces)
    error_message = "Each ethernet interface must use a unique factory_name."
  }
}

variable "bridges" {
  description = "Bridge interfaces managed by the module. The map key is a stable local identifier."
  type = map(object({
    name           = string
    comment        = optional(string)
    disabled       = optional(bool)
    mtu            = optional(number)
    protocol_mode  = optional(string)
    vlan_filtering = optional(bool)
    bridge_ports = optional(map(object({
      interface         = string
      pvid              = optional(number)
      comment           = optional(string)
      disabled          = optional(bool)
      frame_types       = optional(string)
      ingress_filtering = optional(bool)
      hw                = optional(bool)
      edge              = optional(string)
      bpdu_guard        = optional(bool)
    })), {})
    bridge_vlans = optional(map(object({
      vlan_ids = set(string)
      tagged   = optional(set(string), [])
      untagged = optional(set(string), [])
      comment  = optional(string)
      disabled = optional(bool)
    })), {})
    ip_addresses = optional(map(object({
      address  = string
      network  = optional(string)
      comment  = optional(string)
      disabled = optional(bool)
      vrf      = optional(string)
    })), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for bridge in values(var.bridges) : alltrue([
        for port in values(bridge.bridge_ports) :
        port.pvid == null || (port.pvid >= 1 && port.pvid <= 4094)
      ])
    ])
    error_message = "Bridge port PVID values must be between 1 and 4094."
  }
}

variable "vlan_interfaces" {
  description = "Logical VLAN interfaces managed by the module. Parent interface references resolve module keys first and otherwise remain literal RouterOS names."
  type = map(object({
    name            = string
    interface       = string
    vlan_id         = number
    disabled        = optional(bool)
    arp             = optional(string)
    mtu             = optional(string)
    use_service_tag = optional(bool)
    mvrp            = optional(bool)
    ip_addresses = optional(map(object({
      address  = string
      network  = optional(string)
      comment  = optional(string)
      disabled = optional(bool)
      vrf      = optional(string)
    })), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for interface in values(var.vlan_interfaces) :
      interface.vlan_id >= 1 && interface.vlan_id <= 4094
    ])
    error_message = "VLAN interface IDs must be between 1 and 4094."
  }
}
