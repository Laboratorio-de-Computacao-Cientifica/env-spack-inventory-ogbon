# HANDOFF — Inventário do cluster HPC OGBON

> Última atualização: **2026-12-21 19:30 (-03:00)**
> Estado geral: **inventário completo em v1.0**, não commitado.
> Sessão/agente: GitHub Copilot (modo `00 Orquestrador HPC`) · Nó de trabalho: `login5`
> Idioma: português (pt-BR)

## 1. Identificação

- Repositório local: `/home/cimatec/william.vianna/env-spack/env-spack-inventory-ogbon`
- Branch: `main` (HEAD `406c3b7`), `origin/main` remoto
- Responsável: William da Silva Vianna (`william.vianna`, uid 9763)
- Cluster inventariado: **OGBON** (`ClusterName=ogbon`) — **não** é o HPC Escola de Sagres
- Gerenciador: Slurm 23.11.1-BullSequana.1.1 · SO: RHEL 8.8

## 2. Objetivo do usuário

Implementar `docs/memorial.md`: levantamento técnico do cluster HPC OGBON,
produzindo `README.md` + inventário, diagramas, figuras, dados e relatório,
com autorização explícita para executar comandos Slurm a fim de obter os dados.

## 3. Requisitos originais (memorial) e status

| Etapa | Status | Artefato |
|---|---|---|
| 1 — Sessão atual | CONCLUÍDO | `inventory/01-session.md` |
| 2 — Arquitetura do cluster | CONCLUÍDO | `inventory/02-cluster-topology.md` |
| 3 — Caracterização dos nós | CONCLUÍDO (parcial por falta de acesso) | `inventory/03-node-details.md` |
| 4 — GPUs e ambiente NVIDIA | CONCLUÍDO (parcial: GPUs dos nós `gpu*` = NÃO DISPONÍVEL) | `inventory/04-nvidia-gpu.md` |
| 5 — Inventário do Slurm | CONCLUÍDO | `inventory/05-slurm.md` |
| 6 — Recursos da conta atual | CONCLUÍDO | `inventory/06-user-access.md` |
| 7 — Spack | CONCLUÍDO | `inventory/07-spack.md` |
| 8 — Outros softwares | CONCLUÍDO | `inventory/08-software-stack.md` |
| 9 — Acesso e armazenamento | CONCLUÍDO | `inventory/09-access-and-storage.md` |
| 10 — Organização do projeto | CONCLUÍDO | estrutura criada |
| 11 — Script de inventário | CONCLUÍDO e executado | `scripts/inventory.sh` (60 saídas em `data/raw/`) |
| 12 — Diagramas Mermaid | CONCLUÍDO (6 diagramas) | `diagrams/*.mmd` |
| 13 — Figuras SVG | CONCLUÍDO (4 SVG) | `images/*.svg` |
| 14 — README.md | CONCLUÍDO (1.044 linhas, 18 seções, 6 blocos Mermaid) | `README.md` |
| 15 — Relatório consolidado | CONCLUÍDO | `reports/inventory-summary.md` |
| 16 — Validação | CONCLUÍDO | ver seção 6 |
| 17 — Relatório final ao usuário | PENDENTE | a entregar nesta sessão |

## 4. Decisões técnicas registradas

| Decisão | Motivo |
|---|---|
| `data/raw/` adicionado ao `.gitignore` | Saída bruta regenerável por `scripts/inventory.sh`; 60 arquivos por execução |
| `scripts/make-data.sh` criado além do memorial | Memorial pede `data/*.json`; script os gera a partir do Slurm (somente leitura) |
| `data/*.json` derivados do Slurm em tempo de execução | Evita valores escritos à mão; garante reexecução |
| `scripts/make-data.sh` usa `subprocess.Popen` | Python do cluster é **3.6** — `subprocess.run(capture_output=...)` não existe |
| Sondagem `srun -A cpa-ia -p cpulongc` executada | Autorizada pelo usuário; confirmou hardware e ausência de GPU em `c263` |
| Sondagem `srun -A cpa-ia -p gpulongc/gputestc` tentada | Rejeitada pelo Slurm — registrada como evidência do bloqueio, não repetida |
| GPUs dos nós `gpu*` marcadas **NÃO DISPONÍVEL** | Não verificado; nenhum modelo inferido do nome da partição |
| CUDA Runtime marcado `HIPÓTESE:` | Inferido da presença do toolkit; não carregado/verificado |
| SVG escritos à mão | `mmdc` ausente no cluster; SVG vetorial direto atende o memorial |

## 5. Dados-chave verificados (2026-12-21)

| Item | Valor |
|---|---|
| Nós cadastrados no Slurm | 43 (35 computação + 8 login) |
| Partições | 3 — `cpulongc` (9 nós/324 CPUs), `gpulongc` (24/864), `gputestc` (2/72) |
| CPUs de computação | 1.260 (36 por nó, 1 thread/core) |
| Memória por nó | 376.000 MB (TRES total 12.948.500 MB) |
| GPUs no Slurm (GRES) | **0** — `Gres=(null)` em todos os 43 nós |
| GPUs em `login5` | 3 × Tesla V100-PCIE-32GB (CC 7.0) |
| Driver / CUDA / NVCC | 560.35.03 / 12.6 (`/usr/local/cuda-12.6`) / 12.6.77 (fora do `PATH`) |
| Conta do usuário | `cpa-ia` (QOS `normal`, `GrpTRES=node=4`), autorizada só em `cpulongc` |
| Conta default | `none` — `MaxTRES=cpu=0,node=0` → `AssocMaxSubmitJobLimit` |
| Controladores | `mngt0-1` DOWN · `mngt0-2` UP |
| Nós de login no Slurm | 8 × `DOWN+NOT_RESPONDING` |
| Spack | apenas clone pessoal `~/spack` (1.3.0.dev0), 0 pacotes, 0 ambientes |
| Lmod | 8.7.49, 239 módulos, nenhum carregado |
| Rede | InfiniBand 100 Gb/s (`mlx5_2`), IPoIB `10.20.0.0/16`, `bond0` `192.168.19.0/24` |
| Armazenamento | NFSv4 `10.20.200.11` (4 mounts) + Lustre `cls01063` via `@o2ib` (4 mounts, 1009 T) |

