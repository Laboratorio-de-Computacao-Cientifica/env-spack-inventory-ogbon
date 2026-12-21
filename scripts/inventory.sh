#!/usr/bin/env bash
# inventory.sh — levantamento SOMENTE LEITURA do cluster HPC (OGBON / Slurm).
#
# Não instala, não altera configuração, não submete jobs, não usa sudo,
# não acessa outros nós por SSH e não imprime credenciais.
#
# Uso:  ./scripts/inventory.sh [diretório-de-saída]
# Saída padrão: ./data/raw/<timestamp>/
set -uo pipefail

OUT="${1:-data/raw}/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
LOG="$OUT/00-limitations.log"
: > "$LOG"

log()  { printf '%s\n' "$*" | tee -a "$LOG" >/dev/null; }
have() { command -v "$1" >/dev/null 2>&1; }

# Roda um comando se o binário existir; registra a ausência sem abortar.
run() {
  local name="$1"; shift
  local file="$OUT/$name.txt"
  if ! have "$1"; then
    { echo "[AUSENTE] comando '$1' não encontrado — seção $name não coletada"; } > "$file"
    log "[AUSENTE] $1 ($name)"
    return 0
  fi
  { echo "# comando: $*"; echo "# data: $(date -Is)"; echo; "$@"; } > "$file" 2>&1
  log "[OK] $name"
}

section() { echo > "$OUT/$1.txt"; }

# ---------------------------------------------------------------- 01 sessão
session() {
  local f="$OUT/01-session.txt"
  {
    echo "# Sessão"
    date -Is
    whoami; id; hostname; hostname -f 2>/dev/null
    uname -a; uname -m
    [ -r /etc/os-release ] && cat /etc/os-release
    echo "HOME=$HOME"; echo "SHELL=$SHELL"; echo "PWD=$(pwd)"
    who; uptime
    echo "--- variáveis (sem segredos) ---"
    for v in USER LOGNAME SSH_CONNECTION CUDA_HOME CUDA_PATH SPACK_ROOT SPACK_ENV \
             SPACK_USER_CONFIG_PATH LD_LIBRARY_PATH MODULEPATH; do
      eval "printf '%s=%s\n' '$v' \"\${$v:-}\""
    done
  } > "$f" 2>&1
  log "[OK] 01-session"
}

# ------------------------------------------------------------ 02 topologia
topology() {
  [ -f "$OUT/02-sinfo.txt" ] && return 0
  if have sinfo; then
    { sinfo; echo; sinfo -Nel; echo; sinfo -s; } > "$OUT/02-sinfo.txt" 2>&1
    log "[OK] 02-sinfo"
  else
    echo "[AUSENTE] sinfo — está na Shell ou fora do PATH?" > "$OUT/02-sinfo.txt"
    log "[AUSENTE] sinfo"
  fi
  run 02-nodes-per-sinfo        sinfo -h -N -o "%N|%P|%t|%c|%m|%G|%C"
  run 02-partitions-per-sinfo   sinfo -h -o "%P|%a|%l|%D|%t|%N"
}

# --------------------------------------------------------- 03 node details
node_details() {
  run 03-lscpu        lscpu
  run 03-free         free -h
  run 03-numactl      numactl --hardware
  run 03-lsblk        lsblk
  run 03-df           df -hT
  run 03-findmnt      findmnt
  run 03-ip-address   ip -brief address
  run 03-ip-link      ip -brief link
  run 03-ip-route     ip route
  if have ibstat; then run 03-ibstat ibstat; else log "[AUSENTE] ibstat"; fi
  if have lspci; then  run 03-lspci lspci;   else log "[AUSENTE] lspci";  fi
}

# --------------------------------------------------------------- 04 NVIDIA
nvidia() {
  if have nvidia-smi; then
    run 04-nvidia-smi-l        nvidia-smi -L
    run 04-nvidia-smi-query    nvidia-smi --query-gpu=name,uuid,memory.total,driver_version,compute_cap,pci.bus_id --format=csv
    run 04-nvidia-smi          nvidia-smi
  else
    echo "[AUSENTE] nvidia-smi" > "$OUT/04-nvidia-smi.txt"
    log "[AUSENTE] nvidia-smi"
  fi
  if have nvcc; then
    run 04-nvcc nvcc --version
  elif [ -x /usr/local/cuda-12.6/bin/nvcc ]; then
    { /usr/local/cuda-12.6/bin/nvcc --version; } > "$OUT/04-nvcc.txt" 2>&1
    log "[OK] 04-nvcc (caminho absoluto)"
  else
    echo "[AUSENTE] nvcc (não está no PATH nem em /usr/local/cuda-12.6)" > "$OUT/04-nvcc.txt"
    log "[AUSENTE] nvcc"
  fi
  run 04-cuda-dirs sh -c 'ls -d /usr/local/cuda* 2>/dev/null || echo "nenhum /usr/local/cuda*"'
}

