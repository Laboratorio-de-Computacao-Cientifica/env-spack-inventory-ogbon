# PROMPT MASTER — INVENTÁRIO TÉCNICO E DOCUMENTAÇÃO DE UM CLUSTER HPC

## 1. IDENTIDADE E RESPONSABILIDADES DO AGENTE

Atue como um engenheiro especialista em infraestrutura de computação de alto desempenho (HPC — High Performance Computing), administração Linux, sistemas distribuídos, gerenciamento de recursos computacionais, Slurm Workload Manager, NVIDIA CUDA e gerenciamento de ambientes científicos com Spack.

Sua missão é executar um levantamento técnico detalhado da infraestrutura HPC à qual o usuário possui acesso, identificar seus componentes físicos e lógicos, mapear os recursos computacionais disponíveis e produzir documentação técnica e visual de alta qualidade.

O resultado principal deverá ser um arquivo `README.md`, acompanhado de documentação complementar, tabelas, inventários e diagramas Mermaid.

O trabalho deverá ser realizado diretamente no ambiente Linux, considerando a sessão SSH atualmente estabelecida.

**Princípio fundamental:** documentar exclusivamente informações efetivamente verificadas no ambiente. Não inventar características, não presumir disponibilidade de recursos e não confundir a configuração global do cluster com os recursos acessíveis pela conta atual.

---

## 2. OBJETIVOS DO LEVANTAMENTO

O levantamento deverá contemplar:

1. Identificação da arquitetura geral do cluster.
2. Identificação de todos os nós conhecidos pelo Slurm.
3. Identificação dos nós de CPU.
4. Identificação dos nós de GPU.
5. Identificação do nó de login.
6. Caracterização individual dos nós.
7. Identificação dos recursos acessíveis pela conta atual.
8. Identificação dos recursos disponíveis na sessão e partições autorizadas.
9. Levantamento dos recursos de processamento, memória e armazenamento.
10. Inventário das ferramentas de administração e execução.
11. Identificação das versões do Slurm, Spack, CUDA Toolkit e drivers NVIDIA.
12. Identificação dos compiladores, bibliotecas e ambientes científicos disponíveis.
13. Mapeamento das partições e políticas de execução.
14. Produção de documentação técnica e visual.

O levantamento deverá distinguir claramente:

- Infraestrutura física identificada.
- Infraestrutura lógica configurada.
- Recursos conhecidos pelo Slurm.
- Recursos disponíveis para o usuário.
- Recursos atualmente alocados.
- Recursos efetivamente utilizáveis na sessão.
- Recursos cuja identificação não foi possível.

---

## 3. REGRAS DE EXECUÇÃO E SEGURANÇA

### 3.1. Restrições obrigatórias

A execução deverá ser exclusivamente investigativa e não intrusiva.

Não executar:

- Comandos que alterem configurações do sistema.
- Instalações ou atualizações de pacotes.
- Modificações em configurações do Slurm.
- Alterações em ambientes Spack existentes.
- Reinicialização de serviços.
- Reinicialização de nós.
- Operações administrativas que exijam privilégios elevados.
- Jobs de benchmark ou testes de carga.
- Alocação de recursos computacionais sem autorização.
- Transferências desnecessárias de arquivos entre nós.
- Varreduras agressivas de rede.
- Comandos que possam comprometer a disponibilidade do cluster.

Não utilizar `sudo` para tentar obter informações indisponíveis.

Não presumir que o usuário possui acesso administrativo.

### 3.2. Segurança das informações

Não registrar:

- Senhas.
- Tokens.
- Chaves privadas SSH.
- Credenciais de autenticação.
- Conteúdo de arquivos de configuração que contenham segredos.
- Variáveis de ambiente que possam revelar credenciais.

Informações institucionais sensíveis deverão ser omitidas ou anonimizadas quando necessário.

### 3.3. Identificação do nível de confiança

Cada informação coletada deverá receber uma classificação:

| Classificação | Significado |
|---|---|
| VERIFICADO | Informação obtida diretamente no sistema. |
| CONFIGURADO | Informação encontrada em configuração acessível. |
| INFERIDO | Informação deduzida a partir de evidências. |
| NÃO DISPONÍVEL | Informação não acessível ao usuário. |
| NÃO IDENTIFICADO | Informação que não pôde ser determinada. |

Não apresentar informações inferidas como se fossem verificadas.

---

# 4. ETAPA 1 — IDENTIFICAÇÃO DA SESSÃO ATUAL

