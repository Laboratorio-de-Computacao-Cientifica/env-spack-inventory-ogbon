# Relatório consolidado — Cluster OGBON

> Levantamento: **2026-12-21, 19:13–19:28 (-03:00)** · Nó de coleta: `login5` · Usuário: `william.vianna`
> Natureza: somente leitura (exceto uma sondagem `srun` autorizada pelo usuário, em `c263`, e um teste de submissão negado pelo Slurm).

## 1. Resumo da infraestrutura

O **cluster OGBON** roda **Slurm 23.11.1-BullSequana.1.1** (`ClusterName=ogbon`) sobre **Red Hat Enterprise Linux 8.8** (kernel 4.18.0-477.27.1.el8_8.x86_64). O controlador primário `mngt0-1` está **DOWN**; o backup `mngt0-2` está **UP** e é quem responde. São **43 nós cadastrados** no Slurm: **35 nós de computação** distribuídos em **3 partições** e **8 nós de login** (`login1`–`login8`, todos `DOWN+NOT_RESPONDING`, fora de partições).

| Indicador | Valor |
|---|---:|
| Nós cadastrados no Slurm | 43 |
| Nós de computação | 35 |
| Nós de login | 8 |
| Partições | 3 |
| CPUs de computação | 1.260 |
| Memória de computação (TRES Slurm) | 12.948.500 MB |
| GPUs anunciadas no Slurm (GRES) | **0** |
| GPUs verificadas em `login5` | 3 × Tesla V100-PCIE-32GB |

## 2. Nós identificados

| Partição | Nós | CPUs | Memória (MB) | Estado | Timelimit | Autorizada à conta? |
|---|---:|---:|---:|---|---|---|
| `cpulongc` | 9 | 324 | 3.384.000 | 8 alloc, 1 idle | infinite | **SIM** (conta `cpa-ia`) |
| `gpulongc` | 24 | 864 | 8.812.500 | 10 alloc, 14 idle | infinite | NÃO |
| `gputestc` | 2 | 72 | 752.000 | 2 idle | infinite | NÃO |

Todos os 35 nós `c*` são homogêneos pelos metadados do Slurm: `CPUTot=36`, `Sockets=2`, `CoresPerSocket=18`, `ThreadsPerCore=1`, `RealMemory=376000`, `TmpDisk=0`, `Arch=x86_64`, Slurm `23.11.1-BullSequana.1.1`.

### Tabela comparativa dos nós

| Nó | Partição | Estado | CPUs | Memória (MB) | GRES | Hardware verificado |
|---|---|---|---:|---:|---|---|
| c171, c174 | gputestc | idle | 36 | 376.000 | `(null)` | não sondado |
| c177, c183, c186, c222, c231, c234, c237, c243, c246, c273 | gpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c189, c192, c195, c198, c201, c216, c219, c225, c240, c249, c264, c267, c270, c279 | gpulongc | idle | 36 | 376.000 | `(null)` | não sondado |
| c255–c262 | cpulongc | alloc | 36 | 376.000 | `(null)` | não sondado |
| c263 | cpulongc | idle | 36 | 376.000 | `(null)` | Xeon Gold 6240, 1 thread/core, 2 NUMA, 376 GiB, sem swap, **sem GPU** |
| login1–login8 | — | DOWN+NOT_RESPONDING | 72 | 376.000 | `(null)` | `login5`: 72 CPUs, 376 GiB, 3 × V100 |

Reserva ativa: `reserva_hpcsi_c222` (nó `c222`, partição `gpulongc`, conta `hpcsi`, 2026-11-25 → 2027-11-25, `SPEC_NODES,MAGNETIC`).

## 3. Recursos de CPU

- **1.260 CPUs** de computação (36 por nó × 35 nós).
- Modelo verificado em `c263` e `login5`: **Intel Xeon Gold 6240 @ 2.60 GHz** (2 sockets × 18 cores, AVX-512, 2 NUMA nodes).
- Nós de computação: **1 thread por núcleo** (Hyper-Threading desligado). Nó de login: **2 threads por núcleo** (72 CPUs lógicas).
- `SelectTypeParameters = CR_CORE,CR_CORE_DEFAULT_DIST_BLOCK`, `SchedulerType = sched/backfill`.

