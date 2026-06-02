terraform {
  required_providers {
    routeros = {
      source  = "terraform-routeros/routeros"
      version = "1.99.1"
    }
  }
}

module "interfaces" {
  source = "../.."

  ethernet_interfaces = {
    trunk = {
      factory_name = "ether1"
      name         = "trunk"
      comment      = "Tagged uplink"
    }

    workstation = {
      factory_name = "ether2"
      name         = "workstation"
      comment      = "Access port for VLAN 20"
    }
  }

  bridges = {
    lan = {
      name           = "bridge-lan"
      vlan_filtering = true

      bridge_ports = {
        trunk = {
          interface         = "trunk"
          frame_types       = "admit-only-vlan-tagged"
          ingress_filtering = true
        }

        workstation = {
          interface         = "workstation"
          pvid              = 20
          frame_types       = "admit-only-untagged-and-priority-tagged"
          ingress_filtering = true
        }
      }

      bridge_vlans = {
        users = {
          vlan_ids = ["20"]
          tagged   = ["lan", "trunk"]
          untagged = ["workstation"]
        }
      }

      ip_addresses = {
        primary = {
          address = "192.168.1.1/24"
          comment = "Native LAN gateway"
        }
      }
    }
  }

  vlan_interfaces = {
    users = {
      name      = "vlan-users"
      interface = "lan"
      vlan_id   = 20

      ip_addresses = {
        gateway = {
          address = "192.168.20.1/24"
        }
      }
    }
  }
}
