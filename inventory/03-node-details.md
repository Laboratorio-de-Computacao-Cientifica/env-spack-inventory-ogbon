# 03 — Caracterização dos nós

> Coleta: **2026-12-21**. Fontes: `lscpu`, `free`, `numactl --hardware`, `lsblk`, `df -hT`, `ip`, `ibstat`, `lspci` (em `login5`); `scontrol show node` (todos os nós); sondagem `srun` em `c263`; sonda anterior `~/hw-probe/c263.txt` (job `797119`, 2026-12-19).

## 3.1 Escopo do que é verificável

| Nó | Acesso direto | Fonte das características |
|---|---|---|
| `login5` | Sim (sessão SSH atual) | Comandos locais — VERIFICADO |
| `c263` | Sim, via `srun -A cpa-ia -p cpulongc` | `lscpu`, `free`, `nvidia-smi`, `ls` — VERIFICADO |
| `c255`–`c262` | Não (alocados a outros jobs) | Apenas metadados do Slurm — CONFIGURADO |
| `c171`–`c279` (partições GPU) | Não (conta sem associação) | Apenas metadados do Slurm — CONFIGURADO |
| `login1`–`login4`, `login6`–`login8` | Não | Apenas metadados do Slurm — CONFIGURADO |

## 3.2 Processador

### login5 (verificado localmente)

| Item | Valor |
|---|---|
| Fabricante | GenuineIntel |
| Modelo | Intel(R) Xeon(R) Gold 6240 CPU @ 2.60 GHz |
| Arquitetura | x86_64 |
| Família / modelo / stepping | 6 / 85 / 7 |
| Sockets | 2 |
| Núcleos por socket | 18 |
| Total de núcleos físicos | 36 |
| Threads por núcleo | 2 |
| **CPUs lógicas** | **72** |
| Frequência | 2.952 MHz atual; 1.000–3.900 MHz |
| Virtualização | VT-x |
| Cache | L1d 32K, L1i 32K, L2 1024K, L3 25344K |
| Extensões | fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush dts acpi mmx fxsr sse sse2 ss ht tm pbe syscall nx pdpe1gb rdtscp lm constant_tsc art arch_perfmon pebs bts rep_good nopl xtopology nonstop_tsc cpuid aperfmperf pni pclmulqdq dtes64 monitor ds_cpl vmx smx est tm2 ssse3 sdbg fma cx16 xtpr pdcm pcid dca sse4_1 sse4_2 x2apic movbe popcnt tsc_deadline_timer aes xsave avx f16c rdrand lahf_lm abm 3dnowprefetch cpuid_fault epb cat_l3 cdp_l3 invpcid_single intel_ppin ssbd mba ibrs ibpb stibp ibrs_enhanced tpr_shadow vnmi flexpriority ept vpid ept_ad fsgsbase tsc_adjust bmi1 avx2 smep bmi2 erms invpcid cqm mpx rdt_a avx512f avx512dq rdseed adx smap clflushopt clwb intel_pt avx512cd avx512bw avx512vl xsaveopt xsavec xgetbv1 xsaves cqm_llc cqm_occup_llc cqm_mbm_total cqm_mbm_local dtherm ida arat pln pts pku ospke avx512_vnni md_clear flush_l1d arch_capabilities |

### c263 (nó de computação verificado)

| Item | Valor |
|---|---|
| Modelo | Intel(R) Xeon(R) Gold 6240 CPU @ 2.60 GHz |
| Sockets × núcleos | 2 × 18 = 36 |
| Threads por núcleo | **1** (Hyper-Threading desabilitado no nó de computação) |
| CPUs lógicas | **36** |
| NUMA | 2 nós (`0-17`, `18-35`) |
| Extensões | AVX-512 (F/DQ/CD/BW/VL/VNNI), AVX2, FMA, AES — idênticas a login5 |

> **Contraste importante:** o nó de login tem 72 CPUs lógicas (2 threads/núcleo); os nós de computação têm 36 (1 thread/núcleo). Isso é consistente com `ThreadsPerCore=1` no `scontrol show node` de todos os 35 nós `c*`.

### Nós de computação não sondados

`scontrol` informa para todos os 35 nós: `Arch=x86_64`, `CoresPerSocket=18`, `Sockets=2`, `CPUTot=36`, `ThreadsPerCore=1`. Modelo de CPU **não verificado** nos demais 34 nós (por inferência, mesma plataforma — **HIPÓTESE:** Xeon Gold 6240 como em `c263`, não confirmado).

## 3.3 Memória

| Nó | Memória total | Swap | NUMA |
|---|---:|---|---|
| login5 | 376 GiB (376.000 MB no Slurm) | 0 B (desabilitado) | 2 nós: 191.555 MB + 193.526 MB |
| c263 | 376 GiB | 0 B | 2 nós |
| Demais 34 nós `c*` | 376.000 MB (`RealMemory`, Slurm) | — | — |

`numactl --hardware` em login5: 2 nós, CPU 0-17/36-53 no nó 0, CPU 18-35/54-71 no nó 1, distâncias 10 (local) / 21 (remoto).

O valor `RealMemory=376000` no Slurm corresponde a 376.000 MB ≈ 367,2 GiB; o nó reporta 376 GiB de RAM. A diferença é o arredondamento do Slurm (1 GiB = 1024 MiB contado como 1000).