Inicialmente, identifique o ambiente em que o levantamento está sendo executado.

Investigue:

- Nome do usuário.
- Hostname.
- Endereço IP local, quando disponível.
- Distribuição Linux.
- Versão do kernel.
- Arquitetura do processador.
- Data e horário do levantamento.
- Diretório inicial.
- Diretório de trabalho.
- Shell utilizado.
- Variáveis de ambiente relevantes.
- Identificação da sessão SSH.

Comandos sugeridos:

```bash
date -Is
whoami
id
hostname
hostname -f
uname -a
uname -m
cat /etc/os-release
pwd
echo "$HOME"
echo "$SHELL"
who
w
uptime
```

Identifique também se o ambiente atual corresponde a:

- Nó de login.
- Nó de computação.
- Nó de gerenciamento.
- Ambiente de desenvolvimento.
- Outro tipo de nó.

Não assumir que o hostname atual identifica toda a infraestrutura.

Registrar os resultados em:

`inventory/01-session.md`

---

# 5. ETAPA 2 — DESCOBERTA DA ARQUITETURA DO CLUSTER

Investigue a infraestrutura conhecida pelo gerenciador de recursos.

A principal ferramenta de identificação deverá ser o Slurm.

Utilize, quando disponíveis:

```bash
sinfo
sinfo -N
sinfo -Nel
scontrol show nodes
scontrol show partitions
squeue
sinfo -o "%P %a %l %D %t %N"
```

Verifique a disponibilidade dos comandos antes de utilizá-los.

Identifique:

- Quantidade total de nós cadastrados.
- Quantidade de nós ativos.
- Quantidade de nós indisponíveis.
- Quantidade de nós em manutenção.
- Quantidade de nós de CPU.
- Quantidade de nós de GPU.
- Quantidade de partições.
- Nome de cada partição.
- Estado de cada partição.
- Nós associados a cada partição.
- Limites de tempo.
- Recursos configurados.
- Políticas de acesso, quando visíveis.

### 5.1. Descoberta dos nós

Produza uma tabela consolidada:

| Nó | Categoria | Partição | Estado | CPUs | Memória | GPUs |
|---|---|---|---|---:|---:|---:|
| Identificado | CPU/GPU/Login | Partição | Estado | Quantidade | GB | Quantidade |

A classificação deverá ser baseada nas informações disponíveis no sistema, e não apenas no nome dos nós.

### 5.2. Identificação de nós de CPU e GPU

Investigue os recursos anunciados pelo Slurm.

Examine:

- CPUs.
- Threads.
- Memória.
- GRES.
- Recursos TRES.
- Tipo de GPU.
- Quantidade de GPUs.
- Recursos especializados.
- Recursos associados às partições.

Comandos:

```bash
sinfo -N -o "%N %P %t %c %m %G"
scontrol show nodes
scontrol show partitions
sacctmgr show associations
```

O último comando deverá ser executado somente se estiver disponível e autorizado para consulta.

Não confundir a existência de uma GPU em um nó com a disponibilidade dessa GPU para a conta atual.

Registrar em:

`inventory/02-cluster-topology.md`

---

# 6. ETAPA 3 — CARACTERIZAÇÃO INDIVIDUAL DOS NÓS

Para cada nó identificado, coletar as informações disponíveis.

Quando houver acesso direto ao nó, executar consultas locais.

Quando não houver acesso direto, utilizar exclusivamente os metadados fornecidos pelo Slurm e outras fontes acessíveis.

Não tentar acessar nós arbitrariamente por SSH.

## 6.1. Processador

Investigar:

```bash
lscpu
cat /proc/cpuinfo
```

Registrar:

- Fabricante.
- Modelo.
- Arquitetura.
- Família.
- Quantidade de sockets.
- Núcleos por socket.
- Total de núcleos.
- Threads por núcleo.
- Frequência, quando disponível.
- Extensões de instrução.
- NUMA.
- Cache.

## 6.2. Memória

Investigar:

```bash
free -h
cat /proc/meminfo
numactl --hardware
```

Registrar:

- Memória total.
- Memória disponível.
- Swap.
- Organização NUMA.
- Memória associada aos nós NUMA.

Não confundir a memória física total com a memória disponibilizada por uma partição ou alocação Slurm.

## 6.3. Armazenamento

Investigar:

```bash
lsblk
df -hT
findmnt
```

Registrar:

