variable "ethernet_interfaces" {
  description = "Physical ethernet interfaces managed by the module. The map key is a stable local identifier."
  type = map(object({
    factory_name     = string
    name             = string
    comment          = optional(string)
    disabled         = optional(bool)
    mtu              = optional(number)
    arp              = optional(string)
    poe_out          = optional(string)
    auto_negotiation = optional(bool)
    ip_addresses = optional(map(object({
      address  = string
      network  = optional(string)
      comment  = optional(string)
      disabled = optional(bool)
      vrf      = optional(string)
    })), {})
    dhcp_client = optional(object({
      add_default_route      = optional(string)
      default_route_distance = optional(number)
      use_peer_dns           = optional(bool)
      use_peer_ntp           = optional(bool)
      comment                = optional(string)
      disabled               = optional(bool)
      script                 = optional(string)
    }))
    dhcp_server = optional(map(object({
      name                      = optional(string)
      address_pool              = optional(string)
      lease_time                = optional(string)
      add_arp                   = optional(bool)
      always_broadcast          = optional(bool)
      authoritative             = optional(string)
      bootp_support             = optional(string)
      delay_threshold           = optional(string)
      insert_queue_before       = optional(string)
      relay                     = optional(string)
      use_framed_as_classless   = optional(bool)
      use_radius                = optional(string)
      comment                   = optional(string)
      disabled                  = optional(bool)
      dynamic_lease_identifiers = optional(string)
      dhcp_pools = optional(map(object({
        name      = optional(string)
        ranges    = list(string)
        next_pool = optional(string)
        comment   = optional(string)
      })), {})
      dhcp_networks = optional(map(object({
        address         = string
        gateway         = optional(string)
        netmask         = optional(number)
        dns_server      = optional(list(string))
        wins_server     = optional(list(string))
        domain          = optional(string)
        ntp_server      = optional(list(string))
        caps_manager    = optional(list(string))
        dhcp_option     = optional(list(string))
        dhcp_option_set = optional(string)
        comment         = optional(string)
      })), {})
      dhcp_leases = optional(map(object({
        address                = string
        mac_address            = string
        server                 = optional(string)
        client_id              = optional(string)
        address_lists          = optional(string)
        allow_dual_stack_queue = optional(bool)
        always_broadcast       = optional(bool)
        dhcp_option            = optional(string)
        dhcp_option_set        = optional(string)
        disabled               = optional(bool)
        lease_time             = optional(string)
        rate_limit             = optional(string)
        use_src_mac            = optional(bool)
        comment                = optional(string)
      })), {})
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
    dhcp_snooping  = optional(bool)
    igmp_snooping  = optional(bool)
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
      trusted           = optional(bool)
      multicast_router  = optional(string)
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
    dhcp_client = optional(object({
      add_default_route      = optional(string)
      default_route_distance = optional(number)
      use_peer_dns           = optional(bool)
      use_peer_ntp           = optional(bool)
      comment                = optional(string)
      disabled               = optional(bool)
      script                 = optional(string)
    }))
    dhcp_server = optional(map(object({
      name                      = optional(string)
      address_pool              = optional(string)
      lease_time                = optional(string)
      add_arp                   = optional(bool)
      always_broadcast          = optional(bool)
      authoritative             = optional(string)
      bootp_support             = optional(string)
      delay_threshold           = optional(string)
      insert_queue_before       = optional(string)
      relay                     = optional(string)
      use_framed_as_classless   = optional(bool)
      use_radius                = optional(string)
      comment                   = optional(string)
      disabled                  = optional(bool)
      dynamic_lease_identifiers = optional(string)
      dhcp_pools = optional(map(object({
        name      = optional(string)
        ranges    = list(string)
        next_pool = optional(string)
        comment   = optional(string)
      })), {})
      dhcp_networks = optional(map(object({
        address         = string
        gateway         = optional(string)
        netmask         = optional(number)
        dns_server      = optional(list(string))
        wins_server     = optional(list(string))
        domain          = optional(string)
        ntp_server      = optional(list(string))
        caps_manager    = optional(list(string))
        dhcp_option     = optional(list(string))
        dhcp_option_set = optional(string)
        comment         = optional(string)
      })), {})
      dhcp_leases = optional(map(object({
        address                = string
        mac_address            = string
        server                 = optional(string)
        client_id              = optional(string)
        address_lists          = optional(string)
        allow_dual_stack_queue = optional(bool)
        always_broadcast       = optional(bool)
        dhcp_option            = optional(string)
        dhcp_option_set        = optional(string)
        disabled               = optional(bool)
        lease_time             = optional(string)
        rate_limit             = optional(string)
        use_src_mac            = optional(bool)
        comment                = optional(string)
      })), {})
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

variable "bonding_interfaces" {
  description = "Bonding interfaces managed by the module. Slave references resolve ethernet interface keys first and otherwise remain literal RouterOS names."
  type = map(object({
    name                 = string
    slaves               = set(string)
    mode                 = optional(string)
    comment              = optional(string)
    disabled             = optional(bool)
    mtu                  = optional(number)
    arp                  = optional(string)
    lacp_rate            = optional(string)
    transmit_hash_policy = optional(string)
    min_links            = optional(number)
    primary              = optional(string)
    link_monitoring      = optional(string)
    mii_interval         = optional(string)
    up_delay             = optional(string)
    down_delay           = optional(string)
    ip_addresses = optional(map(object({
      address  = string
      network  = optional(string)
      comment  = optional(string)
      disabled = optional(bool)
      vrf      = optional(string)
    })), {})
    dhcp_client = optional(object({
      add_default_route      = optional(string)
      default_route_distance = optional(number)
      use_peer_dns           = optional(bool)
      use_peer_ntp           = optional(bool)
      comment                = optional(string)
      disabled               = optional(bool)
      script                 = optional(string)
    }))
    dhcp_server = optional(map(object({
      name                      = optional(string)
      address_pool              = optional(string)
      lease_time                = optional(string)
      add_arp                   = optional(bool)
      always_broadcast          = optional(bool)
      authoritative             = optional(string)
      bootp_support             = optional(string)
      delay_threshold           = optional(string)
      insert_queue_before       = optional(string)
      relay                     = optional(string)
      use_framed_as_classless   = optional(bool)
      use_radius                = optional(string)
      comment                   = optional(string)
      disabled                  = optional(bool)
      dynamic_lease_identifiers = optional(string)
      dhcp_pools = optional(map(object({
        name      = optional(string)
        ranges    = list(string)
        next_pool = optional(string)
        comment   = optional(string)
      })), {})
      dhcp_networks = optional(map(object({
        address         = string
        gateway         = optional(string)
        netmask         = optional(number)
        dns_server      = optional(list(string))
        wins_server     = optional(list(string))
        domain          = optional(string)
        ntp_server      = optional(list(string))
        caps_manager    = optional(list(string))
        dhcp_option     = optional(list(string))
        dhcp_option_set = optional(string)
        comment         = optional(string)
      })), {})
      dhcp_leases = optional(map(object({
        address                = string
        mac_address            = string
        server                 = optional(string)
        client_id              = optional(string)
        address_lists          = optional(string)
        allow_dual_stack_queue = optional(bool)
        always_broadcast       = optional(bool)
        dhcp_option            = optional(string)
        dhcp_option_set        = optional(string)
        disabled               = optional(bool)
        lease_time             = optional(string)
        rate_limit             = optional(string)
        use_src_mac            = optional(bool)
        comment                = optional(string)
      })), {})
    })), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for interface in values(var.bonding_interfaces) :
      length(interface.slaves) >= 2
    ])
    error_message = "Each bonding interface must define at least two slaves."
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
    dhcp_client = optional(object({
      add_default_route      = optional(string)
      default_route_distance = optional(number)
      use_peer_dns           = optional(bool)
      use_peer_ntp           = optional(bool)
      comment                = optional(string)
      disabled               = optional(bool)
      script                 = optional(string)
    }))
    dhcp_server = optional(map(object({
      name                      = optional(string)
      address_pool              = optional(string)
      lease_time                = optional(string)
      add_arp                   = optional(bool)
      always_broadcast          = optional(bool)
      authoritative             = optional(string)
      bootp_support             = optional(string)
      delay_threshold           = optional(string)
      insert_queue_before       = optional(string)
      relay                     = optional(string)
      use_framed_as_classless   = optional(bool)
      use_radius                = optional(string)
      comment                   = optional(string)
      disabled                  = optional(bool)
      dynamic_lease_identifiers = optional(string)
      dhcp_pools = optional(map(object({
        name      = optional(string)
        ranges    = list(string)
        next_pool = optional(string)
        comment   = optional(string)
      })), {})
      dhcp_networks = optional(map(object({
        address         = string
        gateway         = optional(string)
        netmask         = optional(number)
        dns_server      = optional(list(string))
        wins_server     = optional(list(string))
        domain          = optional(string)
        ntp_server      = optional(list(string))
        caps_manager    = optional(list(string))
        dhcp_option     = optional(list(string))
        dhcp_option_set = optional(string)
        comment         = optional(string)
      })), {})
      dhcp_leases = optional(map(object({
        address                = string
        mac_address            = string
        server                 = optional(string)
        client_id              = optional(string)
        address_lists          = optional(string)
        allow_dual_stack_queue = optional(bool)
        always_broadcast       = optional(bool)
        dhcp_option            = optional(string)
        dhcp_option_set        = optional(string)
        disabled               = optional(bool)
        lease_time             = optional(string)
        rate_limit             = optional(string)
        use_src_mac            = optional(bool)
        comment                = optional(string)
      })), {})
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