## 3.4 Armazenamento

### Local (`/`) de login5

RAID1 via `md126` sobre duas partições de 893 G (`sda3`, `sdb3`), com camada LUKS (`luks-db61fef2-…`), formatado em XFS, 893 G, 3% usado. `/boot` e `/boot/efi` também em RAID1 (`md125`, `md127`). Dispositivos `sda` e `sdb` têm 894,3 G cada.

### Compartilhado (montado em login5)

| Montagem | Tipo | Capacidade | Usado | Livre | Uso% | Origens |
|---|---|---:|---:|---:|---:|---|
| `/home/cimatec` | NFSv4 | 120 T | 71 T | 44 T | 62% | `10.20.200.11:/export/home-cimatec` |
| `/opt/share` | NFSv4 | 50 T | 27 T | 22 T | 56% | `10.20.200.11:/export/opt-share` |
| `/opt/fast` | NFSv4 | 3,0 T | 622 M | 2,9 T | 1% | `10.20.200.11:/export/opt-fast` |
| `/home/petrobr` | NFSv4 | 120 T | 49 T | 65 T | 44% | `10.20.200.11:/export/home-petro` |
| `/scratch` | Lustre | 1009 T | 714 T | 285 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/scratch` |
| `/petrobr` | Lustre | 1009 T | 714 T | 285 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/petrobr` |
| `/parceirosbr` | Lustre | 1009 T | 714 T | 285 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/parceirosbr` |
| `/public` | Lustre | 1009 T | 714 T | 285 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/public` |

Os quatro pontos Lustre compartilham a mesma statvia de OSTs (`cls01063`) e o mesmo par MDS, então os 1009 T/72% são a mesma capacidade vista quatro vezes — **não somar**.

Permissões de leitura verificadas no nó de login: `/home/cimatec` **sem leitura**, `/scratch` **sem leitura**, `/public` com leitura, `/petrobr` **sem leitura**, `/parceirosbr` **sem leitura**, `/opt/share` com leitura, `/opt/fast` com leitura. (Diretórios podem conter subpastas acessíveis; o teste foi no nível do ponto de montagem com `-r`.)

### Disco local dos nós de computação

`c263` (sonda anterior): 892 G montados em `/` (LUKS), 80% usado à época. Demais nós: **NÃO IDENTIFICADO**.

## 3.5 Rede

### login5

| Interface | Tipo | Estado | MTU | Endereço |
|---|---|---|---|---|
| `lo` | loopback | UP | — | 127.0.0.1/8, ::1/128 |
| `enp1s0f0` | Ethernet | UP | — | 10.12.2.5/16, fe80::ae1f:6bff:feb9:b540/64 |
| `enp1s0f1` | Ethernet | DOWN | — | — |
| `ens1f0np0` | Ethernet (auxiliar) | UP, SLAVE | — | membro de `bond0` |
| `ens1f1np1` | Ethernet (auxiliar) | UP, SLAVE | — | membro de `bond0` |
| `bond0` | Bond LACP | UP, MASTER | — | 192.168.19.5/24, fe80::b613:1d5b:6f65:37d7/64 |
| `ib0` | InfiniBand IPoIB | UP | — | 10.20.2.5/16, fe80::526b:4b03:ab:9146/64 |
| `virbr0` | Bridge libvirt | DOWN | — | 192.168.122.1/24 |

Rotas: `default via 192.168.19.254 dev bond0 metric 300`; `10.12.0.0/16 dev enp1s0f0`; `10.20.0.0/16 dev ib0`; `192.168.19.0/24 dev bond0`; `192.168.122.0/24 dev virbr0 linkdown`.

`ibstat`:
- CA `mlx5_2`, tipo MT4115, fw 12.28.2006, 1 porta, **State: Active / Physical state: LinkUp, Rate: 100** (100 Gb/s), link layer **InfiniBand**, base LID 8, SM LID 91.
- CA `mlx5_bond_0`, tipo MT4117, 1 porta.

**InfiniBand e RDMA estão presentes e ativos em login5** (100 Gb/s).

### c263 (sonda anterior)

`lspci` mostra **Mellanox ConnectX-4** (MT27700 Family) InfiniBand, Intel X722 10GbE ×2 e 1GbE ×2, Matrox G200e como VGA. Interfaces: `enp61s0f0` 10.10.31.9/16 (UP), `enp61s0f1`–`f3` DOWN, `ib0` 10.20.31.9/16 (UP).

### Demais nós

Rede **não verificada** diretamente. `scontrol show topology` vazio — nenhuma topologia de interconexão registrada no Slurm.

## 3.6 Limitações

| Item | Situação |
|---|---|
| Hardware dos 34 nós `c*` não sondados | CONFIGURADO (Slurm) apenas |
| Modelo exato de CPU nos nós `gpulongc`/`gputestc` | NÃO IDENTIFICADO |
| Disco local dos nós de computação (exceto c263) | NÃO IDENTIFICADO |
| Interface e velocidade de rede nos nós de computação (exceto c263) | NÃO IDENTIFICADO |
| Topologia física (rack, switch IB, SBU) | NÃO IDENTIFICADO |
