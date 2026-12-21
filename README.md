# Cluster HPC OGBON — Inventário Técnico

> **Levantamento:** 2026-12-21, 19:13–19:28 (-03:00)
> **Nó de coleta:** `login5` · **Usuário:** `william.vianna` · **Conta Slurm:** `cpa-ia`
> **Cluster:** `ogbon` · **Gerenciador:** Slurm 23.11.1-BullSequana.1.1
> **Natureza:** somente leitura — nenhum job de carga, nenhuma instalação, nenhuma alteração de configuração.

Este repositório consolida o inventário técnico do cluster HPC **OGBON** —
infraestrutura física e lógica, recursos computacionais, ambiente de software e
as possibilidades reais de utilização pela conta atual.

> **Nota sobre classificação.** Cada informação traz uma marca quando não é
> diretamente verificada: **CONFIGURADO** (vinda de configuração acessível),
> **INFERIDO** / `HIPÓTESE:` (deduzida de evidência), **NÃO DISPONÍVEL**
> (sem permissão) ou **NÃO IDENTIFICADO** (não pôde ser determinado).
> Informação sem marca foi **VERIFICADA** em comando executado no sistema.

---

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Arquitetura do cluster](#2-arquitetura-do-cluster)
3. [Topologia dos nós](#3-topologia-dos-nós)
4. [Partições do Slurm](#4-partições-do-slurm)
5. [Recursos computacionais](#5-recursos-computacionais)
6. [Recursos acessíveis pela conta atual](#6-recursos-acessíveis-pela-conta-atual)
7. [Gerenciamento de recursos — Slurm](#7-gerenciamento-de-recursos--slurm)
8. [Ambiente NVIDIA](#8-ambiente-nvidia)
9. [Gerenciamento de software — Spack](#9-gerenciamento-de-software--spack)
10. [Stack de software](#10-stack-de-software)
11. [Armazenamento e rede](#11-armazenamento-e-rede)
12. [Fluxo de utilização](#12-fluxo-de-utilização)
13. [Exemplos de utilização](#13-exemplos-de-utilização)
14. [Limitações e observações](#14-limitações-e-observações)
15. [Referências técnicas](#15-referências-técnicas)
16. [Estrutura do repositório](#16-estrutura-do-repositório)
17. [Histórico do inventário](#17-histórico-do-inventário)

---

## 1. Visão geral

O **cluster OGBON** é um cluster HPC gerenciado pelo **Slurm 23.11.1-BullSequana.1.1**
sobre **Red Hat Enterprise Linux 8.8** (kernel `4.18.0-477.27.1.el8_8.x86_64`,
arquitetura `x86_64`).

O indicador mais importante do levantamento é a **separação entre o que o cluster
anuncia e o que a conta atual consegue usar**: existem 35 nós de computação em 3
partições, mas a conta `cpa-ia` só tem associação a **uma** delas (`cpulongc`), e
**nenhum nó tem GRES de GPU registrada** no Slurm.

| Indicador | Valor | Origem |
|---|---:|---|
| Nós cadastrados no Slurm | **43** | `scontrol show node` |
| Nós de computação | **35** | `sinfo` |
| Nós de login | **8** (`login1`–`login8`) | `scontrol show node` |
| Partições | **3** | `sinfo` |
| CPUs de computação | **1.260** | soma de `CPUTot` |
| Memória de computação (TRES Slurm) | **12.948.500 MB** | TRES das partições |
| GPUs anunciadas no Slurm (GRES) | **0** | `Gres=(null)` em todos os nós |
| GPUs verificadas em `login5` | **3 × Tesla V100-PCIE-32GB** | `nvidia-smi -L` |
| CPUs por nó de computação | 36 (2 × 18, 1 thread/core) | `sinfo -Nel` |
| Memória por nó de computação | 376.000 MB (≈ 367 GiB) | `scontrol show node` |
| Sistema operacional | Red Hat Enterprise Linux 8.8 | `/etc/os-release` |
| Gerenciador de software | Lmod 8.7.49 (239 módulos) | `module --version` |
| Gerenciador de pacotes | Spack 1.3.0.dev0 (clone pessoal, 0 pacotes) | `~/spack/bin/spack` |

### O que este inventário descobriu em três frases

1. **O cluster tem 43 nós no Slurm**: 35 de computação (`c171`…`c279`) e 8 de login.
   Os 35 de computação são homogêneos em CPUs (36) e memória (376.000 MB).
2. **A conta `william.vianna` só alcança `cpulongc`** (9 nós, 324 CPUs), e apenas
   informando `-A cpa-ia`; a conta padrão `none` é bloqueada por
   `AssocMaxSubmitJobLimit`.
3. **Nenhuma GPU é agendável pelo Slurm**: `GresTypes=gpu` está ativo no
   `slurm.conf`, mas nenhum nó tem GRES registrada — `--gres=gpu` não funciona.
   As únicas GPUs verificadas são as 3 Tesla V100 do nó de login.

→ Relatório executivo completo em [`reports/inventory-summary.md`](reports/inventory-summary.md).

---

## 2. Arquitetura do cluster

```mermaid
flowchart TB
    USER["Usuário<br/>SSH 177.47.141.151"]
    LOGIN["login5<br/>nó de login<br/>RHEL 8.8 · 72 CPUs (2 threads/core)<br/>3 × Tesla V100-PCIE-32GB<br/>CUDA 12.6 · driver 560.35.03"]
    SLURM["Slurm 23.11.1-BullSequana.1.1<br/>ClusterName = ogbon<br/>mngt0-2 (UP) · mngt0-1 (DOWN)"]

    USER --> LOGIN
    LOGIN --> SLURM

    SLURM --> PCPU["cpulongc<br/>9 nós · 324 CPUs<br/>3.384.000 MB"]
    SLURM --> PGPULONG["gpulongc<br/>24 nós · 864 CPUs<br/>8.812.500 MB"]
    SLURM --> PGPUTEST["gputestc<br/>2 nós · 72 CPUs<br/>752.000 MB"]

    PCPU --> NCPU["c255–c263<br/>36 CPUs/nó · 376.000 MB/nó<br/>sem GPU<br/>1 thread/core"]
    PGPULONG --> NGPUL["c177, c183, c186, c189, c192,<br/>c195, c198, c201, c216, c219,<br/>c222, c225, c231, c234, c237,<br/>c240, c243, c246, c249, c264,<br/>c267, c270, c273, c279"]
    PGPUTEST --> NGPUT["c171, c174"]

    NGPUL --> GRES["GPUs: GRES não registrada no Slurm<br/>modelo NÃO VERIFICADO"]
    NGPUT --> GRES

    NCPU --> STORAGE["Armazenamento compartilhado<br/>NFSv4 (10.20.200.11) · Lustre o2ib (cls01063)<br/>InfiniBand 100 Gb/s"]
    NGPUL --> STORAGE
    NGPUT --> STORAGE

    LOGIN -.->|"3 GPUs V100 locais<br/>fora do Slurm"| STORAGE
```

![Visão geral do cluster OGBON](images/cluster-overview.svg)

*Figura 1 — representação conceitual do cluster (não é fotografia do equipamento).
Diagrama-fonte: [`diagrams/cluster-architecture.mmd`](diagrams/cluster-architecture.mmd).*

### Identificação do cluster

| Item | Valor |
|---|---|
| Nome do cluster (Slurm) | `ogbon` |
| Versão do Slurm | `23.11.1-BullSequana.1.1` |
| Controlador primário | `mngt0-1` — **DOWN** |
| Controlador de backup | `mngt0-2` — **UP** (ativo) |
| Contabilização | `accounting_storage/slurmdbd` |
| Seleção de recursos | `select/cons_tres` (`CR_CORE,CR_CORE_DEFAULT_DIST_BLOCK`) |
| Agendador | `sched/backfill` |
| Tipo de prioridade | `priority/multifactor` |
| GRES | `GresTypes=gpu` (configurado, mas sem nenhum GRES em nó) |
| MPI padrão | `(null)` |
| Contenção de processos | `proctrack/cgroup` |
| Tasks | `task/cgroup,task/affinity`, `autobind=threads` |
| Topologia de rede | Não configurada (`scontrol show topology` vazio) |

---

## 3. Topologia dos nós

```mermaid
flowchart LR
    subgraph LOGIN["Nós de login (8) — fora de partições"]
        L5["login5<br/>72 CPUs · 376 GiB<br/>3 × V100-PCIE-32GB<br/>ATIVO"]
        L17["login1–login4<br/>login6–login8<br/>72 CPUs · 376 GiB<br/>DOWN+NOT_RESPONDING"]
    end

    subgraph CPU["cpulongc — 9 nós CPU"]
        CPU_ALLOC["alloc (8)<br/>c255, c256, c257, c258,<br/>c259, c260, c261, c262"]
        CPU_IDLE["idle (1)<br/>c263"]
    end

    subgraph GPULONG["gpulongc — 24 nós GPU"]
        GL_ALLOC["alloc (10)<br/>c177, c183, c186, c222, c231,<br/>c234, c237, c243, c246, c273"]
        GL_IDLE["idle (14)<br/>c189, c192, c195, c198, c201,<br/>c216, c219, c225, c240, c249,<br/>c264, c267, c270, c279"]
        GL_RES["c222<br/>ALLOCATED+RESERVED<br/>reserva_hpcsi_c222"]
    end

    subgraph GPUTEST["gputestc — 2 nós GPU"]
        GT_IDLE["idle (2)<br/>c171, c174"]
    end

    LOGIN --> CPU
    LOGIN --> GPULONG
    LOGIN --> GPUTEST
    GL_ALLOC --> GL_RES
```

*Diagrama-fonte: [`diagrams/cluster-nodes.mmd`](diagrams/cluster-nodes.mmd).*

### Tabela consolidada dos 35 nós de computação

Todos os 35 nós `c*` são homogêneos pelos metadados do Slurm:
`CPUTot=36`, `CPUEfctv=36`, `Sockets=2`, `CoresPerSocket=18`,
`ThreadsPerCore=1`, `RealMemory=376000`, `TmpDisk=0`, `Weight=1`,
`Arch=x86_64`, `Version=23.11.1-BullSequana.1.1`,
`OS=Linux 4.18.0-477.27.1.el8_8.x86_64`.

| Nó | Categoria | Partição | Estado | CPUs | Memória (MB) | GRES (Slurm) | GPU verificada |
|---|---|---|---:|---:|---:|---|---|
| c171 | computação | gputestc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c174 | computação | gputestc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c177 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c183 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c186 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c189 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c192 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c195 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c198 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c201 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c216 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c219 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c222 | computação | gpulongc | alloc+reserved | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c225 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c231 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c234 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c237 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c240 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c243 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c246 | computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c249 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c255 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c256 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c257 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c258 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c259 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c260 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c261 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c262 | computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c263 | computação | cpulongc | idle | 36 | 376.000 | `(null)` | **sem GPU** (verificado) |
| c264 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c267 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c270 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c273 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c279 | computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |

### Nós de login

| Nó | Estado Slurm | CPUTot | RealMemory | Razão |
|---|---|---:|---:|---|
| `login1`–`login8` | `DOWN+NOT_RESPONDING` | 72 | 376.000 | `Not responding [slurm@2026-04-09T16:35:28]` |

O `login5` (onde a sessão está ativa) é o único verificado diretamente:
**72 CPUs lógicas (2 threads/núcleo), 376 GiB, 3 × Tesla V100-PCIE-32GB,
InfiniBand 100 Gb/s, CUDA 12.6**.

### Reserva ativa

| Campo | Valor |
|---|---|
| ReservationName | `reserva_hpcsi_c222` |
| Nós | `c222` (NodeCnt=1, CoreCnt=36) |
| Partição | `gpulongc` |
| Início / fim | 2026-11-25T16:20:37 → 2027-11-25T16:20:37 |
| Accounts | `hpcsi` |
| Flags | `SPEC_NODES,MAGNETIC` |

---

## 4. Partições do Slurm

| Partição | Nós | CPUs totais | Memória total (MB) | Estado dos nós | Timelimit | Prioridade | `AllowGroups` |
|---|---:|---:|---:|---|---|---:|---|
| `gputestc` | 2 | 72 | 752.000 | 2 idle | infinite | 1 | servicos, projetos, noc, suporte |
| `gpulongc` | 24 | 864 | 8.812.500 | 10 alloc, 14 idle | infinite | 30 | projetos, servicos, noc, suporte, cenpes-lde, qclabs-ketgpu, gsc, externos, cenpes-eng-marchenko, academico-cimatec, sgcc |
| `cpulongc` | 9 | 324 | 3.384.000 | 8 alloc, 1 idle | infinite | 30 | servicos, projetos, noc, suporte, cenpes-lde, bull, academico-cimatec |

Todas as partições: `State=UP`, `MaxTime=UNLIMITED`, `MaxNodes=UNLIMITED`,
`DefMemPerNode=UNLIMITED`, `MaxMemPerNode=UNLIMITED`, `OverSubscribe=EXCLUSIVE`,
`PreemptMode=OFF`, `AllowAccounts=ALL`, `AllowQos=ALL`, **`Default=NO`** e
`RootOnly=NO`.

> **`Default=NO` em todas as partições** significa que não existe partição padrão:
> toda submissão precisa declarar `--partition`.

```mermaid
flowchart TB
    U["Usuário william.vianna<br/>grupos: william.vianna, projetos, cpa-ia"]

    U --> A1["Conta cpa-ia<br/>QOS normal<br/>GrpTRES=node=4"]
    U --> A2["Conta none (default)<br/>MaxTRES=cpu=0,node=0<br/>BLOQUEADA"]

    A1 -->|"associação explícita"| P1["cpulongc<br/>AllowGroups: servicos, projetos, noc,<br/>suporte, cenpes-lde, bull, academico-cimatec<br/>9 nós · 324 CPUs"]
    A1 -.->|"sem associação por partição"| P2["gpulongc<br/>24 nós · 864 CPUs"]
    A1 -.->|"sem associação por partição"| P3["gputestc<br/>2 nós · 72 CPUs"]

    A2 --> X["AssocMaxSubmitJobLimit<br/>submissão recusada"]

    P1 --> N1["c255–c263<br/>36 CPUs cada"]
    P2 --> N2["c177…c279<br/>36 CPUs cada"]
    P3 --> N3["c171, c174<br/>36 CPUs cada"]

    P2 --> R["reserva_hpcsi_c222<br/>c222 · conta hpcsi<br/>2026-11-25 → 2027-11-25"]
```

*Diagrama-fonte: [`diagrams/slurm-partitions.mmd`](diagrams/slurm-partitions.mmd).*

---

## 5. Recursos computacionais

![Recursos por partição](images/cluster-resources.svg)

*Figura 2 — distribuição de CPUs, memória e GPUs por partição.
A capacidade dos nós e a configuração de threads são verificadas; a GPU dos
nós `gpu*` não.*

### CPU

| Item | Valor | Origem |
|---|---|---|
| Modelo (verificado em `c263` e `login5`) | Intel(R) Xeon(R) Gold 6240 CPU @ 2.60 GHz | `lscpu` |
| Sockets × núcleos | 2 × 18 = 36 núcleos físicos | `lscpu` |
| Threads por núcleo | **1** nos nós `c*` · **2** no nó de login | `sinfo -Nel` / `lscpu` |
| CPUs lógicas | 36 por nó de computação · 72 no login | `sinfo` / `lscpu` |
| Frequência | 2.600 MHz base · até 3.900 MHz | `lscpu` |
| NUMA | 2 nós (`0-17` e `18-35` em `c263`; `0-17,36-53` no login) | `lscpu` / `numactl` |
| Cache | L1d/L1i 32 KiB · L2 1.024 KiB · L3 25.344 KiB | `lscpu` |
| Extensões | AVX-512 (F/DQ/CD/BW/VL/VNNI), AVX2, FMA, AES, SHA | `lscpu` |

O Hyper-Threading está **desligado nos nós de computação** e **ligado no nó de
login** — o que explica 36 vs. 72 CPUs lógicas. Os 34 nós `c*` além de `c263`
têm o modelo de CPU **não identificado** (`HIPÓTESE:` mesma plataforma Xeon
Gold 6240, não confirmada).

### Memória

| Item | Valor |
|---|---|
| Total por nó | 376 GiB (`RealMemory=376000` MB no Slurm) |
| Swap | **0 B** (desabilitado) |
| NUMA em `login5` | 191.555 MB (nó 0) + 193.526 MB (nó 1) |
| Total nos 35 nós (TRES Slurm) | 12.948.500 MB ≈ 12,35 TiB |

### GPU

| Item | Valor |
|---|---|
| GPUs no Slurm (GRES) | **0** — `Gres=(null)` em todos os 43 nós |
| GPUs verificadas em `login5` | **3 × Tesla V100-PCIE-32GB** (32.768 MiB cada, CC 7.0) |
| GPUs verificadas em `c263` | **0** (`nvidia-smi` ausente) |
| GPUs nos 26 nós `gpulongc`/`gputestc` | **NÃO VERIFICADO** |

### Armazenamento

| Montagem | Tipo | Capacidade | Uso | Origem |
|---|---|---:|---:|---|
| `/home/cimatec` | NFSv4 | 120 T | 62% | `10.20.200.11:/export/home-cimatec` |
| `/opt/share` | NFSv4 | 50 T | 56% | `10.20.200.11:/export/opt-share` |
| `/opt/fast` | NFSv4 | 3,0 T | 1% | `10.20.200.11:/export/opt-fast` |
| `/home/petrobr` | NFSv4 | 120 T | 44% | `10.20.200.11:/export/home-petro` |
| `/scratch` | Lustre | 1009 T | 72% | `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/scratch` |
| `/petrobr` | Lustre | 1009 T | 72% | `.../cls01063/petrobr` |
| `/parceirosbr` | Lustre | 1009 T | 72% | `.../cls01063/parceirosbr` |
| `/public` | Lustre | 1009 T | 72% | `.../cls01063/public` |
| `/` (local) | XFS | 893 G | 3% | LUKS sobre RAID1 `md126` |

> Os quatro mounts Lustre compartilham a mesma base de OSTs (`cls01063`) e o
> mesmo par de MDS — os 1009 T aparecem quatro vezes e **não devem ser somados**.

### Rede

| Item | Valor |
|---|---|
| InfiniBand (verificado em `login5` e `c263`) | **100 Gb/s** — CA `mlx5_2` (MT4115), porta Active; ConnectX-4 em `c263` |
| IPoIB | `ib0` 10.20.2.5/16 (login5) · 10.20.31.9/16 (c263) |
| Ethernet de serviço | `enp1s0f0` 10.12.2.5/16 |
| Bond LACP | `bond0` 192.168.19.5/24 sobre `ens1f0np0`+`ens1f1np1` |
| Ethernet 10GbE | Intel X722 em `c263` |
| RDMA | Provável — montagens Lustre usam `@o2ib` |

---

## 6. Recursos acessíveis pela conta atual

```mermaid
flowchart LR
    subgraph OK["AUTORIZADO / VERIFICADO"]
        P1["cpulongc<br/>9 nós · 324 CPUs"]
        SRUN["srun / sbatch<br/>-A cpa-ia -p cpulongc"]
        NODES["c255–c263<br/>36 CPUs · 376.000 MB"]
        MON["Consulta: sinfo, scontrol,<br/>squeue, sacct, sacctmgr"]
        GPU5["login5: 3 × V100<br/>nvidia-smi · nvcc 12.6.77"]
        FS_OK["/public, /opt/share, /opt/fast<br/>leitura"]
    end

    subgraph NO["NÃO AUTORIZADO / BLOQUEADO"]
        P2["gpulongc (24 nós)"]
        P3["gputestc (2 nós)"]
        ACC["conta none (default)"]
        ERR1["Invalid account or<br/>account/partition combination"]
        ERR2["AssocMaxSubmitJobLimit"]
        FS_NO["/home/cimatec, /scratch,<br/>/petrobr, /parceirosbr<br/>leitura negada (ponto de montagem)"]
    end

    USER["william.vianna<br/>conta cpa-ia"] --> SRUN
    SRUN --> P1
    P1 --> NODES
    USER --> MON
    USER --> GPU5
    USER --> FS_OK

    USER -.-> P2
    USER -.-> P3
    P2 -.-> ERR1
    P3 -.-> ERR1
    USER -.-> ACC
    ACC -.-> ERR2
    USER -.-> FS_NO
```

*Diagrama-fonte: [`diagrams/user-access.mmd`](diagrams/user-access.mmd).*

### Identidade da conta

| Item | Valor |
|---|---|
| Usuário | `william.vianna` (uid 9763) |
| Grupos Linux | `william.vianna`, `projetos` (4138), `cpa-ia` (9709) |
| Conta Slurm principal | `cpa-ia` (Org `projetos`) |
| Conta adicional | `none` (default) — bloqueada |
| QOS | `normal` |
| Partição autorizada | **`cpulongc`** (somente) |
| Limite agregado da conta | `GrpTRES=node=4` |
| Limite da conta `none` | `MaxTRES=cpu=0,node=0` → `AssocMaxSubmitJobLimit` |

### Cluster global × acesso da conta

| Recurso | Cluster global | Acesso da conta | Situação |
|---|---:|---:|---|
| Nós de CPU (`cpulongc`) | 9 | 9 | **AUTORIZADO** |
| Nós GPU (`gpulongc`) | 24 | 0 | **NÃO AUTORIZADO** |
| Nós GPU (`gputestc`) | 2 | 0 | **NÃO AUTORIZADO** |
| CPUs em `cpulongc` | 324 | 324 | Autorizado |
| CPUs em `gpulongc` | 864 | 0 | Não autorizado |
| CPUs em `gputestc` | 72 | 0 | Não autorizado |
| GPUs (GRES Slurm) | 0 | 0 | Nenhuma exposta |
| GPUs em `login5` | 3 (V100) | 3 | Fora do Slurm |
| Partições | 3 | 1 | `cpulongc` |

### Evidência do bloqueio

```text
$ srun -A cpa-ia -p cpulongc -N1 -n1 -t 00:02:00 bash -c 'hostname; lscpu | ...'
srun: job 799703 queued and waiting for resources
srun: job 799703 has been allocated resources
srun: Prolog hung on node c263
c263
CPU(s):              36
Thread(s) per core:  1
NUMA node0/1:        0-17 / 18-35
Mem:                 376 GiB
nvidia-smi:          command not found
/usr/local/cuda*:    No such file or directory
srun: error: c263: task 0: Exited with exit code 2

$ srun -A cpa-ia -p gputestc -N1 -n1 -t 00:01:00 hostname
srun: error: Unable to allocate resources: Invalid account or account/partition combination specified

$ srun -A cpa-ia -p gpulongc -N1 -n1 -t 00:01:00 hostname
srun: error: Unable to allocate resources: Invalid account or account/partition combination specified

$ srun -p cpulongc -N1 -n1 -t 00:01:00 true     # sem -A → conta default 'none'
srun: error: AssocMaxSubmitJobLimit
srun: error: Unable to allocate resources: Job violates accounting/QOS policy
```

### O que a conta pode efetivamente usar

| Capacidade | Status |
|---|---|
| Submeter a `cpulongc` **com `-A cpa-ia`** | **SIM** (verificado: job 799703 alocado em `c263`) |
| Submeter a `gpulongc` / `gputestc` | **NÃO** |
| Submeter sem `-A` | **NÃO** — conta `none` bloqueada |
| Consultar `sinfo`, `scontrol`, `squeue`, `sacct`, `sacctmgr` | **SIM** (leitura) |
| `nvidia-smi` em `login5` | **SIM** (3 × V100) |
| Compilar CUDA em `login5` | **SIM** via `/usr/local/cuda-12.6/bin/nvcc` |
| Ler `/public`, `/opt/share`, `/opt/fast` | **SIM** |
| Ler `/home/cimatec`, `/scratch`, `/petrobr`, `/parceirosbr` | **NÃO** no nível do ponto de montagem |

---

## 7. Gerenciamento de recursos — Slurm

### Versão e estado do controlador

```text
$ sinfo --version
slurm 23.11.1-BullSequana.1.1

$ scontrol ping
Slurmctld(primary) at mngt0-1 is DOWN
Slurmctld(backup) at mngt0-2 is UP
```

### Comandos básicos

```bash
sinfo                                  # partições e estados dos nós
sinfo -Nel                            # nós com CPUs, memória e estados
sinfo -s                             # resumo (alloc/idle/other/total)
sinfo -N -o "%N %P %t %c %m %G"      # GRES por nó (aqui: (null))
scontrol show node c263               # detalhe de um nó
scontrol show partition cpulongc      # detalhe de uma partição
scontrol show reservation             # reservas ativas
scontrol ping                         # estado dos controladores
squeue -u "$USER"                     # jobs do usuário
squeue -l -u "$USER"                  # jobs do usuário (formato longo)
sacct -u "$USER" --starttime today    # histórico do dia
sacctmgr show assoc where user="$USER" # associações e limites
```

### Estados no momento da coleta

| Estado | Quantidade | Nós |
|---|---:|---|
| `allocated` | 18 | c177, c183, c186, c222, c231, c234, c237, c243, c246, c255–c262, c273 |
| `idle` | 17 | c171, c174, c189, c192, c195, c198, c201, c216, c219, c225, c240, c249, c263, c264, c267, c270, c279 |
| `DOWN+NOT_RESPONDING` | 8 | login1–login8 |

### Jobs em execução no cluster (amostra)

| JOBID | Partição | Nome | Usuário | Estado | CPUs | Nós | Nodelist / Razão |
|---:|---|---|---|---|---:|---:|---|
| 797146 | cpulongc | viv_prod | julio.meneghini | R | 288 | 8 | c[255-262] |
| 797171 | cpulongc | viv_prod | julio.meneghini | PD | 288 | 8 | (Dependency) |
| 798813 | gpulongc | piata-treino-qwen4 | andre.wyzykowski | R | 108 | 3 | c[177,183,186] |
| 793954 | gpulongc | alloc_c222_1ano | andre.wyzykowski | R | 36 | 1 | c222 |
| 798842–798846 | gpulongc | piata-* | andre.wyzykowski | PD | 36 | 1 | (Dependency) |

Total no momento da coleta: **9 jobs**, nenhum do usuário `william.vianna`.

### Políticas identificáveis

| Política | Valor |
|---|---|
| Submissão padrão | Sem partição padrão — `-p` obrigatório |
| QoS da associação | `normal` (prioridade 100) |
| QOS do cluster | `normal`, `nodelimit…`, `low`, `monthly_2…` |
| Limite da conta `cpa-ia` | `GrpTRES=node=4` |
| Conta default `none` | `MaxTRES=cpu=0,node=0` (bloqueia submissão) |
| TRES disponíveis | cpu, mem, energy, node, billing, fs, vmem, pages, usage |
| OverSubscribe | `EXCLUSIVE` em todas as partições |
| Topologia de rede | Não configurada no Slurm |

---

## 8. Ambiente NVIDIA

### Em `login5` (verificado)

| Item | Valor |
|---|---|
| Driver NVIDIA | **560.35.03** |
| CUDA máximo suportado pelo driver | **12.6** |
| CUDA Toolkit instalado | **12.6** em `/usr/local/cuda-12.6` (`/usr/local/cuda` e `/usr/local/cuda-12` apontam para ele) |
| NVCC | **12.6.77** (`Build cuda_12.6.r12.6/compiler.34841621_0`) |
| `nvcc` no `PATH` | **NÃO** — usar `/usr/local/cuda-12.6/bin/nvcc` |
| `CUDA_HOME` / `CUDA_PATH` / `LD_LIBRARY_PATH` | vazias |
| MIG | desabilitado (`N/A`) |

| GPU | Modelo | Memória | Compute Capability | PCI Bus ID | UUID |
|---:|---|---:|---|---|---|
| 0 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:5E:00.0` | `GPU-07fca61e-77b9-094b-0dc5-b0c09aa02a27` |
| 1 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:86:00.0` | `GPU-a27fb709-4737-57b7-b2f5-78b43e5e506d` |
| 2 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:AF:00.0` | `GPU-fc31eff9-25fc-e522-3621-2f50d9ca9e06` |

**Total: 3 × Tesla V100-PCIE-32GB = 96 GB de memória de GPU.**
Estado na coleta: 24–25 W / 250 W, 25–26 °C, 0% de utilização; apenas Xorg e
gnome-shell ocupavam 177 MiB na GPU 0.

### Em `c263` (nó de computação verificado)

`nvidia-smi: command not found` e `/usr/local/cuda*` inexistente — o nó de CPU
**não tem GPU**.

### Nos nós das partições `gpulongc` / `gputestc`

**NÃO VERIFICADO.** Motivo: a conta `cpa-ia` não tem associação a essas
partições (ver seção 6). O Slurm também não expõe GRES de GPU
(`Gres=(null)` em todos os 43 nós).

### Distinção Driver × CUDA × NVCC

| Camada | Versão | Observação |
|---|---|---|
| Driver NVIDIA | 560.35.03 | Teto de CUDA suportado: 12.6 |
| CUDA Toolkit | 12.6 | `/usr/local/cuda-12.6` verificado |
| NVCC | 12.6.77 | presente no toolkit, fora do `PATH` |
| CUDA Runtime | 12.6 | `HIPÓTESE:` inferido da presença do toolkit |

`nvidia-smi` sozinho **não** comprova a instalação do CUDA Toolkit — a
confirmação foi feita via `/usr/local/cuda-12.6` e `nvcc --version`.

### Módulos CUDA / aceleração

| Módulo | Versão |
|---|---|
| `nvhpc` | 24.11 |
| `nvhpc-hpcx-cuda12` | 24.11 (default) |
| `nvhpc-hpcx` / `nvhpc-nompi` / `nvhpc-byo-compiler` | 24.11 |
| `ucx` | 1.20.0-cuda-12.6 |
| `ucc` | 1.7.0-ucx-1.20.0-cuda-12.6 |
| `gdrcopy` | 2.5.2 |
| `openmpi/4.1.8/gcc/ucx-1.20.0-gcc-8.5.0-cuda-12.6` | 4.1.8 |
| `openmpi/5.0.10/gcc/ucx-1.20.0-gcc-8.5.0-cuda-12.6` | 5.0.10 |

Não há módulos de `cudnn`, `nccl` ou `cuda` standalone.

---

## 9. Gerenciamento de software — Spack

O Spack **não faz parte da instalação institucional** este cluster. A stack de
software oficial é o **Lmod** em `/opt/share/modules/modulefiles`.

| Item | Valor |
|---|---|
| `spack` no `PATH` | **NÃO** |
| Instalação do sistema | Não encontrada (`/opt/spack`, `/opt/share/spack`, `/opt/fast/spack` inexistentes) |
| `$SPACK_ROOT` / `$SPACK_ENV` | vazias |
| `~/.spack` | não existe |
| Módulo `spack` | não disponível |
| Clone pessoal | `/home/cimatec/william.vianna/spack` |
| Versão do clone | **1.3.0.dev0** (`a94a38fc9a0cd37f67a2799a09717ef95238dcf2`) |
| Compiladores detectados | `gcc@8.5.0` (somente) |
| Ambientes | **nenhum** |
| Pacotes instalados | **nenhum** |

```bash
# Clone pessoal do usuário (não carregado no ambiente)
~/spack/bin/spack --version     # 1.3.0.dev0 (a94a38fc)
~/spack/bin/spack env list      # (vazio)
~/spack/bin/spack find          # (vazio)
~/spack/bin/spack compiler list # gcc@8.5.0
```

**Recomendação de uso:** preferir `module load <software>` (stack
institucional) e reservar o Spack para software pessoal.

---

## 10. Stack de software

```mermaid
flowchart TB
    APP["Aplicações científicas<br/>carga do usuário"]
    FW["Frameworks / domínio<br/>madagascar 4.2 · cwp 44R28 · seisspace · seisunix<br/>(não verificado: TensorFlow/PyTorch)"]
    PAR["Paralelismo<br/>OpenMPI 4.1.8 / 5.0.10 · Intel MPI 2021.17<br/>HPC-X 24.11 · UCX 1.20.0-cuda-12.6 · UCC 1.7.0<br/>OpenMP · CUDA 12.6"]
    COMP["Compiladores<br/>GCC 8.5.0 (sistema) · GCC 13.4.0 / 14.3.0 (Lmod)<br/>Intel oneAPI compiler 2025.3.2 · NVIDIA HPC SDK 24.11<br/>NVCC 12.6.77"]
    PKG["Gestão de software<br/>Lmod 8.7.49 (252 entradas, 239 módulos)<br/>EasyBuild easyconfigs 5.4.1<br/>Spack 1.3.0.dev0 (clone pessoal, sem pacotes)"]
    SCHED["Agendamento<br/>Slurm 23.11.1-BullSequana.1.1<br/>cluster ogbon"]
    OS["Sistema operacional<br/>Red Hat Enterprise Linux 8.8<br/>kernel 4.18.0-477.27.1.el8_8.x86_64"]
    HW["Hardware<br/>Intel Xeon Gold 6240 · 376 GiB por nó<br/>InfiniBand 100 Gb/s · Tesla V100-PCIE-32GB (login5)"]

    APP --> FW --> PAR --> COMP --> PKG --> SCHED --> OS --> HW
```

*Diagrama-fonte: [`diagrams/software-stack.mmd`](diagrams/software-stack.mmd).*

![Camadas de software](images/software-stack.svg)

*Figura 3 — camadas de software verificadas em `login5`.*

### Tabela comparativa do software

| Categoria | Software | Versão | Disponibilidade |
|---|---|---|---|
| Gerenciamento | Slurm | 23.11.1-BullSequana.1.1 | `/usr/bin/{sinfo,scontrol,sbatch,srun,squeue,sacct,sacctmgr}` |
| Gerenciamento | Lmod | 8.7.49 | `module` — 239 módulos, nenhum carregado |
| Gerenciamento | EasyBuild | easyconfigs 5.4.1 | `/opt/share/eb` |
| Pacotes | Spack | 1.3.0.dev0 | clone pessoal `~/spack`, 0 pacotes |
| GPU | CUDA Toolkit | 12.6 | `/usr/local/cuda-12.6` |
| GPU | NVCC | 12.6.77 | `/usr/local/cuda-12.6/bin/nvcc` (fora do `PATH`) |
| Driver | NVIDIA | 560.35.03 | `nvidia-smi` em `login5` |
| Compilador | GCC | 8.5.0 (sistema) · 13.4.0, 14.3.0 (Lmod) | `/usr/bin/gcc`; `module load gcc/14.3.0` |
| Compilador | GFortran | 8.5.0 | `/usr/bin/gfortran` |
| Compilador | Intel oneAPI compiler | 2025.3.2 | `module load intel/oneapi/compiler` |
| Compilador | NVIDIA HPC SDK | 24.11 | `module load nvhpc` |
| Compilador | Clang | **ausente** | não encontrado |
| MPI | OpenMPI | 4.1.8 (D), 5.0.10, + variantes CUDA | `module load openmpi` |
| MPI | Intel MPI | 2021.17 (D) | `module load intel/oneapi/mpi` |
| MPI | HPC-X | 24.11 | `module load nvhpc-hpcx-cuda12` |
| Comunicação | UCX / UCC | 1.20.0-cuda-12.6 / 1.7.0 | `module load ucx`, `ucc` |
| Python | Python | 3.6.8 (sistema) · 3.11.15 (Lmod) | `python3`; `module load python` |
| Python | Miniforge3 | 26.1.1-3 | `module load miniforge3` |
| Álgebra linear | OpenBLAS | 0.3.30 | `module load openblas` |
| FFT | FFTW3 | 3.3.10 (gcc 8.5.0) | `module load fftw3` |
| Dados | mpifileutils | — | `module load mpifileutils` |
| Geofísica | madagascar | 4.2 | `/opt/share/madagascar-4.2`, módulo `madagascar` |
| Geofísica | cwp / seisspace / seisunix / reveal | 44R28 / — / — / 3 versões | módulos Lmod |
| Java | Java | 21.0.8 (D), 21.0.5 | `module load Java` |
| Build | CMake / Make | 3.20.2 / 4.2.1 | `/usr/bin/{cmake,make}` |
| Versionamento | Git | 2.39.3 / 2.53.0 (Lmod) | `/usr/bin/git` |

**Não disponível via Lmod:** `cudnn`, `nccl`, `cuda` standalone, `hdf5`,
`netcdf`, `petsc`, `trilinos`, `tensorflow`, `pytorch`, `spack`.

### Módulos por família

| Família | Módulos (versões) |
|---|---|
| Compiladores | `gcc/13.4.0`, `gcc/14.3.0` (D), `intel/oneapi/compiler/2025.3.2`, `nvhpc*` |
| MPI / HPC-X | `openmpi/4.1.8` (D), `openmpi/5.0.10` (D), `openmpi/4.1.5.4`, `intel/oneapi/mpi/2021.17` (D) |
| Aceleração | `ucx`, `ucc`, `gdrcopy/2.5.2` |
| Álgebra linear | `openblas/0.3.30`, `intel/oneapi/mkl`, `intel/oneapi/dnnl/3.9.1`, `intel/oneapi/dal/2025.10`, `intel/oneapi/dpl/2022.10` |
| Python | `python/3.11.15` (D), `python/2.7.18`, `miniforge3/26.1.1-3` |
| Ferramentas | `git/2.53.0` (D), `htop/3.5.2` (D), `tmux`, `mpifileutils` |
| Java | `Java/21.0.8` (D), `Java/21.0.5` |
| Geofísica | `cwp/44R28` (D), `seisspace`, `seisunix`, `madagascar/4.2`, `reveal` |
| Intel oneAPI (demais) | `advisor/2025.4`, `ccl/2022.0.0`, `compiler-rt/2025.3.2`, `compiler-intel-llvm/2025.3.2`, `debugger/2025.3.1`, `dev-utilities/2025.3.0`, `dpct/2025.3.0`, `intel_ipp_intel64/2022.3`, `intel_ippcp_intel64/2025.3`, `ishmem/1.5.0`, `tbb`, `umf`, `vtune` |

`MODULEPATH`: `/etc/modulefiles`, `/usr/share/modulefiles`,
`/opt/share/modules/modulefiles`, `/usr/share/Modules/modulefiles`,
`/usr/share/modules/{Linux,Core}`, `/usr/share/lmod/lmod/modulefiles/Core`.

---

## 11. Armazenamento e rede

### Arquitetura de acesso

```text
Usuário (SSH a partir de 177.47.141.151)
        │
        │ SSH → 192.168.19.5:5203
        ▼
Nó de login: login5 (login1…login8 cadastrados)
        │  não execute jobs aqui
        ▼
Slurm (mngt0-2 UP, backup de mngt0-1 DOWN)
        │
        ├── cpulongc   (9 nós · 324 CPUs)  ← autorizada à conta cpa-ia
        ├── gpulongc   (24 nós · 864 CPUs)
        └── gputestc   (2 nós · 72 CPUs)
        │
        ▼
Nós de computação (c*) — 36 CPUs · 376.000 MB cada
        │
        ▼
Armazenamento compartilhado (NFSv4 + Lustre via InfiniBand)
```

### Sistemas de arquivos confirmados

| Tecnologia | Evidência | Uso |
|---|---|---|
| **NFSv4** | `df -hT` de `10.20.200.11:/export/*` | `/home/cimatec`, `/opt/share`, `/opt/fast`, `/home/petrobr` |
| **Lustre** | `df -hT` tipo `lustre` via `@o2ib` | `/scratch`, `/petrobr`, `/parceirosbr`, `/public` |
| XFS local | `/` sobre LUKS + RAID1 (`md126`) | Sistema operacional |
| tmpfs | `tmpfs` | `/dev/shm`, `/run`, `/run/user/*` |

BeeGFS e GPFS/Spectrum Scale: **não identificados**.

### Acesso aos diretórios (teste de leitura no ponto de montagem)

| Diretório | Acesso |
|---|---|
| `/home/cimatec/william.vianna` | Acessível (é o `$HOME`) |
| `/public`, `/opt/share`, `/opt/fast` | Leitura permitida |
| `/home/cimatec`, `/scratch`, `/petrobr`, `/parceirosbr`, `/home/petrobr` | Leitura negada no ponto de montagem |

> O teste foi `[ -r ]` no ponto de montagem; subpastas podem ter permissões
> distintas. `quota -s` retornou vazia — não há sistema de cota visível.

### Armazenamento temporário

| Item | Valor |
|---|---|
| `TmpDisk` nos nós | `0` em todos os 43 nós |
| `/scratch` | Lustre 1009 T (72% usado) — leitura negada ao usuário no ponto |
| `/dev/shm` em `login5` | tmpfs 189 G |

### Rede — tecnologias confirmadas

| Tecnologia | Confirmada em | Evidência |
|---|---|---|
| InfiniBand | `login5`, `c263` | `ibstat`: CA `mlx5_2`, porta Active, **100 Gb/s**; `lspci`: Mellanox ConnectX-4 |
| IPoIB | `login5`, `c263` | `ib0` 10.20.2.5/16 · 10.20.31.9/16 |
| RDMA | Provável | mounts Lustre usam `@o2ib` |
| Ethernet 10GbE | `c263` | Intel X722 |
| Bond LACP | `login5` | `bond0` sobre `ens1f0np0`+`ens1f1np1` |
| Ethernet 1GbE | `login5` | `enp1s0f0` 10.12.2.5/16 |

Nenhum InfiniBand confirmado nos demais 33 nós de computação —
`scontrol show topology` está vazio.

---

## 12. Fluxo de utilização

```mermaid
sequenceDiagram
    actor U as Usuário
    participant L as login5 (nó de login)
    participant S as Slurm (mngt0-2)
    participant N as Nó de computação
    participant F as Armazenamento

    U->>L: SSH (192.168.19.5:5203)
    U->>L: module load <software>
    U->>L: sbatch script.slurm<br/>#SBATCH --partition=cpulongc<br/>#SBATCH --account=cpa-ia
    L->>S: submissão (job)
    S->>S: valida associação conta↔partição
    alt conta cpa-ia + cpulongc
        S->>N: aloca 36 CPUs / 376.000 MB
        N->>F: lê dados (NFSv4 / Lustre)
        N->>N: executa o job
        N->>F: grava resultados
        N-->>S: estado COMPLETED
        S-->>U: sacct reporta o resultado
    else partição gpulongc/gputestc (conta sem associação)
        S-->>U: Invalid account or account/partition combination
    else sem -A (conta default none)
        S-->>U: AssocMaxSubmitJobLimit
    end
```

*Diagrama-fonte: [`diagrams/execution-workflow.mmd`](diagrams/execution-workflow.mmd).*

![Fluxo de submissão e execução](images/execution-workflow.svg)

*Figura 4 — caminho verificado para `william.vianna` / conta `cpa-ia` / partição `cpulongc`.*

---

## 13. Exemplos de utilização

> **Atenção:** os exemplos abaixo são modelos didáticos. Os nomes de partição e
> de conta foram conferidos neste cluster (`cpulongc` / `cpa-ia`), mas
> **não** constituem garantia de autorização — a associação depende da conta.

### Consulta de disponibilidade

```bash
sinfo                       # visão geral das partições
sinfo -Nel                  # detalhe dos nós
sinfo -s                    # resumo alloc/idle/total
squeue -u "$USER"           # jobs do usuário
```

### Script SBATCH para CPU (verificado possível)

```bash
#!/bin/bash
#SBATCH --job-name=teste-cpu
#SBATCH --partition=cpulongc
#SBATCH --account=cpa-ia
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --time=00:10:00

hostname
lscpu
```

### Script SBATCH para GPU — **NÃO FUNCIONA HOJE**

```bash
#!/bin/bash
#SBATCH --job-name=teste-gpu
#SBATCH --partition=gpulongc      # ou gputestc
#SBATCH --account=ContaAutorizada # cpa-ia NÃO está associada a estas partições
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:1              # hoje rejeitado: Gres=(null) em todos os nós
#SBATCH --time=00:10:00

hostname
nvidia-smi
```

**Estado real do ambiente:**

| Linha do script | Situação |
|---|---|
| `--partition=gpulongc` / `gputestc` | `Invalid account or account/partition combination specified` |
| `--gres=gpu:1` | Nenhum nó tem GRES de GPU registrada → impossível alocar |
| `--account=cpa-ia` | Necessário para `cpulongc`; sem ele → `AssocMaxSubmitJobLimit` |

Enquanto a associação e a GRES não forem configuradas, **não é possível
requisitar GPU via Slurm**. Uso de GPU hoje só existe no nó de login (3 × V100),
onde não se deve executar cargas de produção.

### Compilação CUDA no nó de login (acessível)

```bash
/usr/local/cuda-12.6/bin/nvcc --version
/usr/local/cuda-12.6/bin/nvcc -arch=sm_70 -o app app.cu
```

> `nvcc` não está no `PATH`; `CUDA_HOME` e `LD_LIBRARY_PATH` estão vazias. Se
> necessário, carregue um módulo com CUDA ou use o caminho absoluto.

### Carga de módulos

```bash
module avail                    # 239 módulos
module load gcc/14.3.0
module load openmpi/5.0.10
module load nvhpc-hpcx-cuda12
module list
module purge
```

---

## 14. Limitações e observações

### Não acessível a esta conta

| Item | Motivo |
|---|---|
| GPUs dos 26 nós `gpulongc`/`gputestc` | Conta `cpa-ia` sem associação a essas partições |
| Hardware dos 8 nós `c255`–`c262` | Alocados a jobs alheios durante a coleta |
| Logs do `slurmctld` | Sem permissão |
| Limites exatos por QOS | Campos não expostos pelo `sacctmgr` |
| Cotas de armazenamento | `quota -s` vazia |
| `/opt/share/dcgm-exporter` | Permissão negada |

### Informações não verificadas

| Informação | Classificação |
|---|---|
| Modelo/quantidade de GPU nos 26 nós `gpulongc`/`gputestc` | **NÃO DISPONÍVEL** |
| Modelo de CPU nos 34 nós `c*` além de `c263` | **NÃO IDENTIFICADO** (`HIPÓTESE:` Xeon Gold 6240) |
| Disco local dos nós de computação fora de `c263` | **NÃO IDENTIFICADO** |
| Rede nos nós de computação fora de `c263` | **NÃO IDENTIFICADO** |
| Pacotes Python (NumPy, SciPy, TensorFlow, PyTorch) | **NÃO IDENTIFICADO** |
| Docker / Apptainer / Singularity, JupyterHub, Spark/Dask/Ray | **NÃO IDENTIFICADO** |
| Portal web de submissão (Open OnDemand) | **NÃO IDENTIFICADO** |
| Topologia física (racks, switches IB) | **NÃO IDENTIFICADO** |
| CUDA Runtime carregado | `HIPÓTESE:` 12.6 |

### Anomalias observadas

| Anomalia | Evidência |
|---|---|
| Controlador primário `mngt0-1` DOWN | `scontrol ping` |
| 8 nós de login `DOWN+NOT_RESPONDING` desde 2026-04-09 | `scontrol show node login5` |
| **Nenhuma GRES de GPU registrada** apesar de `GresTypes=gpu` e 2 partições `gpu*` | `Gres=(null)` em 43 nós |
| `nvcc` fora do `PATH` apesar de o CUDA 12.6 estar instalado | `command -v nvcc` vazio |
| Spack instalado só como clone pessoal, sem módulo | `which spack` vazio |
| Conta default `none` bloqueada (`MaxTRES=cpu=0,node=0`) | `srun` sem `-A` → `AssocMaxSubmitJobLimit` |
| Nenhuma partição com `Default=YES` | `scontrol show partition` |

### Recomendações

1. **Registrar a GRES de GPU no Slurm** (`Gres=gpu:<modelo>:<n>` por nó de
   `gpulongc`/`gputestc`) — sem isso não há agendamento por GPU.
2. **Liberar associação** de `cpa-ia` (ou criar conta dedicada) para
   `gpulongc`/`gputestc`, permitindo também sondar `nvidia-smi` nesses nós.
3. **Investigar `mngt0-1` DOWN** e os 8 nós `login*` `NOT_RESPONDING`.
4. **Consolidar o CUDA Toolkit no `PATH`** (módulo `cuda/12.6` ou symlink).
5. **Documentar a associação e o `GrpTRES=node=4`** no guia do usuário.
6. **Reexecutar** `scripts/inventory.sh` periodicamente para acompanhar os
   estados (saída em `data/raw/<timestamp>/`).

---

## 15. Referências técnicas

- **Slurm Workload Manager** — <https://slurm.schedmd.com/>
  - Documentação de `sbatch`: <https://slurm.schedmd.com/sbatch.html>
  - Documentação de `scontrol`: <https://slurm.schedmd.com/scontrol.html>
  - Documentação de `sacct`/`sacctmgr`: <https://slurm.schedmd.com/accounting.html>
- **Spack** — <https://spack.io/> · <https://spack.readthedocs.io/>
- **NVIDIA CUDA Toolkit** — <https://developer.nvidia.com/cuda-toolkit>
- **NVIDIA Driver** — <https://www.nvidia.com/en-us/drivers/>
- **NVIDIA HPC SDK** — <https://developer.nvidia.com/hpc-sdk>
- **GCC** — <https://gcc.gnu.org/>
- **OpenMPI** — <https://www.open-mpi.org/>
- **Intel oneAPI** — <https://www.intel.com/content/www/us/en/developer/tools/oneapi/>
- **Lmod** — <https://lmod.readthedocs.io/>
- **EasyBuild** — <https://easybuild.io/>
- **UCX** — <https://openucx.org/>
- **Red Hat Enterprise Linux 8** — <https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8>

---

## 16. Estrutura do repositório

```text
.
├── README.md                       # este documento
├── HANDOFF.md                      # estado e continuidade entre sessões
├── inventory/
│   ├── 01-session.md               # sessão: host, usuário, ambiente
│   ├── 02-cluster-topology.md      # arquitetura, nós, partições
│   ├── 03-node-details.md          # CPU, memória, disco, rede
│   ├── 04-nvidia-gpu.md            # GPU, driver, CUDA, NVCC
│   ├── 05-slurm.md                 # Slurm: versão, política, jobs
│   ├── 06-user-access.md           # recursos acessíveis pela conta
│   ├── 07-spack.md                 # Spack
│   ├── 08-software-stack.md        # compiladores, MPI, Python, Lmod
│   └── 09-access-and-storage.md    # acesso, armazenamento, rede
├── diagrams/
│   ├── cluster-architecture.mmd
│   ├── cluster-nodes.mmd
│   ├── slurm-partitions.mmd
│   ├── user-access.mmd
│   ├── software-stack.mmd
│   └── execution-workflow.mmd
├── images/
│   ├── cluster-overview.svg        # representação conceitual
│   ├── cluster-resources.svg
│   ├── software-stack.svg
│   └── execution-workflow.svg
├── data/
│   ├── nodes.json
│   ├── partitions.json
│   ├── gpus.json
│   ├── software.json
│   └── inventory-summary.json
├── scripts/
│   ├── inventory.sh                # coleta somente-leitura (saída em data/raw/)
│   └── make-data.sh                # gera data/*.json a partir do Slurm
├── reports/
│   └── inventory-summary.md        # relatório consolidado
└── docs/
    └── memorial.md                 # especificação deste inventário
```

### Scripts

```bash
# Coleta somente leitura (grava em data/raw/<timestamp>/)
./scripts/inventory.sh

# Regenera os JSON estruturados a partir do Slurm (somente leitura)
./scripts/make-data.sh data
```

Ambos os scripts: sem `sudo`, sem instalação, sem submissão de job, sem SSH
entre nós, sem impressão de credenciais. Ferramentas ausentes são registradas em
`00-limitations.log` e não interrompem a coleta.

### Dados estruturados

| Arquivo | Conteúdo |
|---|---|
| `data/nodes.json` | 35 nós com partição, estado, CPUs, memória, GRES |
| `data/partitions.json` | 3 partições com nós, timelimit e estado |
| `data/gpus.json` | situação de GRES por nó + nota sobre as 3 V100 de `login5` |
| `data/software.json` | versões verificadas da stack |
| `data/inventory-summary.json` | resumo consolidado com contagens, acesso, storage e rede |

---

## 17. Histórico do inventário

| Data | Versão | Alteração |
|---|---|---|
| 2026-12-19 | rascunho | Sonda de hardware em `c263` (job `797119`) e primeiro inventário de nós/partições |
| 2026-12-21 19:13–19:28 | **1.0** | Levantamento completo a partir de `login5`: sessão, topologia, 43 nós, 3 partições, acesso da conta, NVIDIA, Spack, stack de software, armazenamento e rede; 9 documentos de inventário, 6 diagramas Mermaid, 4 SVGs, 5 JSON, 2 scripts e relatório consolidado |

**Metodologia:** coleta incremental e não intrusiva em 9 etapas (sessão →
arquitetura → nós → CPU/memória → GPU/CUDA → Slurm → acesso → Spack/software →
armazenamento/rede), cada uma registrada em seu documento de inventário.

---

*Inventário produzido em 2026-12-21 no nó `login5` do cluster OGBON.
Repositório sujeito à licença em [`LICENSE`](LICENSE).*
