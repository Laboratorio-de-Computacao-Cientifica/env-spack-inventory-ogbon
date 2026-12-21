# 04 — GPUs e ambiente NVIDIA

> Coleta: **2026-12-21T19:14**. Fontes: `nvidia-smi`, `nvidia-smi -L`, `nvidia-smi --query-gpu`, `ls /usr/local/cuda*`, `/usr/local/cuda-12.6/bin/nvcc --version`, `scontrol show node`, `scontrol show config`.

## 4.1 NVIDIA em `login5` (verificado)

| Item | Valor | Classificação |
|---|---|---|
| Driver NVIDIA | **560.35.03** | VERIFICADO |
| CUDA máximo suportado pelo driver | **12.6** | VERIFICADO |
| CUDA Toolkit instalado | `/usr/local/cuda-12.6` (links `/usr/local/cuda` e `/usr/local/cuda-12` → `12.6`) | VERIFICADO |
| NVCC | **12.6.77** (`Build cuda_12.6.r12.6/compiler.34841621_0`, Sep 12 2024) | VERIFICADO |
| `nvcc` no `PATH` | **NÃO** (comando não encontrado sem carregar o módulo ou usar o caminho absoluto) | VERIFICADO |
| `CUDA_HOME` / `CUDA_PATH` | vazias | VERIFICADO |
| `LD_LIBRARY_PATH` | vazia | VERIFICADO |
| MIG | desabilitado (`N/A`) | VERIFICADO |

### GPUs em login5

| GPU | Modelo | Memória | Compute Capability | PCI Bus ID | UUID |
|---:|---|---:|---|---|---|
| 0 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:5E:00.0` | `GPU-07fca61e-77b9-094b-0dc5-b0c09aa02a27` |
| 1 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:86:00.0` | `GPU-a27fb709-4737-57b7-b2f5-78b43e5e506d` |
| 2 | Tesla V100-PCIE-32GB | 32.768 MiB | 7.0 | `00000000:AF:00.0` | `GPU-fc31eff9-25fc-e522-3621-2f50d9ca9e06` |

**Total em login5: 3 × Tesla V100-PCIE-32GB (3 × 32 GB = 96 GB de memória de GPU).**

Estado no momento da coleta: potência 24–25 W / 250 W, temperatura 25–26 °C, utilização 0%, persistência `On`. Processos usando GPU 0: Xorg (73 MiB) e gnome-shell (104 MiB) — uso de console gráfico, não de compute.

Potência máxima registrada: 250 W por GPU. `nvidia-smi` reporta `N/A` para o campo Fan (GPU Tesla de datacenter sem ventoinha própria).

## 4.2 GPUs nos nós de computação — NÃO VERIFICADO

| Item | Situação |
|---|---|
| Partições chamadas `gpulongc` (24 nós) e `gputestc` (2 nós) | VERIFICADO que existem e são anunciadas como GPU pelo nome |
| GRES `gpu` registrado no Slurm | **NENHUM** — `Gres=(null)` em todos os 43 nós; `CfgTRES` só tem `cpu` e `mem`; `sinfo -o "%N %G"` retorna `(null)` |
| Modelo/quantidade de GPU nos 26 nós `gpu*` | **NÃO DISPONÍVEL** |
| GPU em `c263` (partição `cpulongc`) | **NENHUMA** — `nvidia-smi` ausente; sem `/usr/local/cuda*` |

### Motivo do bloqueio

A conta `cpa-ia` só tem associação Slurm à partição `cpulongc`. Submissões às partições GPU são rejeitadas:

```text
srun -A cpa-ia -p gputestc -N1 -n1 ... → Unable to allocate resources: Invalid account or account/partition combination specified
srun -A cpa-ia -p gpulongc -N1 -n1 ... → Unable to allocate resources: Invalid account or account/partition combination specified
```

A conta padrão `none` da associação tem `MaxTRES=cpu=0,node=0` e é bloqueada por `AssocMaxSubmitJobLimit`. Portanto **nenhuma** submissão por `william.vianna` consegue alcançar um nó GPU, nem por `-A cpa-ia` nem pela conta default.

Para verificar o modelo de GPU dos nós `gpulongc`/`gputestc` é necessário, alternativamente:
1. Liberar associação de `cpa-ia` (ou outra conta) para `gpulongc`/`gputestc`; ou
2. Executar a sonda (`nvidia-smi -L`) submetida por um usuário/conta já autorizado; ou
3. Exigir que o administrador registre a GRES de GPU no Slurm (`GresType=gpu`, `Gres=gpu:<modelo>:<n>` por nó), o que hoje não existe.

## 4.3 Distinção CUDA × Driver × NVCC × Runtime

| Camada | Versão em login5 | Observação |
|---|---|---|
| Driver NVIDIA | 560.35.03 | Posiciona o nó no nível "CUDA 12.6 suportado" |
| CUDA máximo do driver | 12.6 | Teto, não versão instalada |
| CUDA Toolkit | 12.6 | Instalado em `/usr/local/cuda-12.6` |
| NVCC (compilador CUDA) | 12.6.77 | Presente no toolkit, fora do `PATH` |
| CUDA Runtime | 12.6 (libcudart do toolkit) | Inferido da presença do toolkit — **HIPÓTESE**, não carregado/verificado via `ldconfig` |

O `nvidia-smi` sozinho **não** comprova a instalação do CUDA Toolkit; a presença do toolkit foi confirmada por `/usr/local/cuda-12.6` e pela execução de `nvcc --version`.

## 4.4 Bibliotecas e ferramentas NVIDIA via módulos

Módulos disponíveis (ver 08-software-stack.md) relevantes para GPU e aceleração:

| Módulo | Versão |
|---|---|
| `nvhpc` | 24.11 |
| `nvhpc-byo-compiler` | 24.11 |
| `nvhpc-nompi` | 24.11 |
| `nvhpc-hpcx` | 24.11 |
| `nvhpc-hpcx-cuda12` | 24.11 (default) |
| `ucx` | 1.20.0-cuda-12.6 |
| `ucc` | 1.7.0-ucx-1.20.0-cuda-12.6 |
| `gdrcopy` | 2.5.2 |
| `openmpi/4.1.8/gcc/ucx-1.20.0-gcc-8.5.0-cuda-12.6` | 4.1.8 (variante CUDA) |
| `openmpi/5.0.10/gcc/ucx-1.20.0-gcc-8.5.0-cuda-12.6` | 5.0.10 (variante CUDA) |

Diretórios acessíveis em `/opt/share/nvidia`: `hpc_sdk`, `tar_files`. `dcgm-exporter` existe em `/opt/share` mas **não foi possível ler** (permissão negada).

Não foram encontrados módulos de `cudnn`, `nccl` ou de `nvidia-smi` isol precipitatedos na saída filtrada do `module avail`.

## 4.5 Limitações e anonimização

- Os UUIDs das GPUs são identificadores técnicos; foram mantidos por serem úteis para rastreabilidade de jobs, mas não são dados pessoais.
- Nenhum modelo de GPU dos nós de computação foi inventado ou inferido a partir do nome da partição.
- O campo `CUDA Runtime` está marcado como HIPÓTESE; verificação direta (carregar o toolkit e compilar) não foi executada.
