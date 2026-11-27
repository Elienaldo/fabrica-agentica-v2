# Decisão: dev e prod atualizados por scripts locais no PC do humano

**Data:** 27/11/2026 (horário da Bahia)
**Pedido de:** Elienaldo
**Executado por:** Mestre de obras

## Problema
A skill `arquiteto-review-merge` (seção 13) e a fase REVIEW mandavam o modelo do Cursor "subir o ambiente dev e devolver o link" e instalar a correção em dev e prod. O modelo roda na nuvem, sem acesso ao PC do Elienaldo. Na sessão de review `fix-foto-colada-adicionar-dose-garrafa` (20/11/2026), ele subiu um dev provisório na própria VM, com `go run`, Vite e um túnel temporário, sobre um banco vazio. Também compilou os dois `.exe` para Windows, que ficaram só na nuvem, e deixou a troca em `D:\Projetos\Adega` como passo manual. Nenhuma doc dizia quem fazia essa troca.

## O que foi decidido
1. O modelo do Cursor não sobe dev nem prod e não devolve link de ambiente.
2. Os ambientes ficam no PC do Elienaldo (`D:\Projetos\Adega`) e são atualizados por dois scripts no repositório do Adega:
   - `atualizar-dev.ps1`, que cuida só do `AdegaDev.exe`, na porta 8081.
   - `atualizar-prod.ps1`, que cuida só do `Adega.exe`, na porta 8080, e exige `-Confirmo`.
3. Cada script faz o seguinte, nesta ordem:
   - busca o `origin/main` numa pasta de trabalho separada (`..\adega-build-dev` ou `..\adega-build-prod`);
   - gera só o executável do seu ambiente, com base no `build-exes.ps1`;
   - para o processo antigo, pelo caminho exato;
   - copia o banco do ambiente para `..\adega-backups`;
   - troca o binário, sem substituir sqlite, config nem fotos;
   - sobe com `abrir-adegadev.ps1` ou `abrir-adega.ps1`;
   - confere a porta e, se ela não responder, volta o binário anterior.
4. **Gate:** nenhum script roda sem autorização explícita do Elienaldo. Quem roda é o Arquiteto, no PC dele (Shell com machineId, com aprovação local), ou o próprio Elienaldo, com o comando que o Arquiteto mandar. A regra de subir em dev e prod juntos continua: com a confirmação, rodam os dois scripts a partir do mesmo commit do `main`, e nunca só prod.

