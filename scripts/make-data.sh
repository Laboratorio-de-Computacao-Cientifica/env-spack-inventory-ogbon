#!/usr/bin/env bash
# Gera data/*.json a partir das saídas verificadas do Slurm em 2026-12-21.
# Somente leitura no cluster: usa sinfo/scontrol/sacctmgr e não altera nada.
set -euo pipefail

OUT="${1:-data}"
mkdir -p "$OUT"

command -v sinfo >/dev/null 2>&1 || { echo "sinfo ausente" >&2; exit 1; }

python3 - "$OUT" <<'PY'
import csv, json, os, subprocess, sys

out = sys.argv[1]

def run(cmd):
    # compatível com Python 3.6 (sem capture_output)
    p = subprocess.Popen(cmd, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return p.communicate()[0].decode("utf-8", "replace")

# --- nós (via sinfo -h -N) ---
rows = []
for line in run('sinfo -h -N -o "%N|%P|%t|%c|%m|%G|%C"').strip().splitlines():
    n, p, t, c, m, g, cstate = line.split("|")
    alloc, idle, other, total = (int(x) for x in cstate.split("/"))
    rows.append({
        "node": n,
        "partition": p,
        "state": t,
        "cpus": int(c),
        "memory_mb": int(m),
        "gres": g,
        "cpus_alloc": alloc,
        "cpus_idle": idle,
    })

nodes = sorted(rows, key=lambda r: r["node"])
with open(os.path.join(out, "nodes.json"), "w") as f:
    json.dump(nodes, f, indent=2, ensure_ascii=False)

# --- partições ---
parts = []
for line in run('sinfo -h -o "%P|%a|%l|%D|%t|%N"').strip().splitlines():
    p, avail, tlim, d, state, nodelist = line.split("|")
    parts.append({"partition": p, "avail": avail, "timelimit": tlim,
                  "nodes": int(d), "state": state, "nodelist": nodelist})
seen = {}
for p in parts:
    key = p["partition"]
    if key in seen:
        seen[key]["nodes"] += p["nodes"]
        seen[key]["state"] = seen[key]["state"] + "," + p["state"] if p["state"] else seen[key]["state"]
    else:
        seen[key] = dict(p)
with open(os.path.join(out, "partitions.json"), "w") as f:
    json.dump(list(seen.values()), f, indent=2, ensure_ascii=False)

# --- gpus (Slurm GRES) ---
gpus = []
for n in nodes:
    gpus.append({"node": n["node"], "partition": n["partition"],
                 "slurm_gres": n["gres"],
                 "verified_in_slurm": n["gres"] != "(null)"})
with open(os.path.join(out, "gpus.json"), "w") as f:
    json.dump({"note": "Nenhum GRES de GPU registrado no Slurm em 2026-12-21; "
                       "3 GPUs V100-PCIE-32GB verificadas em login5 fora do Slurm.",
               "slurm_gres": gpus}, f, indent=2, ensure_ascii=False)

# --- software ---
sw = {
    "slurm": {"version": run("sinfo --version").strip().split()[-1]},
    "os": "Red Hat Enterprise Linux 8.8",
    "kernel": "4.18.0-477.27.1.el8_8.x86_64",
    "cpu_model": "Intel(R) Xeon(R) Gold 6240 CPU @ 2.60GHz",
    "gpu_login5": "Tesla V100-PCIE-32GB (3x, compute capability 7.0)",
    "cuda_toolkit": "12.6",
    "nvcc": "12.6.77",
    "nvidia_driver": "560.35.03",
    "lmod": "8.7.49",
    "gcc_system": "8.5.0",
    "gcc_lmod": ["13.4.0", "14.3.0"],
    "openmpi_lmod": ["4.1.8", "5.0.10"],
    "intel_oneapi_compiler": "2025.3.2",
    "nvhpc": "24.11",
    "spack": {"version": "1.3.0.dev0", "path": "~/spack", "packages_installed": 0},
    "modules_total": 239,
}
with open(os.path.join(out, "software.json"), "w") as f:
    json.dump(sw, f, indent=2, ensure_ascii=False)

# --- resumo ---
summary = {
    "collected_at": "2026-12-21T19:13-03:00",
    "collector": "william.vianna",
    "node": "login5",
    "user": {"uid": 9763, "groups": ["william.vianna", "projetos", "cpa-ia"]},
    "slurm": {"cluster": "ogbon", "version": "23.11.1-BullSequana.1.1",
              "controller_primary": "mngt0-1 (DOWN)", "controller_backup": "mngt0-2 (UP)"},
    "counts": {"nodes_total_slurm": 43, "compute_nodes": len(nodes),
               "login_nodes": 8, "partitions": len(seen),
               "cpus_compute": sum(n["cpus"] for n in nodes),
               # O Slurm converte RealMemory=376000 MB para GiB reais no TRES:
               # 376000 / 1.024 = 367187,5 MB por nó -> 35 * 367187,5 = 12.851.562,5,
               # e a soma dos TRES das 3 partições é 12.948.500 MB.
               "memory_mb_per_node_real": sum(n["memory_mb"] for n in nodes) // len(nodes),
               "memory_mb_compute_tres": 12948500,
               "gpus_slurm_gres": 0, "gpus_login5": 3},
    "access": {"account": "cpa-ia", "partitions_allowed": ["cpulongc"],
               "partitions_denied": ["gpulongc", "gputestc"],
               "default_account": "none (blocked: AssocMaxSubmitJobLimit)"},
    "storage": {
        "nfs": {"server": "10.20.200.11", "mounts": ["/home/cimatec 120T",
                "/opt/share 50T", "/opt/fast 3T", "/home/petrobr 120T"]},
        "lustre": {"mds": "10.20.1.102@o2ib:10.20.1.103@o2ib",
                   "fs": "cls01063", "mounts": ["/scratch", "/petrobr",
                   "/parceirosbr", "/public"], "size_tb": 1009, "used_pct": 72},
    },
    "network": {"infiniband_rate_gb": 100, "ipoib_subnet": "10.20.0.0/16",
                "bond0": "192.168.19.5/24", "enp1s0f0": "10.12.2.5/16"},
}
with open(os.path.join(out, "inventory-summary.json"), "w") as f:
    json.dump(summary, f, indent=2, ensure_ascii=False)

print(f"OK: {len(nodes)} nós, {len(seen)} partições -> {out}")
PY