## 4. Recursos de GPU

| Item | Situação |
|---|---|
| GPUs em `login5` (verificado) | **3 × Tesla V100-PCIE-32GB**, 32.768 MiB cada, compute capability 7.0, PCI `00000000:5E:00.0`, `:86:00.0`, `:AF:00.0` |
| Driver NVIDIA | **560.35.03** |
| CUDA Toolkit | **12.6** em `/usr/local/cuda-12.6` |
| NVCC | **12.6.77** (fora do `PATH`) |
| GPUs nos 26 nós das partições `gpulongc`/`gputestc` | **NÃO VERIFICADO** |
| GRES de GPU no Slurm | **NENHUMA** (`Gres=(null)` nos 43 nós) |

`GresTypes=gpu` está ativo no `slurm.conf`, mas nenhum nó tem GRES registrado — é impossível solicitar `--gres=gpu:N` hoje.

## 5. Recursos acessíveis pela conta atual

| Recurso | Cluster | Acesso de `william.vianna` |
|---|---:|---|
| Nós em `cpulongc` | 9 | **9 (autorizado)** |
| Nós em `gpulongc` | 24 | 0 (negado) |
| Nós em `gputestc` | 2 | 0 (negado) |
| Conta Slurm | — | `cpa-ia` (QOS `normal`, `GrpTRES=node=4`) |
| Conta default | — | `none` — `MaxTRES=cpu=0,node=0`, bloqueada por `AssocMaxSubmitJobLimit` |
| Partições autorizadas | 3 | **1 (`cpulongc`)** |

Evidências:
- `srun -A cpa-ia -p cpulongc …` → **alocado** em `c263` (job 799703).
- `srun -A cpa-ia -p gputestc …` → `Invalid account or account/partition combination specified`.
- `srun -A cpa-ia -p gpulongc …` → mesmo erro.
- `srun -p cpulongc …` sem `-A` → `AssocMaxSubmitJobLimit`.

## 6. Versões do software

| Categoria | Software | Versão | Disponibilidade |
|---|---|---|---|
| Gerenciamento | Slurm | 23.11.1-BullSequana.1.1 | `/usr/bin/{sinfo,scontrol,sbatch,srun,squeue,sacct,sacctmgr}` |
| Gerenciamento | Lmod | 8.7.49 | `module` (239 módulos, nenhum carregado) |
| Gerenciamento | EasyBuild | easyconfigs 5.4.1 | `/opt/share/eb` |
| Pacotes | Spack | 1.3.0.dev0 | clone pessoal `~/spack`, **0 pacotes**, **0 ambientes** |
| GPU | CUDA Toolkit | 12.6 | `/usr/local/cuda-12.6` |
| GPU | NVCC | 12.6.77 | `/usr/local/cuda-12.6/bin/nvcc` |
| Driver | NVIDIA | 560.35.03 | `nvidia-smi` (login5) |
| Compilador | GCC | 8.5.0 (sistema) · 13.4.0, 14.3.0 (Lmod) | `/usr/bin/gcc`; `module load gcc/14.3.0` |
| Compilador | Intel oneAPI compiler | 2025.3.2 | `module load intel/oneapi/compiler` |
| Compilador | NVIDIA HPC SDK | 24.11 | `module load nvhpc` |
| MPI | OpenMPI | 4.1.8 (D), 5.0.10 (+ variantes CUDA) | `module load openmpi` |
| MPI | Intel MPI | 2021.17 (D) | `module load intel/oneapi/mpi` |
| MPI | HPC-X | 24.11 | `module load nvhpc-hpcx-cuda12` |
| Python | Python | 3.6.8 (sistema) · 3.11.15 (Lmod) | `python3`; `module load python` |
| Python | Miniforge3 | 26.1.1-3 | `module load miniforge3` |
| Álgebra linear | OpenBLAS | 0.3.30 | `module load openblas` |
| FFT | FFTW3 | 3.3.10 (gcc 8.5.0) | `module load fftw3` |
| Comunicação | UCX / UCC | 1.20.0-cuda-12.6 / 1.7.0 | `module load ucx`, `ucc` |
| Build | CMake / Make | 3.20.2 / 4.2.1 | `/usr/bin/{cmake,make}` |
| Versionamento | Git | 2.39.3 / 2.53.0 (Lmod) | `/usr/bin/git` |

