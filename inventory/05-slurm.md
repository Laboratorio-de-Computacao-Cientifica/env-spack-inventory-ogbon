# 05 — Inventário do Slurm

> Coleta: **2026-12-21T19:13–19:18**. Fontes: `sinfo --version`, `scontrol --version`, `sinfo`, `sinfo -Nel`, `sinfo -s`, `scontrol show config`, `scontrol show partition`, `scontrol show node`, `scontrol ping`, `scontrol show reservation`, `squeue`, `sacct`.

## 5.1 Versão e estado do controlador

| Item | Valor | Classificação |
|---|---|---|
| Versão Slurm | **23.11.1-BullSequana.1.1** (distribuição Bull Sequana) | VERIFICADO |
| `sinfo --version` | `slurm 23.11.1-BullSequana.1.1` | VERIFICADO |
| `scontrol --version` | `slurm 23.11.1-BullSequana.1.1` | VERIFICADO |
| ClusterName | `ogbon` | VERIFICADO |
| SlurmctldHost[0] | `mngt0-1` — **DOWN** | VERIFICADO |
| SlurmctldHost[1] | `mngt0-2` — **UP** (ativo) | VERIFICADO |
| Comandos disponíveis | `sinfo`, `scontrol`, `squeue`, `sacct`, `sacctmgr`, `sbatch`, `srun` em `/usr/bin` | VERIFICADO |

```text
$ scontrol ping
Slurmctld(primary) at mngt0-1 is DOWN
Slurmctld(backup) at mngt0-2 is UP
```

## 5.2 Configuração (parâmetros visíveis ao usuário)

| Parâmetro | Valor |
|---|---|
| `AccountingStorageType` | `accounting_storage/slurmdbd` |
| `SelectType` | `select/cons_tres` |
| `SelectTypeParameters` | `CR_CORE,CR_CORE_DEFAULT_DIST_BLOCK` |
| `SchedulerType` | `sched/backfill` |
| `PriorityType` | `priority/multifactor` |
| `GresTypes` | `gpu` |
| `MpiDefault` | `(null)` |
| `DefMemPerNode` | `UNLIMITED` |
| `MaxJobCount` | `10000` |
| `EnforcePartLimits` | `NO` |
| `PropagateResourceLimits` | `ALL` |
| `ProctrackType` | `proctrack/cgroup` |
| `TaskPlugin` | `task/cgroup,task/affinity` |
| `TaskPluginParam` | `autobind=threads` |

Nenhuma política de `MaxJobCount` por usuário é visível, mas a associação concede apenas a conta `cpa-ia` e a partição `cpulongc` (ver `06-user-access.md`).

## 5.3 Partições

| Partição | Nós | CPUs | Memória (MB) | Estado | Timelimit | Prioridade | `AllowGroups` |
|---|---:|---:|---:|---|---|---:|---|
| `gputestc` | 2 | 72 | 752.000 | UP | infinite | 1 | servicos, projetos, noc, suporte |
| `gpulongc` | 24 | 864 | 8.812.500 | UP | infinite | 30 | projetos, servicos, noc, suporte, cenpes-lde, qclabs-ketgpu, gsc, externos, cenpes-eng-marchenko, academico-cimatec, sgcc |
| `cpulongc` | 9 | 324 | 3.384.000 | UP | infinite | 30 | servicos, projetos, noc, suporte, cenpes-lde, bull, academico-cimatec |

Todas: `Default=NO` (partição obrigatória na submissão), `AllowAccounts=ALL`, `AllowQos=ALL`, `MaxNodes=UNLIMITED`, `MaxMemPerNode=UNLIMITED`, `OverSubscribe=EXCLUSIVE`, `PreemptMode=OFF`.

Detalhes completos em `02-cluster-topology.md`.

## 5.4 Nós — estados

| Estado | Quantidade | Nós |
|---|---:|---|
| `allocated` | 18 | c177, c183, c186, c222, c231, c234, c237, c243, c246, c255–c262, c273 |
| `idle` | 17 | c171, c174, c189, c192, c195, c198, c201, c216, c219, c225, c240, c249, c263, c264, c267, c270, c279 |
| `DOWN+NOT_RESPONDING` | 8 | login1–login8 |
| `mixed`, `drain`, `down`, `fail` | 0 | — |

- `c222` está `ALLOCATED+RESERVED` (reserva `reserva_hpcsi_c222`, conta `hpcsi`, até 2027-11-25).
- Os nós `login*` estão `DOWN+NOT_RESPONDING` porque não executam `slurmd` — são pontos de acesso, não alvo de jobs.

## 5.5 Políticas identificáveis