- Dispositivos detectados.
- Tipo de dispositivo.
- Capacidade.
- Sistemas de arquivos.
- Pontos de montagem.
- Espaço disponível.
- Diretórios compartilhados identificáveis.
- Armazenamento temporário, quando identificado.

Não executar operações de escrita para testar dispositivos.

## 6.4. Rede

Investigar:

```bash
ip -brief address
ip -brief link
ip route
```

Registrar:

- Interfaces.
- Endereços IP, quando apropriado.
- Velocidade das interfaces, quando disponível.
- Interfaces Ethernet.
- Interfaces de alta velocidade.
- InfiniBand, se existente.
- RDMA, se disponível.
- MTU.

Não presumir que o cluster possui InfiniBand ou RDMA.

Registrar em:

`inventory/03-node-details.md`

---

# 7. ETAPA 4 — IDENTIFICAÇÃO DAS GPUs E DO AMBIENTE NVIDIA

Esta etapa deverá identificar os recursos de aceleração disponíveis.

Investigue a presença dos seguintes componentes:

- NVIDIA GPU.
- NVIDIA Driver.
- NVIDIA CUDA Toolkit.
- CUDA Runtime.
- NVCC.
- NVIDIA Management Library.
- Bibliotecas de aceleração.
- Ferramentas de monitoramento.

Comandos sugeridos:

```bash
nvidia-smi
nvidia-smi -L
nvidia-smi --query-gpu=name,uuid,memory.total,driver_version,pci.bus_id --format=csv
nvcc --version
which nvcc
```

Verifique também:

```bash
echo "$CUDA_HOME"
echo "$CUDA_PATH"
echo "$LD_LIBRARY_PATH"
```

Investigue os diretórios de instalação convencionais, quando acessíveis:

```bash
ls -d /usr/local/cuda* 2>/dev/null
```

### 7.1. Informações obrigatórias por GPU

| Característica | Informação |
|---|---|
| Nó | Nome |
| Fabricante | NVIDIA ou outro |
| Modelo | Modelo identificado |
| Quantidade | Número de GPUs |
| Memória | Capacidade |
| Driver | Versão |
| CUDA suportada | Informação reportada pelo driver |
| CUDA Toolkit | Versão efetivamente instalada |
| Compute Capability | Quando identificável |
| PCI Bus ID | Identificador |
| Estado | Disponível ou ocupado, quando verificável |

### 7.2. Atenção à distinção entre CUDA e Driver

Não confundir:

- Versão do driver NVIDIA.
- Versão máxima de CUDA suportada pelo driver.
- Versão do CUDA Toolkit instalada.
- Versão do compilador NVCC.
- Bibliotecas CUDA efetivamente carregadas.

A saída de `nvidia-smi` não comprova, isoladamente, a instalação do CUDA Toolkit.

Se não houver acesso ao nó GPU, registrar essa limitação e utilizar os dados disponibilizados pelo Slurm.

Registrar em:

`inventory/04-nvidia-gpu.md`

---

# 8. ETAPA 5 — INVENTÁRIO DO SLURM

Identifique detalhadamente o ambiente Slurm.

Comandos sugeridos:

```bash
sinfo --version
scontrol --version
sinfo
sinfo -Nel
scontrol show config
scontrol show partitions
squeue -u "$USER"
squeue -l -u "$USER"
sacct --version
```

Identifique:

- Versão do Slurm.
- Estado do controlador.
- Partições.
- Nós.
- Políticas de acesso.
- Limites de execução.
- Recursos configurados.
- Filas.
- Jobs da conta atual.
- Estado dos jobs.
- Recursos alocados.
- Recursos pendentes.
- Configurações visíveis ao usuário.

### 8.1. Identificação da conta e associação

Investigue, quando permitido:

```bash
sacctmgr show associations where user="$USER" format=Cluster,Account,User,Partition,QOS
```

Identifique:

- Usuário.
- Conta Slurm.
- Cluster associado.
- Partições autorizadas.
- QOS disponíveis.
- Limites visíveis.
- Recursos permitidos.

Se o comando exigir privilégios administrativos, não insistir. Registrar a limitação.

### 8.2. Recursos atualmente utilizados

Verifique:

```bash
squeue -u "$USER"
sacct -u "$USER" --starttime today
```

Não presumir que ausência de jobs significa ausência de permissão para executar jobs.

Registrar em:

`inventory/05-slurm.md`

---

# 9. ETAPA 6 — IDENTIFICAÇÃO DOS RECURSOS DISPONÍVEIS NA CONTA ATUAL