**Não disponível via Lmod:** `cudnn`, `nccl`, `cuda` standalone, `hdf5`, `netcdf`, `petsc`, `trilinos`, `tensorflow`, `pytorch`, `spack`.

## 7. Principais ferramentas disponíveis

- **Slurm**: `sinfo`, `scontrol`, `squeue`, `sacct`, `sacctmgr`, `sbatch`, `srun`.
- **Lmod 8.7.49** em `/opt/share/modules/modulefiles` com famílias de compiladores, MPI, CUDA-UCX, Python/conda, Java, domínio sísmico (madagascar, cwp, seisspace, seisunix, reveal).
- **CUDA 12.6** e `nvidia-smi` em `login5`; 3 × V100.
- **InfiniBand 100 Gb/s** (`mlx5_2`, MT4115; ConnectX-4 em `c263`) + IPoIB `10.20.0.0/16`.
- **Armazenamento**: NFSv4 (120 T `/home/cimatec`, 50 T `/opt/share`, 3 T `/opt/fast`, 120 T `/home/petrobr`) e Lustre (1009 T em 4 mounts do `cls01063`).

## 8. Limitações de acesso

| Limitação | Detalhe |
|---|---|
| Sem associação a `gpulongc`/`gputestc` | Submissão rejeitada pelo Slurm |
| Conta default `none` bloqueada | `AssocMaxSubmitJobLimit` |
| Sem GRES de GPU no Slurm | Não é possível requisitar GPU via `--gres` |
| Controlador primário DOWN | `mngt0-1` fora do ar; `mngt0-2` atende |
| Nós de login reportados DOWN | `Not responding [slurm@2026-04-09T16:35:28]` |
| Sem topologia Slurm | `scontrol show topology` vazio |
| `dcgm-exporter` | Permissão negada em `/opt/share/dcgm-exporter` |
| `/home/cimatec`, `/scratch`, `/petrobr`, `/parceirosbr` | Leitura negada no ponto de montagem |

## 9. Informações não verificadas

| Informação | Classificação |
|---|---|
| Modelo/quantidade de GPU nos 26 nós `gpulongc`/`gputestc` | NÃO DISPONÍVEL |
| Modelo de CPU nos 34 nós `c*` além de `c263` | NÃO IDENTIFICADO |
| Disco local dos nós de computação fora de `c263` | NÃO IDENTIFICADO |
| Rede nos nós de computação fora de `c263` | NÃO IDENTIFICADO |
| Pacotes Python (NumPy, SciPy, TensorFlow, PyTorch) | NÃO IDENTIFICADO |
| Docker/Apptainer/Singularity, JupyterHub, Spark/Dask/Ray | NÃO IDENTIFICADO |
| Cotas de armazenamento | NÃO IDENTIFICADO (`quota -s` vazia) |

## 10. Recomendações para futuros levantamentos

1. **Registrar a GRES de GPU no Slurm** (`Gres=gpu:<modelo>:<n>` por nó de `gpulongc`/`gputestc`) — sem isso não há agendamento por GPU nem alocação de GPU.
2. **Liberar associação** de `cpa-ia` (ou criar conta dedicada) para `gpulongc`/`gputestc`, permitindo sondar `nvidia-smi` nos nós GPU.
3. **Investigar `mngt0-1` DOWN** e os 8 nós `login*` `NOT_RESPONDING`.
4. **Documentar a associação** e o `GrpTRES=node=4` da conta `cpa-ia` (e o bloqueio da conta `none`) no guia do usuário.
5. **Reexecutar o inventário** com `scripts/inventory.sh` para comparar a evolução dos estados; a saída vai para `data/raw/<timestamp>/`.
6. **Consolidar o CUDA Toolkit** no `PATH` (ex.: módulo `cuda/12.6` ou symlink `/usr/local/cuda-12.6/bin/nvcc`) — hoje `nvcc` só é acessível por caminho absoluto.
