# 02 — Topologia do cluster OGBON

> Coleta: **2026-12-21T19:13–19:17** a partir de `login5`.
> Origem: `sinfo`, `sinfo -Nel`, `sinfo -N -o`, `scontrol show node`, `scontrol show partition`, `scontrol show config`, `scontrol ping`, `scontrol show reservation`, `sacctmgr`.

## 2.1 Identificação do cluster

| Item | Valor | Classificação |
|---|---|---|
| Nome do cluster (Slurm) | `ogbon` | VERIFICADO |
| Gerenciador de recursos | Slurm **23.11.1-BullSequana.1.1** | VERIFICADO |
| Controlador primário | `mngt0-1` — **DOWN** | VERIFICADO |
| Controlador de backup | `mngt0-2` — **UP** (ativo) | VERIFICADO |
| Contabilização | `accounting_storage/slurmdbd` | VERIFICADO |
| Seleção de recursos | `select/cons_tres` (`CR_CORE,CR_CORE_DEFAULT_DIST_BLOCK`) | VERIFICADO |
| Agendador | `sched/backfill` | VERIFICADO |
| Tipo de prioridade | `priority/multifactor` | VERIFICADO |
| GRES | `GresTypes=gpu` | VERIFICADO |
| Contenção de processos | `proctrack/cgroup` | VERIFICADO |
| Tasks | `task/cgroup,task/affinity`, `autobind=threads` | VERIFICADO |
| MPI padrão | `(null)` (nenhum) | VERIFICADO |
| AllowAccounts nas partições | `ALL` | VERIFICADO |
| DefaultJobTime / MaxTime | `infinite` (sem limite) | VERIFICADO |
| Sistema operacional dos nós | RHEL 8.8, kernel `4.18.0-477.27.1.el8_8.x86_64` | VERIFICADO |

## 2.2 Contagem geral

| Categoria | Quantidade | Classificação |
|---|---:|---|
| Nós cadastrados no Slurm | **43** | VERIFICADO |
| Nós de computação (`c*`) | **35** | VERIFICADO |
| Nós de login (`login1`–`login8`) | **8** | VERIFICADO |
| Nós de computação em partições | 35 | VERIFICADO |
| Partições | **3** | VERIFICADO |
| CPUs na partição `cpulongc` | 324 | VERIFICADO |
| CPUs na partição `gpulongc` | 864 | VERIFICADO |
| CPUs na partição `gputestc` | 72 | VERIFICADO |
| **Total de CPUs de computação** | **1.260** | VERIFICADO |
| Memória total de computação (TRES Slurm) | 12.948.500 MB (≈ 12,35 TiB) | VERIFICADO |
| GPUs anunciadas pelo Slurm (GRES) | **0** | VERIFICADO |
| GPUs verificadas em nós de computação | **não verificável** pela conta atual | NÃO DISPONÍVEL |
| GPUs verificadas no nó `login5` | **3** (Tesla V100-PCIE-32GB) | VERIFICADO |

> **Achado importante:** embora `GresTypes=gpu` esteja ativo no `slurm.conf` e duas partições se chamem `gpu*`, **nenhum nó tem `Gres` registrado** (`Gres=(null)` em todos os 43 nós) e o `CfgTRES` de cada nó contém apenas `cpu` e `mem`. Não há, portanto, alocação de GPU controlada pelo Slurm.

## 2.3 Partições

| Partição | Nós | CPUs totais | Memória total (MB) | Estado dos nós | `AllowGroups` | PriorityTier |
|---|---:|---:|---:|---|---|---:|
| `gputestc` | 2 (`c171`,`c174`) | 72 | 752.000 | 2 idle | servicos, projetos, noc, suporte | 1 |
| `gpulongc` | 24 | 864 | 8.812.500 | 10 alloc, 14 idle | projetos, servicos, noc, suporte, cenpes-lde, qclabs-ketgpu, gsc, externos, cenpes-eng-marchenko, academico-cimatec, sgcc | 30 |
| `cpulongc` | 9 (`c255`–`c263`) | 324 | 3.384.000 | 8 alloc, 1 idle | servicos, projetos, noc, suporte, cenpes-lde, bull, academico-cimatec | 30 |

Características comuns: `State=UP`, `MaxTime=UNLIMITED`, `MaxNodes=UNLIMITED`, `DefMemPerNode=UNLIMITED`, `MaxMemPerNode=UNLIMITED`, `OverSubscribe=EXCLUSIVE`, `PreemptMode=OFF`, `AllowAccounts=ALL`, `AllowQos=ALL`, `Default=NO` (**não há partição padrão** — é obrigatório usar `-p`), `RootOnly=NO`.

Nós por partição:

| Partição | Nodelist | Estado atual por nó |
|---|---|---|
| `gputestc` | `c171`, `c174` | ambos `idle` |
| `gpulongc` | `c177, c183, c186, c189, c192, c195, c198, c201, c216, c219, c222, c225, c231, c234, c237, c240, c243, c246, c249, c264, c267, c270, c273, c279` | `alloc`: c177, c183, c186, c222, c231, c234, c237, c243, c246, c273 · `idle`: c189, c192, c195, c198, c201, c216, c219, c225, c240, c249, c264, c267, c270, c279 |
| `cpulongc` | `c255`–`c263` | `alloc`: c255–c262 · `idle`: c263 |