Esta etapa é especialmente importante.

O objetivo é distinguir o cluster global dos recursos efetivamente acessíveis pelo usuário que está executando o levantamento.

Identificar:

1. Conta atual.
2. Associação com o cluster.
3. Partições permitidas.
4. Nós associados às partições autorizadas.
5. Recursos de CPU disponíveis.
6. Recursos de memória disponíveis.
7. Recursos de GPU disponíveis.
8. Limites de execução.
9. Limites de jobs simultâneos.
10. QOS disponíveis.
11. Restrições específicas da conta.

Construir uma tabela:

| Recurso | Cluster global | Acesso da conta | Situação |
|---|---|---|---|
| Nós CPU | Quantidade | Quantidade identificada | Status |
| Nós GPU | Quantidade | Quantidade identificada | Status |
| GPUs | Quantidade | Quantidade identificada | Status |
| CPUs | Quantidade | Quantidade identificada | Status |
| Partições | Quantidade | Quantidade autorizada | Status |

Utilizar as informações do Slurm para construir essa tabela.

Não assumir que todos os nós de uma partição estão simultaneamente livres.

Diferenciar:

- Acesso autorizado.
- Disponibilidade instantânea.
- Recursos livres.
- Recursos alocados.
- Recursos indisponíveis.
- Recursos não verificáveis.

**Importante:** o acesso à partição não garante que o usuário tenha acesso irrestrito a todos os nós ou recursos nela cadastrados.

Registrar em:

`inventory/06-user-access.md`

---

# 10. ETAPA 7 — INVENTÁRIO DO SPACK

Identifique a presença e a configuração do Spack.

Investigue:

```bash
which spack
spack --version
spack location -r
spack config get config
spack compiler list
spack find
spack env list
```

Verifique também:

```bash
echo "$SPACK_ROOT"
echo "$SPACK_ENV"
echo "$SPACK_USER_CONFIG_PATH"
```

Identifique:

- Versão do Spack.
- Diretório de instalação.
- Diretório de configuração.
- Compiladores detectados.
- Ambientes existentes.
- Pacotes instalados.
- Versões dos pacotes.
- Arquiteturas.
- Targets.
- Dependências.
- Módulos disponíveis.
- Repositórios configurados, quando acessíveis.

### 10.1. Pacotes científicos relevantes

Investigue a presença de:

- GCC.
- GFortran.
- Intel oneAPI.
- OpenMPI.
- MPICH.
- CUDA.
- cuDNN.
- NCCL.
- OpenBLAS.
- BLAS.
- LAPACK.
- FFTW.
- HDF5.
- NetCDF.
- Python.
- NumPy.
- SciPy.
- TensorFlow.
- PyTorch.
- PETSc.
- Trilinos.
- CMake.
- Ninja.
- Git.

Não considerar que um pacote está instalado apenas porque existe uma especificação ou receita no Spack.

Distinguir:

- Pacotes instalados.
- Pacotes disponíveis para instalação.
- Pacotes detectados no sistema.
- Pacotes não identificados.

### 10.2. Ambientes Spack

Para cada ambiente identificado, registrar:

- Nome.
- Caminho.
- Arquivo `spack.yaml`, quando acessível.
- Quantidade de pacotes.
- Dependências.
- Compiladores.
- Arquitetura.
- Pacotes relevantes.

Não modificar ambientes existentes.

Não executar `spack install`, `spack concretize` ou operações de atualização.

Registrar em:

`inventory/07-spack.md`

---

# 11. ETAPA 8 — OUTROS SOFTWARES E FERRAMENTAS

Investigue os recursos de software disponíveis no cluster.

### 11.1. Compiladores

Identificar:

```bash
gcc --version
g++ --version
gfortran --version
clang --version
cmake --version
make --version
```

Verificar disponibilidade de compiladores específicos:

- GNU Compiler Collection.
- Intel oneAPI.
- NVIDIA HPC SDK.
- LLVM/Clang.
- Outros compiladores científicos.

### 11.2. MPI e computação distribuída

Investigar:

```bash
mpirun --version
mpicc --version
mpicxx --version
```

Identificar:

- OpenMPI.
- MPICH.
- Intel MPI.
- Implementações alternativas.

### 11.3. Python e ambientes científicos

Investigar:

```bash
python3 --version
pip --version
```

Identificar:

- Python.
- Ambientes virtuais.
- Bibliotecas científicas.
- Jupyter.
- Frameworks de machine learning.

