# 08 — Stack de software

> Coleta: **2026-12-21T19:14–19:16** em `login5`. Fontes: `gcc --version`, `gfortran --version`, `cmake --version`, `make --version`, `python3 --version`, `pip3 --version`, `git --version`, `module --version`, `module avail`, `module list`, `module overview`, `ls /opt/share/modules/modulefiles`, `ls /opt/share`.

## 8.1 Compiladores

| Ferramenta | Versão (sistema, sem módulo) | Observação | Classificação |
|---|---|---|---|
| GCC | **8.5.0** (Red Hat 8.5.0-18) | `/usr/bin/gcc` | VERIFICADO |
| G++ | 8.5.0 | `/usr/bin/g++` | VERIFICADO |
| GFortran | 8.5.0 | `/usr/bin/gfortran` | VERIFICADO |
| Clang | **ausente** | O cliente tentou sugerir instalação — recusado (installation não autorizada) | VERIFICADO |
| CMake | 3.20.2 | `/usr/bin/cmake` | VERIFICADO |
| GNU Make | 4.2.1 | `/usr/bin/make` | VERIFICADO |
| NVCC | 12.6.77 | Somente em `/usr/local/cuda-12.6/bin/nvcc` | VERIFICADO |

Compiladores adicionais via Lmod (ver 8.4): GCC 13.4.0 e 14.3.0, Intel oneAPI compiler 2025.3.2, NVIDIA HPC SDK 24.11 (`nvhpc`).

## 8.2 MPI e computação distribuída

| Item | Situação |
|---|---|
| `mpirun` no `PATH` | **ausente** (nenhum módulo carregado) |
| OpenMPI | disponível via Lmod: `openmpi/4.1.8` (default), `openmpi/5.0.10`, variantes `gcc/ucx-1.20.0` e `...-cuda-12.6`, `openmpi/4.1.5.4` |
| Intel MPI | disponível via Lmod: `intel/oneapi/mpi/2021.17` (default), `latest` |
| NVIDIA HPC-X | disponível via Lmod: `nvhpc-hpcx/24.11`, `nvhpc-hpcx-cuda12/24.11` |
| UCX | `ucx/1.20.0-cuda-12.6` |
| UCC | `ucc/1.7.0-ucx-1.20.0-cuda-12.6` |
| `mpifileutils` | disponível via Lmod |
| `MpiDefault` no Slurm | `(null)` — `srun` não assume launcher MPI |

## 8.3 Python e ambientes científicos

| Item | Situação | Observação |
|---|---|---|
| `python3` no sistema | **3.6.8** | `/usr/bin/python3` |
| `pip3` | 9.0.3 | precificação antiga (2018) |
| Lmod `python` | 3.11.15 (default), 2.7.18 | `/opt/share/modules/modulefiles/python` |
| Lmod `miniforge3` | 26.1.1-3 | `/opt/share/modules/modulefiles/miniforge3` |
| Conda | `/opt/share/conda` (pkgs, envs) e `/opt/share/miniforge3` | Diretórios presentes |
| JupyterHub / notebooks | **não identificado** | Nenhuma evidência no levantamento |
| Pacotes Python | **não verificados** | `pip list` não foi executado |

## 8.4 Gerenciamento de módulos

| Item | Valor | Classificação |
|---|---|---|
| Sistema | **Lmod** (baseado em Lua), versão **8.7.49** (2024-08-30) | VERIFICADO |
| Comando | `module` (shell function) | VERIFICADO |
| `MODULEPATH` | `/etc/modulefiles`, `/usr/share/modulefiles`, `/opt/share/modules/modulefiles`, `/usr/share/Modules/modulefiles`, `/usr/share/modules/{Linux,Core}`, `/usr/share/lmod/lmod/modulefiles/Core` | VERIFICADO |
| Módulos carregados | **nenhum** (`module list` → "No modules loaded") | VERIFICADO |
| Total de entradas em `module avail` | 252 linhas; **239** entradas únicas de módulo | VERIFICADO |
| Diretório principal | `/opt/share/modules/modulefiles` | VERIFICADO |
| EasyBuild | `/opt/share/eb` (config, easyconfigs, ebfiles_repo, modules, software, sources), easyconfigs v5.4.0 e v5.4.1 | VERIFICADO |

### Catálogo de módulos (por família)