`c222` está adicionalmente em `ALLOCATED+RESERVED` — ver reserva em 2.5.

## 2.4 Nós de computação — tabela consolidada

Todos os 35 nós `c*` são homogêneos segundo o Slurm: `CPUAlloc` variável, `CPUTot=36`, `CPUEfctv=36`, `Sockets=2`, `CoresPerSocket=18`, `ThreadsPerCore=1`, `RealMemory=376000`, `TmpDisk=0`, `Weight=1`, `Arch=x86_64`, `Version=23.11.1-BullSequana.1.1`, `OS=Linux 4.18.0-477.27.1.el8_8.x86_64`.

| Nó | Categoria | Partição | Estado | CPUs | Memória (MB) | GPUs (Slurm) | GPUs (verificado) |
|---|---|---|---:|---:|---:|---|---|
| c171 | nó de computação | gputestc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c174 | nó de computação | gputestc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c177 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c183 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c186 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c189 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c192 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c195 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c198 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c201 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c216 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c219 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c222 | nó de computação | gpulongc | alloc+reserved | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c225 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c231 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c234 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c237 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c240 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c243 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c246 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c249 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c255 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | CPU-only (ver 02.6) |
| c256 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c257 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c258 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c259 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c260 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c261 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c262 | nó de computação | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c263 | nó de computação | cpulongc | idle | 36 | 376.000 | `(null)` | CPU-only (sondado) |
| c264 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c267 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c270 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c273 | nó de computação | gpulongc | alloc | 36 | 376.000 | `(null)` | NÃO VERIFICADO |
| c279 | nó de computação | gpulongc | idle | 36 | 376.000 | `(null)` | NÃO VERIFICADO |

Observação: `FreeMem` reportado por nó varia de 257.514 MB (c183) a 382.034 MB (c263) no momento da coleta — reflete memória em uso pelos jobs, não capacidade.

### Nós de login (cadastrados, fora de partições)

| Nó | Estado Slurm | CPUTot | RealMemory | Razão |
|---|---|---:|---:|---|
| login1 – login8 | `DOWN+NOT_RESPONDING` | 72 | 376.000 | `Not responding [slurm@2026-04-09T16:35:28]` |

## 2.5 Reserva ativa

| Campo | Valor |
|---|---|
| ReservationName | `reserva_hpcsi_c222` |
| Nós | `c222` (NodeCnt=1, CoreCnt=36) |
| Partição | `gpulongc` |
| Início / fim | 2026-11-25T16:20:37 → 2027-11-25T16:20:37 (365 dias) |
| Accounts | `hpcsi` |
| State | ACTIVE |
| Flags | `SPEC_NODES,MAGNETIC` |
| TRES | `cpu=36` |

## 2.6 Confirmação de hardware (sondagem via Slurm)

Sondagem autorizada com `srun -A cpa-ia -p cpulongc -N1 -n1` em `c263` (exit code 2 por `nvidia-smi` ausente):

| Item | Valor | Classificação |
|---|---|---|
| Hostname | `c263` | VERIFICADO |
| CPUs | 36, 1 thread/core, 2 sockets (18 cores cada) | VERIFICADO |
| NUMA | 2 nós (`0-17` e `18-35`) | VERIFICADO |
| Memória | 376 GiB | VERIFICADO |
| `nvidia-smi` | **ausente** (`command not found`) | VERIFICADO |
| `/usr/local/cuda*` | **ausente** | VERIFICADO |
| Aviso do Slurm | `Prolog hung on node c263` (job 799703) | VERIFICADO |

Sondagem anterior do mesmo usuário (job `797119`, `COMPLETED`, 9 s, arquivo `~/hw-probe/c263.txt`) registra para `c263`: Intel Xeon Gold 6240 @ 2.60 GHz, 2 sockets × 18 cores, 1 thread/core, AVX-512, 2 NUMA nodes, 376 GiB sem swap, `lspci` com matriz Matrox G200e, Intel X722 10GbE/1GbE e **Mellanox ConnectX-4 InfiniBand**, `enp61s0f0` 10.10.31.9/16 e `ib0` 10.20.31.9/16, disco local 892 G (80% usado).

## 2.7 O que não foi possível determinar

| Informação | Motivo | Classificação |
|---|---|---|
| Modelo e quantidade de GPUs nos 26 nós das partições `gpulongc`/`gputestc` | Conta `cpa-ia` não tem associação a essas partições; `srun` rejeita com `Invalid account or account/partition combination specified`. Nenhum GRES de GPU é exposto pelo Slurm. | NÃO DISPONÍVEL |
| Nó físico de cada `c*` (rack, CPU exata, placa-mãe) | Sem acesso direto; apenas metadados do Slurm | NÃO IDENTIFICADO |
| Topologia de rede entre nós | `scontrol show topology` retorna vazio (sem plugin de topologia configurado) | NÃO IDENTIFICADO |
| Fabricante/modelo dos nós de login 1–8 (exceto login5) | Sem acesso | NÃO IDENTIFICADO |