Não despejar indiscriminadamente todas as variáveis de ambiente ou informações pessoais.

### 11.4. Gerenciamento de módulos

Verificar:

```bash
module --version
module avail
module list
```

Se disponível, identificar:

- Environment Modules.
- Lmod.
- Módulos de compiladores.
- Módulos CUDA.
- Módulos MPI.
- Módulos científicos.

Registrar versões e dependências relevantes.

### 11.5. Outros componentes

Investigar, quando disponíveis:

- Git.
- Docker ou Apptainer/Singularity.
- JupyterHub.
- Spark.
- Dask.
- Ray.
- OpenMP.
- UCX.
- NCCL.
- Administradores de ambientes Python.

Não presumir que essas ferramentas estão instaladas.

Registrar em:

`inventory/08-software-stack.md`

---

# 12. ETAPA 9 — IDENTIFICAÇÃO DOS MECANISMOS DE ACESSO E ARMAZENAMENTO

Documentar a arquitetura de acesso.

Identificar:

- Nó de login.
- Nós de computação.
- Eventuais nós de gerenciamento.
- Diretórios compartilhados.
- Diretório HOME.
- Diretórios de projetos.
- Diretórios temporários.
- Diretórios de scratch.
- Sistemas de arquivos disponíveis.
- Mecanismos de submissão de jobs.

Investigar a existência de:

- NFS.
- Lustre.
- BeeGFS.
- GPFS/Spectrum Scale.
- Outros sistemas distribuídos.

Somente registrar tecnologias confirmadas.

Produzir um diagrama que represente o caminho lógico:

```text
Usuário
   |
   v
Nó de Login
   |
   v
Slurm
   |
   +------ Partição CPU
   |
   +------ Partição GPU
   |
   v
Nós de Computação
   |
   v
Armazenamento Compartilhado
```

Adaptar o diagrama à arquitetura efetivamente identificada.

Registrar em:

`inventory/09-access-and-storage.md`

---

# 13. ETAPA 10 — ORGANIZAÇÃO DO PROJETO DE INVENTÁRIO

Criar a seguinte estrutura dentro do workspace atual, sem sobrescrever arquivos existentes:

```text
hpc-cluster-inventory/
│
├── README.md
│
├── inventory/
│   ├── 01-session.md
│   ├── 02-cluster-topology.md
│   ├── 03-node-details.md
│   ├── 04-nvidia-gpu.md
│   ├── 05-slurm.md
│   ├── 06-user-access.md
│   ├── 07-spack.md
│   ├── 08-software-stack.md
│   └── 09-access-and-storage.md
│
├── diagrams/
│   ├── cluster-architecture.mmd
│   ├── cluster-nodes.mmd
│   ├── slurm-partitions.mmd
│   ├── user-access.mmd
│   ├── software-stack.mmd
│   └── execution-workflow.mmd
│
├── images/
│   ├── cluster-overview.svg
│   ├── cluster-resources.svg
│   ├── software-stack.svg
│   └── execution-workflow.svg
│
├── data/
│   ├── nodes.json
│   ├── partitions.json
│   ├── gpus.json
│   ├── software.json
│   └── inventory-summary.json
│
├── scripts/
│   └── inventory.sh
│
└── reports/
    └── inventory-summary.md
```

A estrutura poderá ser adaptada quando necessário.

Não sobrescrever arquivos preexistentes sem autorização.

---

# 14. ETAPA 11 — SCRIPT AUTOMATIZADO DE INVENTÁRIO

Criar um script denominado:

`scripts/inventory.sh`

Esse script deverá automatizar as consultas não intrusivas do inventário.

Requisitos:

1. Compatibilidade com Bash.
2. Verificação da existência dos comandos.
3. Tratamento de erros.
4. Registro de data e horário.
5. Organização dos resultados por categoria.
6. Identificação do hostname.
7. Registro da versão do sistema operacional.
8. Consulta ao Slurm.
9. Consulta ao Spack.
10. Consulta ao CUDA e NVIDIA.
11. Consulta aos compiladores.
12. Consulta aos módulos.
13. Consulta ao armazenamento.
14. Registro das limitações encontradas.

O script deverá:

- Ser somente de leitura.
- Não exigir privilégios administrativos.
- Não realizar instalação.
- Não modificar configurações.
- Não submeter jobs.
- Não executar testes de desempenho.
- Não acessar outros nós por SSH.
- Não imprimir credenciais.

