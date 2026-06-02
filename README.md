# <img src=".gitlab/opentofu.png" alt="opentofu" height="30"/> routeros-interfaces

Moduł opentofu do zarządzania interfejsami routerów ROS.

> [!WARNING]
> Moduł jest obecnie udostępniany jako wersja alpha. Interfejs wejściowy może zmienić się przed wydaniem stabilnym.

## Obsługiwane zasoby

- fizyczne interfejsy ethernet,
- bridge i członkostwo portów w bridge,
- tabela VLAN bridge,
- logiczne interfejsy VLAN,
- adresy IPv4 przypisane bezpośrednio w konfiguracji ethernetu, bridge lub VLAN-u.

Referencje interfejsów rozwiązują najpierw klucze z konfiguracji modułu, a następnie literalne nazwy istniejących interfejsów RouterOS. Pozwala to stopniowo obejmować istniejącą konfigurację zarządzaniem OpenTofu.

## Przykład

```hcl
module "interfaces" {
  source = "git::https://gitlab.com/dev.rachuna/artifacts/opentofu/routeros-interfaces.git?ref=v0.1.0-alpha.1"

  bridges = {
    lan = {
      name           = "bridge-lan"
      vlan_filtering = true

      ip_addresses = {
        primary = {
          address = "192.168.1.1/24"
        }
      }
    }
  }
}
```

Pełniejszy wariant z portem access, trunkiem i logicznym VLAN-em znajduje się w katalogu [`examples/vlan-aware-bridge`](examples/vlan-aware-bridge).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.12.0 |
| <a name="requirement_routeros"></a> [routeros](#requirement\_routeros) | 1.99.1 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_routeros"></a> [routeros](#provider\_routeros) | 1.99.1 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [routeros_interface_bridge.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/interface_bridge) | resource |
| [routeros_interface_bridge_port.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/interface_bridge_port) | resource |
| [routeros_interface_bridge_vlan.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/interface_bridge_vlan) | resource |
| [routeros_interface_ethernet.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/interface_ethernet) | resource |
| [routeros_interface_vlan.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/interface_vlan) | resource |
| [routeros_ip_address.this](https://registry.terraform.io/providers/terraform-routeros/routeros/1.99.1/docs/resources/ip_address) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bridges"></a> [bridges](#input\_bridges) | Bridge interfaces managed by the module. The map key is a stable local identifier. | <pre>map(object({<br/>    name           = string<br/>    comment        = optional(string)<br/>    disabled       = optional(bool)<br/>    mtu            = optional(number)<br/>    protocol_mode  = optional(string)<br/>    vlan_filtering = optional(bool)<br/>    bridge_ports = optional(map(object({<br/>      interface         = string<br/>      pvid              = optional(number)<br/>      comment           = optional(string)<br/>      disabled          = optional(bool)<br/>      frame_types       = optional(string)<br/>      ingress_filtering = optional(bool)<br/>      hw                = optional(bool)<br/>      edge              = optional(string)<br/>      bpdu_guard        = optional(bool)<br/>    })), {})<br/>    bridge_vlans = optional(map(object({<br/>      vlan_ids = set(string)<br/>      tagged   = optional(set(string), [])<br/>      untagged = optional(set(string), [])<br/>      comment  = optional(string)<br/>      disabled = optional(bool)<br/>    })), {})<br/>    ip_addresses = optional(map(object({<br/>      address  = string<br/>      network  = optional(string)<br/>      comment  = optional(string)<br/>      disabled = optional(bool)<br/>      vrf      = optional(string)<br/>    })), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_ethernet_interfaces"></a> [ethernet\_interfaces](#input\_ethernet\_interfaces) | Physical ethernet interfaces managed by the module. The map key is a stable local identifier. | <pre>map(object({<br/>    factory_name     = string<br/>    name             = string<br/>    comment          = optional(string)<br/>    disabled         = optional(bool)<br/>    mtu              = optional(number)<br/>    arp              = optional(string)<br/>    auto_negotiation = optional(bool)<br/>    ip_addresses = optional(map(object({<br/>      address  = string<br/>      network  = optional(string)<br/>      comment  = optional(string)<br/>      disabled = optional(bool)<br/>      vrf      = optional(string)<br/>    })), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_vlan_interfaces"></a> [vlan\_interfaces](#input\_vlan\_interfaces) | Logical VLAN interfaces managed by the module. Parent interface references resolve module keys first and otherwise remain literal RouterOS names. | <pre>map(object({<br/>    name            = string<br/>    interface       = string<br/>    vlan_id         = number<br/>    disabled        = optional(bool)<br/>    arp             = optional(string)<br/>    mtu             = optional(string)<br/>    use_service_tag = optional(bool)<br/>    mvrp            = optional(bool)<br/>    ip_addresses = optional(map(object({<br/>      address  = string<br/>      network  = optional(string)<br/>      comment  = optional(string)<br/>      disabled = optional(bool)<br/>      vrf      = optional(string)<br/>    })), {})<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_interface_names"></a> [interface\_names](#output\_interface\_names) | Resolved RouterOS names of interfaces managed by this module. |
| <a name="output_ip_addresses"></a> [ip\_addresses](#output\_ip\_addresses) | IPv4 address resources created by this module. |
<!-- END_TF_DOCS -->

---

::include{file=.gitlab/footer.md}
