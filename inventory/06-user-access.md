# 06 — Recursos acessíveis pela conta atual

> Coleta: **2026-12-21T19:15–19:18**. Fontes: `id`, `sacctmgr show assoc`, `scontrol show partition`, `srun` (testes), `sacct`, `squeue`.

## 6.1 Identidade da conta

| Item | Valor | Classificação |
|---|---|---|
| Usuário | `william.vianna` (uid 9763) | VERIFICADO |
| Grupos Linux | `william.vianna`, `projetos` (4138), `cpa-ia` (9709) | VERIFICADO |
| Conta Slurm | `cpa-ia` (Org `projetos`) | VERIFICADO |
| Conta adicional | `none` (associação default do usuário) | VERIFICADO |
| Cluster | `ogbon` | VERIFICADO |
| QOS da associação | `normal` (default) | VERIFICADO |
| Partição autorizada | **`cpulongc`** (somente) | VERIFICADO |
| Limite agregado da conta `cpa-ia` | `GrpTRES=node=4` | VERIFICADO |
| Limite da conta `none` | `MaxTRES=cpu=0,node=0` → bloqueia submissão (`AssocMaxSubmitJobLimit`) | VERIFICADO |

```
$ sacctmgr -P show associations where user=william.vianna \
    format=Cluster,Account,User,Partition,QOS
ogbon|none|william.vianna||normal
ogbon|cpa-ia|william.vianna|cpulongc|normal
```

## 6.2 Cluster global × acesso da conta

| Recurso | Cluster global (verificado) | Acesso da conta (`william.vianna`) | Situação |
|---|---|---|---|
| Nós de CPU (`cpulongc`) | 9 | 9 (partição autorizada) | **AUTORIZADO** |
| Nós GPU (`gpulongc`) | 24 | 0 | **NÃO AUTORIZADO** |
| Nós GPU (`gputestc`) | 2 | 0 | **NÃO AUTORIZADO** |
| CPUs em `cpulongc` | 324 | 324 | Autorizado |
| CPUs em `gpulongc` | 864 | 0 | Não autorizado |
| CPUs em `gputestc` | 72 | 0 | Não autorizado |
| GPUs (Slurm GRES) | 0 | 0 | Nenhuma exposta |
| GPUs verificadas em login5 | 3 (V100) | 3 (no nó de login) | Fora do Slurm |
| Partições | 3 | 1 | `cpulongc` |
| Conta | `cpa-ia` | 1 associação | `GrpTRES=node=4` |

## 6.3 Evidência do bloqueio

```text
$ srun -A cpa-ia -p cpulongc -N1 -n1 -t 00:02:00 bash -c 'hostname; lscpu | ...'
srun: job 799703 queued and waiting for resources
srun: job 799703 has been allocated resources
srun: Prolog hung on node c263
c263
CPU(s):              36
Thread(s)/core:      1
NUMA node0/1:        0-17 / 18-35
Mem:                 376 GiB
nvidia-smi:          command not found
/usr/local/cuda*:    No such file or directory
srun: error: c263: task 0: Exited with exit code 2
```

```text
$ srun -A cpa-ia -p gputestc -N1 -n1 -t 00:01:00 hostname
srun: error: Unable to allocate resources: Invalid account or account/partition combination specified

$ srun -A cpa-ia -p gpulongc -N1 -n1 -t 00:01:00 hostname
srun: error: Unable to allocate resources: Invalid account or account/partition combination specified

$ srun -p cpulongc -N1 -n1 -t 00:01:00 true    # sem -A explícito → conta default 'none'
srun: error: AssocMaxSubmitJobLimit
srun: error: Unable to allocate resources: Job violates accounting/QOS policy (job submit limit, user's size and/or time limits)
```

**Conclusão:** o usuário só consegue executar trabalhos na partição `cpulongc`, e apenas informando `-A cpa-ia` explicitamente. Sem `-A`, a conta `none` (default) bloqueia por `AssocMaxSubmitJobLimit`.

## 6.4 O que a conta pode efetivamente usar

| Capacidade | Status |
|---|---|
| Submeter jobs a `cpulongc` com `-A cpa-ia` | **SIM** (verificado: job 799703 alocado em `c263`) |
| Submeter jobs a `gpulongc` / `gputestc` | **NÃO** — `Invalid account or account/partition combination specified` |
| Submeter jobs sem `-A` | **NÃO** — `AssocMaxSubmitJobLimit` |
| Consultar `sinfo`, `scontrol`, `squeue`, `sacct`, `sacctmgr` | **SIM** (leitura) |
| Ler `nvidia-smi` em `login5` | **SIM** (3 × V100 visíveis) |
| Compilar CUDA em `login5` | **SIM** via `/usr/local/cuda-12.6/bin/nvcc` (fora do `PATH`) |
| Acessar `/home/cimatec` | Teste de leitura no ponto de montagem: **NÃO** |
| Acessar `/scratch` | **NÃO** (no ponto de montagem) |
| Acessar `/public`, `/opt/share`, `/opt/fast` | **SIM** |

## 6.5 Não verificável pela conta

| Item | Motivo |
|---|---|
| GPUs dos nós `gpulongc`/`gputestc` | Sem associação a essas partições |
| Hardware dos 8 nós `c255`–`c262` | Permanentemente alocados a jobs alheios no momento da coleta |
| Limites exatos de QOS | Campos não expostos pelo `sacctmgr` |
| Cotas de armazenamento | `quota -s` retornou vazia; sem sistema de cota visível |
| Melhor janela de agendamento | Requer observação prolongada (fora do escopo deste levantamento) |

## 6.6 Recomendações (sem executar)

1. Solicitar ao administrador a liberação de associação `cpa-ia` → `gpulongc`/`gputestc`, ou a criação de uma conta com acesso a essas partições.
2. Solicitar que a GRES `gpu` seja registrada no Slurm para os nós GPU (`Gres=gpu:tesla_v100_32gb:3` por exemplo), pois hoje `Gres=(null)` em todos os nós — impossível pedir `--gres=gpu:1`.
3. Verificar o motivo de `mngt0-1` estar DOWN e de `login1`–`login8` estarem `NOT_RESPONDING`.