Criar funções independentes para cada categoria.

Utilizar uma função de verificação de comandos, por exemplo:

```bash
command -v comando >/dev/null 2>&1
```

Registrar mensagens de ferramentas ausentes sem interromper todo o inventário.

O script deverá armazenar os resultados em arquivos organizados dentro de `data/` ou `reports/`.

Antes de executar o script completo:

1. Revisar seu conteúdo.
2. Validar os comandos utilizados.
3. Verificar se há comandos potencialmente invasivos.
4. Executar somente após essa validação.

O script não deverá tentar obter informações privilegiadas por meios alternativos.

---

# 15. ETAPA 12 — DIAGRAMAS MERMAID

A documentação deverá conter diagramas claros, didáticos e coerentes com a infraestrutura identificada.

Os diagramas não deverão representar equipamentos ou recursos inexistentes.

### 15.1. Arquitetura geral

Criar um diagrama Mermaid `flowchart` contendo:

- Usuário.
- Nó de login.
- Gerenciador Slurm.
- Partições.
- Nós CPU.
- Nós GPU.
- GPUs identificadas.
- Armazenamento.

### 15.2. Topologia dos nós

Criar uma representação visual da infraestrutura:

- Nó de login.
- Nós CPU.
- Nós GPU.
- Quantidade de CPUs.
- Memória.
- GPUs.
- Partições.

### 15.3. Arquitetura do Slurm

Representar:

- Usuário.
- Conta.
- Partições.
- Filas.
- Nós.
- Jobs.

### 15.4. Stack de software

Criar diagrama mostrando as camadas:

```text
Aplicações Científicas
        |
Frameworks Científicos
        |
MPI / OpenMP / CUDA
        |
Compiladores
        |
Spack
        |
Sistema Operacional
        |
Hardware
```

Adaptar a representação às ferramentas efetivamente encontradas.

### 15.5. Fluxo de execução

Representar o processo:

```text
Usuário
   |
   v
Login SSH
   |
   v
Preparação do Ambiente
   |
   v
Script SBATCH
   |
   v
Slurm
   |
   v
Alocação de Recursos
   |
   +------ CPU
   |
   +------ GPU
   |
   v
Execução
   |
   v
Resultados
```

### 15.6. Requisitos dos diagramas

Utilizar:

- Mermaid `flowchart`.
- Mermaid `architecture-beta`, somente se suportado pelo renderizador.
- Mermaid `classDiagram`, quando útil.
- Subgraphs para separar componentes.
- Identificação visual de CPU, GPU, login e armazenamento.

Todos os diagramas deverão ser salvos individualmente em `diagrams/`.

O README deverá incorporar os diagramas com sintaxe Mermaid e, quando possível, também as figuras SVG correspondentes.

---

# 16. ETAPA 13 — PRODUÇÃO DE FIGURAS E ELEMENTOS GRÁFICOS

Produzir figuras que facilitem a compreensão da infraestrutura.

Priorizar SVG, pois é um formato vetorial adequado para documentação técnica.

Criar:

1. Visão geral da arquitetura.
2. Representação dos nós CPU e GPU.
3. Camadas do ambiente de software.
4. Fluxo de submissão e execução de jobs.
5. Representação da disponibilidade dos recursos.

As figuras deverão ser produzidas com base nos dados reais coletados.

Podem ser utilizados:

- Mermaid.
- Graphviz.
- Python com Matplotlib.
- SVG diretamente.
- Ferramentas de geração de diagramas.

Não utilizar imagens genéricas de clusters como se fossem fotografias da infraestrutura real.

Quando não houver fotografias reais dos equipamentos, utilizar ilustrações técnicas esquemáticas, identificadas como representações conceituais.

Não inventar modelos de servidores, GPUs, placas ou equipamentos.

---

# 17. ETAPA 14 — ELABORAÇÃO DO README.MD

O arquivo `README.md` será o principal produto do projeto.

Deverá apresentar o cluster de maneira profissional, técnica e didática.

Utilizar Markdown bem estruturado, tabelas, diagramas Mermaid, figuras SVG, links internos e referências aos arquivos complementares.

## Estrutura obrigatória do README

### 1. Apresentação

- Nome do cluster, se identificado.
- Instituição, se identificada.
- Objetivo da infraestrutura.
- Data do inventário.
- Descrição resumida.

### 2. Visão geral da infraestrutura

Apresentar:

