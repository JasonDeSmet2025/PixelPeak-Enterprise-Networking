# Resourcebudget

**Inventarisdatum:** 11 december 2026

## Projectlimieten

| Resource | Projectlimiet |
|---|---:|
| vCPU | 5 |
| RAM | 15 GiB |
| Opslag | 75 GiB |

## Toegewezen resources

| VM | vCPU | RAM | Virtuele schijf |
|---|---:|---:|---:|
| edge01 | 1 | 1,5 GiB | 10 GiB |
| media01 | 2 | 5,5 GiB | 28 GiB |
| game01 | 2 | 3,5 GiB | 12 GiB |
| **Totaal** | **5** | **10,5 GiB** | **50 GiB** |

## Budgetcontrole

| Resource | Toegewezen | Limiet | Toewijzing |
|---|---:|---:|---:|
| vCPU | 5 | 5 | 100% |
| RAM | 10,5 GiB | 15 GiB | 70% |
| Opslag | 50 GiB | 75 GiB | 66,7% |

## Analyse

- **CPU:** alle beschikbare vCPU's zijn toegewezen. Er is geen ruimte voor extra toegewezen vCPU's binnen het huidige budget.
- **RAM:** er is nog 4,5 GiB ruimte binnen de projectlimiet.
- **Opslag:** er is nog 25 GiB ruimte binnen de projectlimiet.

De percentages geven de verhouding tussen toegewezen VM-resources en de projectlimieten weer. Ze zijn geen meting van het actuele CPU-, RAM- of schijfgebruik.

## Verificatie

De inventaris is gecontroleerd met:

- `pvesh get /cluster/resources --type vm --output-format json`
- `qm config 101`
- `qm config 102`
- `qm config 103`

Zie ook [de VM-inventaris](../../proxmox/vm-inventory.md).
