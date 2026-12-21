# 07 — Inventário do Spack

> Coleta: **2026-12-21T19:15**. Fontes: `command -v spack`, `~/spack/bin/spack --version`, `spack location -r`, `spack compiler list`, `spack env list`, `spack find`, `ls`.

## 7.1 Spack no cluster

| Item | Valor | Classificação |
|---|---|---|
| `spack` no `PATH` | **NÃO** (`command -v spack` vazio) | VERIFICADO |
| Instalação do sistema | não encontrada em `/opt/spack`, `/opt/share/spack`, `/opt/fast/spack` | VERIFICADO |
| `$SPACK_ROOT` | vazia | VERIFICADO |
| `$SPACK_ENV` | vazia | VERIFICADO |
| `$SPACK_USER_CONFIG_PATH` | vazia | VERIFICADO |
| `~/.spack` | não existe | VERIFICADO |
| Módulo `spack` | **não disponível** em `module avail` | VERIFICADO |
| Instalação pessoal do usuário | `/home/cimatec/william.vianna/spack` **existe** | VERIFICADO |

**Conclusão:** o Spack **não é parte da instalação institucional** do cluster. Existe apenas uma cópia clonada pelo usuário em `~/spack`, não carregada no ambiente.

## 7.2 Cópia do usuário

| Item | Valor | Classificação |
|---|---|---|
| Caminho | `/home/cimatec/william.vianna/spack` | VERIFICADO |
| `spack --version` | **1.3.0.dev0** (`a94a38fc9a0cd37f67a2799a09717ef95238dcf2`) | VERIFICADO |
| `spack location -r` | `/home/cimatec/william.vianna/spack` | VERIFICADO |
| Compiladores detectados | `gcc@8.5.0` (somente) | VERIFICADO |
| Ambientes (`spack env list`) | **nenhum** | VERIFICADO |
| Pacotes instalados (`spack find`) | **nenhum** | VERIFICADO |
| Conteúdo top-level | `bin`, `etc`, `lib`, `share`, `var` (clone padrão) | VERIFICADO |

Conteúdo do clone (nomes de arquivos confirmados): `bin`, `CHANGELOG.md`, `CITATION.cff`, `conftest.py`, `COPYRIGHT`, `etc`, `lib`, `LICENSE-APACHE`, `LICENSE-MIT`, `NEWS.md`, `NOTICE`, `pyproject.toml`, `pytest.ini`, `README.md`, `SECURITY.md`, `share`, `var`.

## 7.3 Ausência de ambientes e pacotes

O `spack find` retornou saída vazia, coerente com um clone recém-feito sem instalações por Spack. Não há `spack.yaml`, `spack.lock` nem diretório de ambiente (`var/spack/environments/`) configurado no clone.

O usuário também tem em `~/env-spack/env-spack-inventory-ogbon` este próprio repositório de inventário, e em `~/env-spack/env-spack-mm-agent-benckmarks-ogbon` outro projeto — **não inspecionado** por estar fora do escopo.

## 7.4 Relação com o módulo Lmod

O cluster não usa Spack para distribuir software; usa **Lmod** com módulos em `/opt/share/modules/modulefiles` (ver `08-software-stack.md`). Portanto, para o usuário:

| Prioridade | Caminho |
|---|---|
| 1 | `module load <software>` (stack institucional, Lmod) |
| 2 | `~/spack/bin/spack` para instalar software pessoal — não validado neste levantamento |

## 7.5 O que não foi verificado

| Item | Motivo |
|---|---|
| Funcionamento de `spack install` no cluster | Fora do escopo — instalaria software; não executado |
| Compilador aceito pelo Spack (`gcc@8.5.0` apenas) | `spack compiler list` retornou só `gcc@8.5.0`; outros compiladores descarregados |
| Repositório de pacotes (`spack repo list`) | Não executado |
| Configuração do Spack (`spack config get`) | Não executado |
| Módulos gerados por Spack | Não existem (nenhum pacote instalado) |