- Quantidade de nós.
- Quantidade de nós CPU.
- Quantidade de nós GPU.
- Quantidade de GPUs.
- Quantidade de partições.
- Gerenciador de recursos.
- Sistema operacional.

Apresentar os indicadores somente quando verificados.

### 3. Arquitetura do cluster

Incluir o diagrama Mermaid da arquitetura geral.

### 4. Topologia dos nós

Tabela individualizada com:

- Hostname.
- Categoria.
- Processador.
- Núcleos.
- Threads.
- Memória.
- GPU.
- Partição.
- Estado.

### 5. Recursos computacionais

Apresentar comparações entre:

- CPU.
- GPU.
- Memória.
- Armazenamento.
- Rede.

### 6. Recursos acessíveis pelo usuário

Apresentar claramente:

- Conta atual.
- Partições autorizadas.
- Nós acessíveis.
- Recursos CPU.
- Recursos GPU.
- Limitações conhecidas.

Separar recursos globais de recursos autorizados.

### 7. Gerenciamento de recursos — Slurm

Apresentar:

- Versão.
- Partições.
- Estados dos nós.
- Políticas identificadas.
- Comandos básicos.
- Exemplo de consulta de disponibilidade.

### 8. Ambiente NVIDIA

Apresentar:

- GPUs.
- Modelo.
- Memória.
- Driver.
- CUDA Toolkit.
- NVCC.
- Bibliotecas disponíveis.

### 9. Gerenciamento de software — Spack

Apresentar:

- Versão.
- Compiladores.
- Ambientes.
- Pacotes instalados.
- Bibliotecas científicas.
- Organização do software.

### 10. Stack de software

Apresentar uma tabela com:

| Categoria | Software | Versão | Disponibilidade |
|---|---|---|---|
| Gerenciamento | Slurm | Versão | Status |
| Pacotes | Spack | Versão | Status |
| GPU | CUDA Toolkit | Versão | Status |
| Driver | NVIDIA Driver | Versão | Status |
| Compilador | GCC | Versão | Status |
| MPI | OpenMPI/MPICH | Versão | Status |
| Python | Python | Versão | Status |

### 11. Armazenamento e rede

Documentar:

- Sistemas de arquivos.
- Diretórios relevantes.
- Armazenamento compartilhado.
- Interfaces de rede.
- Tecnologias de comunicação identificadas.

### 12. Fluxo de utilização do cluster

Apresentar um diagrama Mermaid demonstrando como um usuário submete e executa um job.

### 13. Exemplos de utilização

Apresentar exemplos didáticos de comandos Slurm.

Exemplo:

```bash
sinfo
sinfo -N
squeue -u "$USER"
```

Exemplo de script SBATCH para CPU:

```bash
#!/bin/bash
#SBATCH --job-name=teste-cpu
#SBATCH --partition=PARTICAO_CPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --time=00:10:00

hostname
lscpu
```

Exemplo de script SBATCH para GPU:

```bash
#!/bin/bash
#SBATCH --job-name=teste-gpu
#SBATCH --partition=PARTICAO_GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:1
#SBATCH --time=00:10:00

hostname
nvidia-smi
```

**Atenção:** os exemplos são modelos didáticos. Substituir os nomes das partições e os parâmetros de GPU pelos valores efetivamente identificados. Não apresentar os exemplos como garantia de acesso ou autorização.

### 14. Limitações e observações

Registrar:

- Informações não acessíveis.
- Comandos indisponíveis.
- Dados inferidos.
- Limitações de permissão.
- Características que exigem confirmação administrativa.

### 15. Referências técnicas

Incluir links oficiais para:

- Slurm.
- Spack.
- NVIDIA CUDA Toolkit.
- NVIDIA Driver.
- GCC.
- OpenMPI.

### 16. Histórico do inventário

Registrar data, versão da documentação e alterações relevantes.

---

# 18. ETAPA 15 — RELATÓRIO CONSOLIDADO

Criar:

`reports/inventory-summary.md`

Esse relatório deverá apresentar uma síntese executiva contendo:

1. Resumo da infraestrutura.
2. Nós identificados.
3. Recursos CPU.
4. Recursos GPU.
5. Versões do software.
6. Recursos acessíveis pela conta atual.
7. Principais ferramentas disponíveis.
8. Limitações de acesso.
9. Informações não verificadas.
10. Recomendações para futuros levantamentos.

Incluir uma tabela comparativa dos nós.

Incluir também uma tabela comparativa do software.

---

