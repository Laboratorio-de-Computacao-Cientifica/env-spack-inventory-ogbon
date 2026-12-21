# 01 — Identificação da sessão atual

> Coleta: **2026-12-21T19:13:40-03:00** · Nó: `login5` · Usuário: `william.vianna`
> Origem: comandos executados diretamente na sessão SSH (`date`, `whoami`, `id`, `hostname`, `uname`, `/etc/os-release`, `ip`, `lscpu`, `free`, `lsblk`, `df`, `ip route`, `ibstat`).

## 1.1 Sessão

| Item | Valor | Classificação |
|---|---|---|
| Data/hora da coleta | 2026-12-21T19:13:40-03:00 | VERIFICADO |
| Usuário | `william.vianna` (uid 9763) | VERIFICADO |
| Grupos | `william.vianna`, `projetos`, `cpa-ia` | VERIFICADO |
| Hostname | `login5` (`hostname -f` = `login5`) | VERIFICADO |
| Kernel | `4.18.0-477.27.1.el8_8.x86_64` (SMP Thu Aug 31 10:29:22 EDT 2023) | VERIFICADO |
| Arquitetura | `x86_64` | VERIFICADO |
| Distribuição | Red Hat Enterprise Linux 8.8 (Ootpa) | VERIFICADO |
| Shell | `/bin/bash` | VERIFICADO |
| `$HOME` | `/home/cimatec/william.vianna` | VERIFICADO |
| Diretório de trabalho | `/home/cimatec/william.vianna/env-spack/env-spack-inventory-ogbon` | VERIFICADO |
| Conexão SSH | `177.47.141.151:44416` → `192.168.19.5:5203` | VERIFICADO |
| Uptime do nó | 53 dias, 21 h, 07 min | VERIFICADO |
| Carga média | 83,23 / 81,08 / 72,20 (1/5/15 min) | VERIFICADO |
| Usuários logados no momento | 1 (`eliton.melo`, pts/2, de 170.82.31.148) | VERIFICADO |

## 1.2 Tipo de nó

| Item | Valor | Classificação |
|---|---|---|
| Papel | **Nó de login** (`login5`, um dos 8 nós `login1`–`login8` cadastrados no Slurm) | VERIFICADO |
| Evidência | Hostname `login5` presente em `scontrol show node`; nó não pertence a nenhuma partição (`Partitions=` vazio); contém 3 GPUs Tesla V100-PCIE-32GB | VERIFICADO |
| Estado no Slurm | `DOWN+NOT_RESPONDING`, `Reason=Not responding [slurm@2026-04-09T16:35:28]` | VERIFICADO |

> **Observação:** o Slurm registra os 8 nós de login como `DOWN+NOT_RESPONDING`. A sessão SSH está ativa em `login5`; o estado `DOWN` reflete apenas que esses nós não executam `slurmd`/não são alvo de jobs, não indisponibilidade do acesso SSH.

## 1.3 Recursos do nó de login (verificados)

### Processador

| Item | Valor |
|---|---|
| Modelo | Intel(R) Xeon(R) Gold 6240 CPU @ 2.60 GHz |
| Arquitetura | x86_64, little-endian |
| Sockets | 2 |
| Núcleos por socket | 18 |
| Threads por núcleo | 2 (Hyper-Threading **ativo**) |
| CPUs lógicas | 72 |
| Frequência | 2.952 MHz atual · 1.000–3.900 MHz |
| NUMA | 2 nós (`0-17,36-53` e `18-35,54-71`) |
| Cache | L1d/L1i 32 KiB · L2 1024 KiB · L3 25.344 KiB |
| Instruções | AVX-512 (F/DQ/CD/BW/VL/VNNI), AVX2, FMA, AES, SHA |

### Memória e NUMA

| Item | Valor |
|---|---|
| Memória total | 376 GiB |
| Em uso no momento | 213 GiB |
| Disponível | 156 GiB |
| Swap | 0 B (desabilitado) |
| NUMA node 0 / node 1 | 191.555 MB / 193.526 MB |

### Rede

| Interface | Estado | Endereço | Observação |
|---|---|---|---|
| `enp1s0f0` | UP | 10.12.2.5/16 | Ethernet |
| `ib0` | UP | 10.20.2.5/16 | InfiniBand (IPoIB) |
| `bond0` | UP | 192.168.19.5/24 | LACP (`ens1f0np0` + `ens1f1np1`) |
| `ens1f0np0`, `ens1f1np1` | UP | — | Escravas do `bond0` |
| `enp1s0f1` | DOWN | — | — |
| `virbr0` | DOWN | 192.168.122.1/24 | Bridge libvirt |

`ibstat`: CA `mlx5_2` (MT4115), porta 1 **Active / LinkUp**, **rate 100** (100 Gb/s), link layer **InfiniBand**. CA `mlx5_bond_0` (MT4117).

### Armazenamento montado no login

| Montagem | Tipo | Tamanho | Usado | Uso% | Origem |
|---|---|---:|---:|---:|---|
| `/` | xfs | 893 G | 24 G | 3% | `/dev/dm-0` (LUKS sobre RAID1 `md126`) |
| `/boot` | xfs | 1016 M | 361 M | 36% | `/dev/md125` |
| `/boot/efi` | vfat | 256 M | 8 K | 1% | `/dev/md127` |
| `/opt/fast` | nfs4 | 3,0 T | 622 M | 1% | `10.20.200.11:/export/opt-fast` |
| `/home/cimatec` | nfs4 | 120 T | 71 T | 62% | `10.20.200.11:/export/home-cimatec` |
| `/opt/share` | nfs4 | 50 T | 27 T | 56% | `10.20.200.11:/export/opt-share` |
| `/home/petrobr` | nfs4 | 120 T | 49 T | 44% | `10.20.200.11:/export/home-petro` |
| `/petrobr` | lustre | 1009 T | 714 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/petrobr` |
| `/scratch` | lustre | 1009 T | 714 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/scratch` |
| `/parceirosbr` | lustre | 1009 T | 714 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/parceirosbr` |
| `/public` | lustre | 1009 T | 714 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/public` |

Os 4 volumes Lustre são OSTs distintas do mesmo sistema `cls01063`, cada um reportando o mesmo par de MDS (`10.20.1.102@o2ib`, `10.20.1.103@o2ib`).

### Variáveis de ambiente relevantes

| Variável | Valor |
|---|---|
| `USER` / `LOGNAME` | `william.vianna` |
| `SSH_CONNECTION` | `177.47.141.151 44416 192.168.19.5 5203` |
| `CUDA_HOME` / `CUDA_PATH` | (vazias) |
| `SPACK_ROOT` / `SPACK_ENV` | (vazias) |
| `SPACK_USER_CONFIG_PATH` | (vazia) |
| `LD_LIBRARY_PATH` | (vazia) |

Nenhuma credencial, token ou chave foi coletada.