| Família | Módulos (versões) |
|---|---|
| Compiladores | `gcc/13.4.0`, `gcc/14.3.0` (D), `intel/oneapi/compiler/2025.3.2`, `nvhpc/24.11`, `nvhpc-byo-compiler/24.11`, `nvhpc-nompi/24.11`, `nvhpc-hpcx/24.11`, `nvhpc-hpcx-cuda12/24.11` (D) |
| MPI / HPC-X | `openmpi/4.1.8` (D), `openmpi/5.0.10` (D), variantes `gcc/ucx-1.20.0` e `gcc/ucx-1.20.0-gcc-8.5.0-cuda-12.6`, `openmpi/4.1.5.4`, `intel/oneapi/mpi/2021.17` (D) |
| Aceleração | `ucx/1.20.0-cuda-12.6`, `ucc/1.7.0-ucx-1.20.0-cuda-12.6`, `gdrcopy/2.5.2` |
| Álgebra linear / numerico | `openblas/0.3.30`, `fftw3/3.3.10-gcc-8.5.0` (D), `zlib-ng`, `intel/oneapi/mkl`, `intel/oneapi/dnnl/3.9.1`, `intel/oneapi/dal/2025.10`, `intel/oneapi/dpl/2022.10` |
| Python / conda | `python/3.11.15` (D), `python/2.7.18`, `miniforge3/26.1.1-3` |
| Ferramentas | `git/2.53.0` (D), `htop/3.5.2` (D), `tmux`, `mpifileutils` |
| Java | `Java/21.0.8` (D), `Java/21.0.5` |
| Geofísica / sísmica | `cwp/44R28` (D), `seisspace`, `seisunix`, `madagascar/4.2`, `reveal` (3 versões) |
| Intel oneAPI (demais) | `advisor/2025.4`, `ccl/2022.0.0`, `compiler-rt/2025.3.2`, `compiler-intel-llvm/2025.3.2`, `debugger/2025.3.1`, `dev-utilities/2025.3.0`, `dpct/2025.3.0`, `intel_ipp_intel64/2022.3`, `intel_ippcp_intel64/2025.3`, `ishmem/1.5.0`, `tbb`, `umf`, `vtune` |

(D) = módulo default.

**Módulos ausentes** em `module avail`: `spack`, `cuda` (standalone), `cudnn`, `nccl`, `nvidia-smi`, `petsc`, `trilinos`, `hdf5`, `netcdf`, `tensorflow`, `pytorch`.

## 8.5 Outros componentes

| Componente | Situação | Classificação |
|---|---|---|
| Git | 2.39.3 no sistema; módulo `git/2.53.0` disponível | VERIFICADO |
| OpenMP | Suportado por GCC (libgomp), Intel oneAPI e NVHPC | CONFIGURADO |
| Docker / Apptainer / Singularity | **não identificado** | NÃO IDENTIFICADO |
| JupyterHub | **não identificado** | NÃO IDENTIFICADO |
| Spark / Dask / Ray | **não identificado** | NÃO IDENTIFICADO |
| `dcgm-exporter` | Diretório existe em `/opt/share`, leitura negada | NÃO DISPONÍVEL |
| NVIDIA HPC SDK | `/opt/share/nvidia/hpc_sdk`, módulos `nvhpc*` | VERIFICADO |
| EasyBuild | `/opt/share/eb` com easyconfigs v5.4.1 | VERIFICADO |

## 8.6 Resumo da disponibilidade de stack

| Categoria | Software | Versão | Disponibilidade |
|---|---|---|---|
| Gerenciamento | Slurm | 23.11.1-BullSequana.1.1 | `sinfo`, `scontrol` no PATH |
| Gerenciamento | Lmod | 8.7.49 | `module` disponível |
| Gerenciamento | EasyBuild | easyconfigs 5.4.1 | `/opt/share/eb` |
| Pacotes | Spack | 1.3.0.dev0 (clone pessoal) | `~/spack/bin/spack` |
| GPU | CUDA Toolkit | 12.6 | `/usr/local/cuda-12.6` |
| GPU | NVCC | 12.6.77 | `/usr/local/cuda-12.6/bin/nvcc` |
| Driver | NVIDIA Driver | 560.35.03 | `nvidia-smi` em login5 |
| Compilador | GCC | 8.5.0 (sistema) / 13.4.0, 14.3.0 (Lmod) | `/usr/bin/gcc`, `module load gcc/14.3.0` |
| Compilador | Intel oneAPI | compiler 2025.3.2 | `module load intel/oneapi/compiler` |
| Compilador | NVIDIA HPC SDK | 24.11 | `module load nvhpc` |
| MPI | OpenMPI | 4.1.8 (D), 5.0.10, variantes CUDA | `module load openmpi` |
| MPI | Intel MPI | 2021.17 (D) | `module load intel/oneapi/mpi` |
| MPI | HPC-X | 24.11 | `module load nvhpc-hpcx-cuda12` |
| Python | Python | 3.6.8 (sistema) / 3.11.15 (Lmod) | `python3`, `module load python` |
| Python | Miniforge3 | 26.1.1-3 | `module load miniforge3` |
| Álgebra linear | OpenBLAS | 0.3.30 | `module load openblas` |
| FFT | FFTW3 | 3.3.10 (gcc 8.5.0) | `module load fftw3` |
| Rede | UCX / UCC | 1.20.0-cuda-12.6 / 1.7.0 | `module load ucx`, `ucc` |
| Dados | mpifileutils | — | `module load mpifileutils` |
| Build | CMake / Make | 3.20.2 / 4.2.1 | `/usr/bin/cmake`, `/usr/bin/make` |
| Versionamento | Git | 2.39.3 / 2.53.0 (Lmod) | `/usr/bin/git` |

Módulos `cudnn`, `nccl`, `hdf5`, `netcdf`, `petsc`, `trilinos`, `tensorflow`, `pytorch` **não estão disponíveis** via Lmod neste cluster.