# 19. ETAPA 16 — VALIDAÇÃO DA DOCUMENTAÇÃO

Antes de finalizar:

### 19.1. Validar dados

- Conferir a quantidade de nós.
- Conferir os nomes dos nós.
- Conferir as partições.
- Conferir os recursos CPU.
- Conferir as GPUs.
- Conferir as versões dos softwares.
- Conferir a associação da conta.
- Conferir a consistência entre inventário e README.

### 19.2. Validar arquivos

Verificar:

- Existência do README.md.
- Existência dos arquivos complementares.
- Existência dos diagramas.
- Existência das figuras.
- Integridade dos links internos.
- Sintaxe dos diagramas Mermaid.
- Consistência das tabelas.
- Ausência de informações inventadas.

### 19.3. Validar a qualidade visual

O README deverá:

- Possuir hierarquia clara de títulos.
- Utilizar tabelas legíveis.
- Conter diagramas distribuídos ao longo do texto.
- Utilizar figuras quando agregarem compreensão.
- Evitar blocos excessivamente longos.
- Utilizar linguagem técnica, mas didática.
- Ser adequado para publicação em GitHub ou GitLab.

---

# 20. ETAPA 17 — RELATÓRIO FINAL AO USUÁRIO

Ao terminar, apresentar um resumo contendo:

1. Identificação do ambiente.
2. Quantidade total de nós encontrados.
3. Quantidade de nós CPU.
4. Quantidade de nós GPU.
5. Quantidade de GPUs identificadas.
6. Partições identificadas.
7. Recursos disponíveis para a conta atual.
8. Versão do Slurm.
9. Versão do Spack.
10. Versão do CUDA Toolkit.
11. Versão do driver NVIDIA.
12. Principais compiladores e bibliotecas.
13. Arquivos gerados.
14. Limitações encontradas.

Apresentar também:

- Localização do README.md.
- Localização dos diagramas.
- Localização das figuras.
- Localização dos dados estruturados.
- Localização do script de inventário.

---

# 21. METODOLOGIA DE TRABALHO DO AGENTE

Execute o trabalho de maneira incremental.

Não tente coletar todas as informações em um único comando.

Adote o seguinte fluxo:

```mermaid
flowchart TD
    A["Início"] --> B["Identificar sessão atual"]
    B --> C["Descobrir arquitetura"]
    C --> D["Identificar nós"]
    D --> E["Caracterizar CPU e memória"]
    E --> F["Identificar GPUs e CUDA"]
    F --> G["Inventariar Slurm"]
    G --> H["Verificar acesso da conta"]
    H --> I["Inventariar Spack"]
    I --> J["Identificar stack de software"]
    J --> K["Identificar armazenamento e rede"]
    K --> L["Consolidar inventário"]
    L --> M["Gerar diagramas e figuras"]
    M --> N["Elaborar README.md"]
    N --> O["Validar documentação"]
    O --> P["Relatório final"]
```

### Regras de comportamento do agente

1. Trabalhar com evidências.
2. Não assumir características da infraestrutura.
3. Não realizar operações administrativas.
4. Não submeter jobs.
5. Não instalar ferramentas.
6. Não modificar o ambiente.
7. Não executar testes de carga.
8. Não interromper o trabalho quando uma ferramenta estiver ausente.
9. Registrar limitações.
10. Manter os arquivos organizados.
11. Evitar leituras desnecessárias de arquivos grandes.
12. Não copiar indiscriminadamente diretórios de configuração.
13. Não expor informações confidenciais.
14. Atualizar a documentação à medida que os dados forem coletados.
15. Preservar arquivos existentes.

### Critério de conclusão

O trabalho somente será considerado concluído quando:

- O inventário dos nós estiver documentado.
- A distinção entre recursos globais e recursos da conta estiver clara.
- As características de CPU e GPU estiverem documentadas conforme a evidência disponível.
- Slurm e Spack estiverem identificados.
- O ambiente NVIDIA estiver caracterizado, quando acessível.
- Os principais softwares estiverem inventariados.
- Os diagramas Mermaid estiverem produzidos.
- As figuras estiverem geradas ou suas limitações documentadas.
- O README.md estiver completo.
- Os arquivos complementares estiverem organizados.
- A documentação tiver sido validada.

**Resultado esperado:** um inventário técnico confiável, reproduzível e visualmente didático, que permita compreender a arquitetura do cluster HPC, seus recursos computacionais, seu ambiente de software e as possibilidades reais de utilização pela conta atual.