| Política | Valor | Origem |
|---|---|---|
| Submissão padrão | Sem partição padrão — `-p` obrigatório | `Default=NO` em todas |
| QoS | apenas `normal` é usada pela associação do usuário | `sacctmgr` |
| QOS disponíveis no cluster | `normal` (prio 100), `nodelimit…` (100), `low` (10), `monthly_2…` (0) | `sacctmgr show qos` |
| Conta do usuário | `cpa-ia` (associação à partição `cpulongc`) + conta `none` (bloqueada) | `sacctmgr` |
| Limite da conta | `GrpTRES=node=4` para a conta `cpa-ia` (agregado) | `sacctmgr` |
| Reservas | 1 ativa (`reserva_hpcsi_c222`) | `scontrol show reservation` |
| Topologia de rede Slurm | Não configurada (`scontrol show topology` vazio) | `scontrol` |
| TRES disponíveis | cpu, mem, energy, node, billing, fs, vmem, pages, usage | `sacctmgr show tres` |

## 5.6 Jobs no momento da coleta

`qqueue -u william.vianna`: **nenhum job**.

`squeue` global: **9 jobs**, todos de outros usuários:

| JOBID | Partição | Nome | Usuário | Estado | CPUs | Nós | Nodelist / Razão |
|---:|---|---|---|---|---:|---:|---|
| 797171 | cpulongc | viv_prod | julio.meneghini | PD | 288 | 8 | (Dependency) |
| 797146 | cpulongc | viv_prod | julio.meneghini | R | 288 | 8 | c[255-262] |
| 798845 | gpulongc | piata-teste | andre.wyzykowski | PD | 36 | 1 | (Dependency) |
| 798844 | gpulongc | piata-teste | andre.wyzykowski | PD | 36 | 1 | (Dependency) |
| 798843 | gpulongc | piata-teste | andre.wyzykowski | PD | 36 | 1 | (Dependency) |
| 798842 | gpulongc | piata-fundir-glimmer | andre.wyzykowski | PD | 36 | 1 | (Dependency) |
| 798846 | gpulongc | piata-teste | andre.wyzykowski | PD | 36 | 1 | (Dependency) |
| 793954 | gpulongc | alloc_c222_1ano | andre.wyzykowski | R | 36 | 1 | c222 |
| 798813 | gpulongc | piata-treino-qwen4 | andre.wyzykowski | R | 108 | 3 | c[177,183,186] |

## 5.7 Histórico da conta (dezembro/2026)

| JobID | Nome | Partição | Estado | Elapsed |
|---:|---|---|---|---|
| 797118 | hw-probe | cpulongc | COMPLETED | 00:00:09 |
| 797119 | hw-probe | cpulongc | COMPLETED | 00:00:09 |
| 799219 | gpu_probe | cpulongc | CANCELLED+ | 00:00:00 |
| 799291 | gpu_probe | cpulongc | CANCELLED+ | 00:00:00 |
| 799335 | hpc_bench+ | cpulongc | CANCELLED+ | 00:00:00 |
| 799356 | hpc_bench+ | cpulongc | CANCELLED+ | 00:00:00 |
| 799510 | mini_probe | cpulongc | CANCELLED+ | 00:00:00 |
| 799703 | (srun desta coleta) | cpulongc | (exit 2 — nvidia-smi ausente) | ~00:00:01 |

Os jobs `gpu_probe`, `hpc_bench+` e `mini_probe` foram cancelados sem executar — sintoma coerente com o bloqueio de submissão às partições GPU descrito em `06-user-access.md`.

## 5.8 Comandos úteis verificados neste cluster

```bash
sinfo                                   # partições e estados
sinfo -Nel                              # nós com CPU/memória/estados
sinfo -N -o "%N %P %t %c %m %G"        # GRES (mostra (null) aqui)
scontrol show node c263                 # detalhe de um nó
scontrol show partition cpulongc        # detalhe de uma partição
scontrol ping                           # estado dos controladores
squeue -u "$USER"                       # jobs do usuário
sacct -u "$USER" --starttime today      # histórico do dia
sacctmgr show assoc where user="$USER"  # associações/limites
scontrol show reservation               # reservas
```

## 5.9 Limitações

| Item | Situação |
|---|---|
| Peso dos fatores de prioridade | Não visíveis ao usuário (config do slurmctld) |
| Limites por QOS | Campos `MaxJobsPerUser`/`MaxWall` vazios na saída de `sacctmgr show qos` |
| Logs do slurmctld | Sem acesso |
| Razão exata de `login*` estarem DOWN | Registrada como `Not responding [slurm@2026-04-09T16:35:28]`; causa administrativa não determinável pelo usuário |
| Topologia de rede | Não configurada no Slurm |