# ---------------------------------------------------------------- 05 Slurm
slurm() {
  run 05-sinfo-version    sinfo --version
  run 05-scontrol-version scontrol --version
  run 05-scontrol-config  scontrol show config
  run 05-partitions       scontrol show partitions
  run 05-scontrol-node    scontrol show node
  run 05-scontrol-ping    scontrol ping
  run 05-reservations     scontrol show reservation
  run 05-queue-user       squeue -l -u "$USER"
  run 05-queue-all        squeue -o "%i|%P|%j|%u|%t|%C|%D|%b|%R"
  run 05-sacct-user       sacct -u "$USER" --starttime today --format=JobID,JobName,Partition,State,Elapsed,NCPUS
}

# ------------------------------------------------------------ 06 user access
user_access() {
  run 06-assoc                sacctmgr -P show associations where "user=$USER"
  run 06-account-assoc        sacctmgr -P show associations where account=cpa-ia
  run 06-qos                  sacctmgr -n show qos format=Name,Priority,MaxJobsPerUser,MaxWall
  run 06-tres                 sacctmgr -n show tres format=Type,Name
  for p in cpulongc gpulongc gputestc; do
    run "06-partition-$p" scontrol show partition "$p"
  done
}

# ---------------------------------------------------------------- 07 Spack
spack_section() {
  run 07-which-spack sh -c 'command -v spack || echo "spack ausente no PATH"'
  local sx=""
  if have spack; then sx="spack"
  elif [ -x "$HOME/spack/bin/spack" ]; then sx="$HOME/spack/bin/spack"
  fi
  if [ -n "$sx" ]; then
    { echo "# spack: $sx"; "$sx" --version; } > "$OUT/07-spack-version.txt" 2>&1
    { "$sx" location -r; } > "$OUT/07-spack-root.txt" 2>&1
    { timeout 60 "$sx" compiler list; } > "$OUT/07-spack-compilers.txt" 2>&1
    { timeout 60 "$sx" env list; } > "$OUT/07-spack-envs.txt" 2>&1
    { timeout 60 "$sx" find; } > "$OUT/07-spack-packages.txt" 2>&1
    log "[OK] 07-spack"
  else
    echo "[AUSENTE] spack (nem no PATH nem em ~/spack/bin/spack)" > "$OUT/07-spack-version.txt"
    log "[AUSENTE] spack"
  fi
}

# -------------------------------------------------------------- 08 software
software() {
  for t in gcc g++ gfortran clang cmake make python3 pip3 git mpirun mpicc; do
    if have "$t"; then run "08-$t-version" "$t" --version; fi
  done
  if have module; then
    { module --version; } > "$OUT/08-lmod-version.txt" 2>&1
    { module avail; } > "$OUT/08-module-avail.txt" 2>&1
    { module list; } > "$OUT/08-module-list.txt" 2>&1
    { module overview; } > "$OUT/08-module-overview.txt" 2>&1
    log "[OK] 08-lmod"
  else
    echo "[AUSENTE] module (Lmod/Environment Modules)" > "$OUT/08-lmod-version.txt"
    log "[AUSENTE] module"
  fi
}

# ------------------------------------------------------------ 09 storage/net
storage() {
  run 09-mount      mount
  run 09-df-inodes  df -i
  run 09-home       sh -c 'echo "HOME=$HOME"; ls -la "$HOME" | head -30'
  if have quota; then
    { quota -s 2>&1 || echo "quota : sem saída (sem sistema de cota visível)"; } > "$OUT/09-quota.txt"
    log "[OK] 09-quota"
  else
    echo "[AUSENTE] quota" > "$OUT/09-quota.txt"
    log "[AUSENTE] quota"
  fi
}

session
topology
node_details
nvidia
slurm
user_access
spack_section
software
storage

echo "Saída em: $OUT"
echo "Limitações: $LOG"
