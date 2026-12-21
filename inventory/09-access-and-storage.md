# 09 — Mecanismos de acesso e armazenamento

> Coleta: **2026-12-21**. Fontes: `ip`, `ip route`, `ibstat`, `df -hT`, `findmnt`, `lsblk`, `scontrol show node`, `scontrol show config`, `mount`.

## 9.1 Arquitetura de acesso

```text
Usuário (cliente SSH: 177.47.141.151)
        │
        │ SSH → 192.168.19.5:5203
        ▼
Nó de login: login5 (login1…login8 cadastrados)
        │  não execute jobs aqui
        │
        ▼
Slurm (controle em mngt0-2, backup de mngt0-1 DOWN)
        │
        ├── partição cpulongc   (9 nós c255–c263 · 324 CPUs)  ← autorizada à conta cpa-ia
        ├── partição gpulongc   (24 nós c171–c279 parcial · 864 CPUs)
        └── partição gputestc   (2 nós c171, c174 · 72 CPUs)
        │
        ▼
Nós de computação (c*) — 36 CPUs / 376.000 MB cada
        │
        ▼
Armazenamento compartilhado (NFSv4 + Lustre via InfiniBand)
```

## 9.2 Nós de login

| Nó | Função | Acesso observado |
|---|---|---|
| `login5` | Nó de login onde a sessão atual está | Sessão SSH ativa; 3 GPUs V100; CUDA 12.6 instalado |
| `login1`–`login4`, `login6`–`login8` | Demais nós de login | Apenas cadastro no Slurm (DOWN+NOT_RESPONDING); não acessados |

O nó de login **não** possui partição Slurm (`Partitions=` vazio) — não é alvo de jobs. É o ponto de submissão e onde estão os binários de Slurm (`/usr/bin/sbatch`, `srun`, `squeue`).

## 9.3 Sistemas de arquivos

| Tecnologia | Confirmado? | Evidência | Uso |
|---|---|---|---|
| **NFSv4** | SIM | `df -hT` / `mount` de `10.20.200.11:/export/*` | `/home/cimatec`, `/opt/share`, `/opt/fast`, `/home/petrobr` |
| **Lustre** | SIM | `df -hT` mostra `10.20.1.102@o2ib:10.20.1.103@o2ib:/cls01063/*` tipo `lustre` | `/scratch`, `/petrobr`, `/parceirosbr`, `/public` |
| BeeGFS | **não** | Nenhuma montagem | — |
| GPFS / Spectrum Scale | **não** | Nenhuma montagem | — |
| XFS local | SIM | `/` sobre LUKS + RAID1 | Sistema operacional |
| tmpfs | SIM | `/dev/shm`, `/run`, `/run/user/*` | — |

Não foi possível confirmar se há **home directory** em um ponto separado: `$HOME` é `/home/cimatec/william.vianna`, dentro do NFS `/home/cimatec`.

### Mapeamento de diretórios relevantes

| Diretório | Tipo | Evidência de acesso (nível do ponto de montagem) |
|---|---|---|
| `/home/cimatec/william.vianna` | NFSv4 | É o `$HOME` do usuário; acessível |
| `/home/cimatec` | NFSv4 | `-r` negado no ponto (62% usado) |
| `/scratch` | Lustre | `-r` negado no ponto (72% usado) |
| `/public` | Lustre | `-r` permitido |
| `/petrobr` | Lustre | `-r` negado |
| `/parceirosbr` | Lustre | `-r` negado |
| `/opt/share` | NFSv4 | `-r` permitido; contém módulos Lmod e software |
| `/opt/fast` | NFSv4 | `-r` permitido; 1% usado |
| `/home/petrobr` | NFSv4 | `-r` negado |

> Permissões foram testadas com `[ -r ]` no ponto de montagem; subpastas podem ter permissões distintas. A medição exata de cota não foi possível (`quota -s` vazia).

## 9.4 Armazenamento temporário

| Item | Valor |
|---|---|
| `TmpDisk` nos nós | `0` em todos os 43 nós (nenhum tmp local configurado no Slurm) |
| `/scratch` | Lustre 1009 T (72% usado) — destino recomendado para dados temporários, mas leitura negada ao usuário no ponto |
| `/dev/shm` | tmpfs 189 G em login5 |

## 9.5 Rede — tecnologias confirmadas

| Tecnologia | Confirmada em | Evidência |
|---|---|---|
| InfiniBand | **login5** e **c263** | `ibstat`: CA `mlx5_2` MT4115, porta Active, **100 Gb/s**; `lspci` em c263: Mellanox ConnectX-4 (MT27700) |
| IPoIB | baixo | `ib0` com 10.20.2.5/16 (login5) e 10.20.31.9/16 (c263) |
| RDMA | Provável (o2ib usado em montagens Lustre) | Montagem Lustre lista `10.20.1.102@o2ib:10.20.1.103@o2ib` |
| Ethernet 10GbE | `c263` (Intel X722) | `lspci` |
| Bonding LACP | `login5` | `bond0` sobre `ens1f0np0`+`ens1f1np1` |
| Ethernet 1GbE | `login5` (`enp1s0f0` → 10.12.2.5/16) | `ip` |

Não há **InfiniBand** confirmado nos demais 33 nós de computação — o Slurm não registra topologia (`scontrol show topology` vazio).

## 9.6 Mecanismos de submissão

| Mecanismo | Comando | Observação |
|---|---|---|
| Interativo | `srun -A cpa-ia -p cpulongc ...` | Verificado |
| Em lote | `sbatch script.slurm` | Requer `#SBATCH --partition=cpulongc` e `#SBATCH --account=cpa-ia` |
| Consulta | `sinfo`, `squeue`, `scontrol`, `sacct`, `sacctmgr` | Todos disponíveis |

Não foi identificado nenhum portal web (Open OnDemand, JupyterHub) ou API REST de submissão.

## 9.7 Resumo das limitações

| Item | Situação |
|---|---|
| Topologia física de racks/switches | NÃO IDENTIFICADO |
| Rede nos nós de computação fora de `c263` | NÃO IDENTIFICADO |
| Cotas de armazenamento por usuário | NÃO IDENTIFICADO (`quota` vazia) |
| Tipo de acesso (read/write) em subpastas | Só o nível do ponto de montagem foi testado |
| Portal institucional de submissão | NÃO IDENTIFICADO |