## 6. Validações executadas

| Validação | Resultado |
|---|---|
| `scripts/inventory.sh` executado | 60 arquivos em `data/raw/20261221-193012/`, `00-limitations.log` sem `[AUSENTE]` |
| `scripts/make-data.sh data` executado | `OK: 35 nós, 3 partições -> data` |
| JSON parse | 5/5 arquivos válidos (`nodes`, `partitions`, `gpus`, `software`, `inventory-summary`) |
| XML dos SVG | 4/4 válidos (`ElementTree.parse`) |
| Links internos do README | 18 âncoras + 6 `.mmd` + 4 `.svg` + `reports/` + `LICENSE`, todos existentes |
| Blocos Mermaid no README | 6 |
| Contagem de nós | 43 no `scontrol`, 35 no `sinfo -h -N` (login fora de partição) |
| Cross-check conta | `sacctmgr show assoc` confirma só `cpa-ia`/`cpulongc` |
| `git diff --check` | pendente de rodar antes do commit |

## 7. Arquivos criados/alterados nesta sessão

| Arquivo | Papel |
|---|---|
| `README.md` | **produto principal** — 18 seções, 6 Mermaid, 4 SVG, tabelas, exemplos |
| `inventory/01-session.md` … `09-access-and-storage.md` | 9 documentos de inventário |
| `diagrams/*.mmd` (6) | arquitetura, nós, partições, acesso, software, fluxo |
| `images/*.svg` (4) | overview, resources, software-stack, workflow |
| `data/*.json` (5) | nodes, partitions, gpus, software, inventory-summary |
| `data/raw/20261221-193012/` (60) | saída bruta do `inventory.sh` — **gitignored** |
| `scripts/inventory.sh` | coleta somente-leitura (60 arquivos) |
| `scripts/make-data.sh` | gera `data/*.json` a partir do Slurm (Python 3.6 compatível) |
| `reports/inventory-summary.md` | relatório consolidado (10 seções) |
| `.gitignore` | acrescentada linha `data/raw/` |
| `HANDOFF.md` | este arquivo (reescrito para o inventário) |

**Não alterado:** `docs/memorial.md`, `AGENTS.md`, `LICENSE`, `.agents/`, `.github/`.

## 8. Pendências

| ID | Pendência | Observação |
|---|---|---|
| P-101 | `git add` + commit do inventário | Aguarda pedido explícito do usuário (regra do repo) |
| P-102 | Enviar o commit (`git push`) | Idem |
| P-103 | `git diff --check` antes do commit | Não executado ainda |
| P-104 | Verificar GPUs dos 26 nós `gpulongc`/`gputestc` | Bloqueado: conta `cpa-ia` sem associação; requer liberação administrativa |
| P-105 | Solicitar registro da GRES de GPU no Slurm | Hoje `Gres=(null)` em todos os nós → `--gres=gpu` inviável |
| P-106 | Investigar `mngt0-1` DOWN e `login1`–`login8` NOT_RESPONDING | Requer ação administrativa |
| P-107 | Hardware dos 34 nós `c*` além de `c263` | Requer sondagem autorizada na partição |
| P-108 | `pip list` para pacotes Python científicos | Não executado — fora do escopo desta rodada |
| P-109 | Conversões SVG → PNG/PDF (se desejado para publicação) | `mmdc`/ferramentas ausentes no cluster |

## 9. Próximo agente e próxima ação

- **Próximo agente:** `60-documentador-tecnico` (revisão editorial do README e
  eventual geração de PDF) ou `00-orquestrador-hpc` (encerramento e commit).
- **Próxima ação concreta:** apresentar o relatório final ao usuário (memorial,
  etapa 17) e, se solicitado, executar `git add` + commit do inventário.
- **Gate aplicável:** commit/push exigem pedido explícito do usuário.
- **Bloqueio conhecido:** `srun`/`sbatch` em `gpulongc`/`gputestc` retorna
  `Invalid account or account/partition combination specified`; sem `-A cpa-ia`
  retorna `AssocMaxSubmitJobLimit`.

## 10. Verificação rápida do estado

```bash
git status --short
ls inventory diagrams images data reports scripts
bash scripts/make-data.sh data
./scripts/inventory.sh            # grava em data/raw/<timestamp>/
```

## 11. Histórico

| Data | Estado |
|---|---|
| 2026-12-19 | Sonda de hardware em `c263` (job `797119`), primeiro inventário de nós/partições (em `~/inventario5`) |
| 2026-12-15 | HANDOFF anterior — projeto `skills-agents` (8 agentes HPC, skills), substituído por este |
| 2026-12-21 19:13–19:30 | **v1.0** — inventário completo do cluster OGBON a partir de `login5` |
