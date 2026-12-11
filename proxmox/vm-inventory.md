# Proxmox VM-inventaris

**Proxmox-node:** `EnterpriseNetworking`
**Inventarisdatum:** 11 december 2026
**Bronnen:** `pvesh get /cluster/resources --type vm --output-format json` en `qm config`.

| VM | VMID | Status | vCPU | RAM | Virtuele schijf |
|---|---:|---|---:|---:|---:|
| edge01 | 101 | Running | 1 | 1536 MiB (1,5 GiB) | 10 GiB |
| media01 | 102 | Running | 2 | 5632 MiB (5,5 GiB) | 28 GiB |
| game01 | 103 | Running | 2 | 3584 MiB (3,5 GiB) | 12 GiB |
| **Totaal** | | | **5** | **10,5 GiB** | **50 GiB** |

## VM-configuratie

Alle drie de VM's gebruiken één socket en hebben `ostype: l26`.

| VM | Sockets | Cores | Geheugen (MiB) | Boot order |
|---|---:|---:|---:|---|
| edge01 | 1 | 1 | 1536 | scsi0 |
| media01 | 1 | 2 | 5632 | scsi0;ide2;net0 |
| game01 | 1 | 2 | 3584 | scsi0;ide2;net0 |

## Opmerkingen

- Alle drie de VM's waren actief tijdens de inventarisatie.
- De schijfgroottes zijn gebaseerd op `maxdisk` uit de Proxmox-clusterinventaris.
- De netwerkinterfaces, bridges en opslagbackends moeten nog afzonderlijk worden gecontroleerd.
- Deze inventaris beschrijft de toegewezen configuratie, niet het actuele verbruik.