## Fontes alteradas
- Skill `arquiteto-review-merge`, seção 13, alterada na biblioteca carregável e no espelho `skills\` da V2, que ficaram idênticos.
- `markdown\fases\fase-review.md`: diagrama do dev, nova seção "Ambientes dev e prod: scripts locais" e itens 3 e 4 da subida.
- Scripts novos em `D:\Projetos\Adega`, ainda sem commit.

## Pendências
- Os scripts ainda não foram rodados.
- O commit no Adega depende do pedido do Elienaldo. O `main` local tem alterações não commitadas, então o commit deve sair por branch ou worktree.
- Outros textos ainda falam em "link do dev" de forma resumida: `arquiteto-regras`, `arquiteto-comunicacao-humana`, as fichas `markdown\modelos\arquiteto.md` e `fábrica-agêntica-v2.md`, e o README da V2. Só serão alinhados se o Elienaldo pedir.

## Hashes (SHA-256, 8 primeiros)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| `arquiteto-review-merge` (box e PC) | E3DFF6E4 | 9DF14C5A |
| `markdown\fases\fase-review.md` | CF700805 | BB4ACC6D |
| `D:\Projetos\Adega\atualizar-dev.ps1` | (não existia) | 3DFFCB2A |
| `D:\Projetos\Adega\atualizar-prod.ps1` | (não existia) | DDFD6CA0 |

Backup: `Documents\backups\dev-prod-scripts-locais-20261127-0055` (PC) e `/workspace/backups/dev-prod-scripts-locais-20261127-0055` (box).

## Complemento (27/11/2026, 01h, Bahia): quem roda os scripts é o modelo do Cursor
Decisão do Elienaldo: com a autorização explícita dele, o Arquiteto solicita ao modelo do Cursor que rode `D:\Projetos\Adega\atualizar-dev.ps1` (dev) ou `D:\Projetos\Adega\atualizar-prod.ps1 -Confirmo` (prod) na máquina dele. O Arquiteto não executa os scripts, e isso substitui o item 4 acima, que dava ao Arquiteto ou ao humano a execução. O gate da autorização explícita continua.

**Requisito técnico:** o modelo só alcança o PC se a sessão do Cursor rodar no worker privado do Cursor nesse PC (`agent worker start`). Uma sessão na nuvem comum não tem acesso. Em 27/11/2026, por volta de 00h55, nenhum worker privado estava conectado. Sem worker, o Arquiteto avisa o humano em vez de pedir a subida.

**Textos com "link do dev" corrigidos para apontar aos scripts locais:** `arquiteto-regras`, `arquiteto-comunicacao-humana`, as fichas `markdown\modelos\arquiteto.md` e `fábrica-agêntica-v2.md`, o README da V2 e a descrição do Arquiteto no app (mesmo texto do item 6 da ficha).

| Arquivo | Antes | Depois |
| --- | --- | --- |
| `arquiteto-review-merge` (box e PC) | 9DF14C5A | E8777828 |
| `arquiteto-regras` (box e PC) | 1155BC26 | 2FF156CF |
| `arquiteto-comunicacao-humana` (box e PC) | B42A11AD | C7D23B00 |
| `markdown\modelos\arquiteto.md` | 494F0316 | 4F35B366 |
| `markdown\modelos\fábrica-agêntica-v2.md` | 0DF671D8 | 255EB974 |
| `README.md` | 973641E5 | 5B7CD5EC |
| `markdown\fases\fase-review.md` | BB4ACC6D | 25D0AFCB |
| Descrição do Arquiteto no app | 6CA43340 | 7FC407C8 |

Backup: `Documents\backups\dev-prod-cursor-roda-scripts-20261127-0100` (PC) e `/workspace/backups/dev-prod-cursor-roda-scripts-20261127-0100` (box).

## Complemento (27/11/2026, 01h05, Bahia): quem roda os scripts é o próprio Arquiteto
Decisão do Elienaldo: com a autorização explícita dele, o próprio Arquiteto executa direto no PC `D:\Projetos\Adega\atualizar-dev.ps1` (dev) e `D:\Projetos\Adega\atualizar-prod.ps1 -Confirmo` (prod). O modelo do Cursor não roda esses scripts. Isso substitui o complemento anterior. O gate da autorização explícita continua. Saem a exigência do worker privado do Cursor (`agent worker start`) e o aviso de worker ausente.

**Por quê:** o Arquiteto já tem acesso ao PC, isso evita um passo extra, evita gastar tokens com o worker, e o modelo não precisa acessar a máquina local.

A correção dos textos de "link do dev" continua valendo, agora apontando para o Arquiteto como quem roda os scripts.

| Arquivo | Antes | Depois |
| --- | --- | --- |
| `arquiteto-review-merge` (box e PC) | E8777828 | E0305225 |
| `arquiteto-regras` (box e PC) | 2FF156CF | FE0CE31E |
| `arquiteto-comunicacao-humana` (box e PC) | C7D23B00 | 524E9ACD |
| `markdown\modelos\arquiteto.md` | 4F35B366 | 3C1E3F08 |
| `markdown\modelos\fábrica-agêntica-v2.md` | 255EB974 | 7DE0BA7B |
| `README.md` | 5B7CD5EC | 433670B8 |
| `markdown\fases\fase-review.md` | 25D0AFCB | CFB01BF5 |
| Descrição do Arquiteto no app | 7FC407C8 | 31539BFA |

Backup: `Documents\backups\arquiteto-executa-scripts-20261127-0102` (PC) e `/workspace/backups/arquiteto-executa-scripts-20261127-0102` (box).
