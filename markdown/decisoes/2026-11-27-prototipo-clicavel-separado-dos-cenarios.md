# Decisão: protótipo clicável separado dos cenários visuais

**Data:** 27/11/2026, 01h29 (horário da Bahia)
**Pedido de:** Elienaldo
**Executado por:** Mestre de obras

## Problema
Na feature "super consulta Dega", os cenários visuais da research foram tratados como se fossem o protótipo. Com isso, a validação humana recaiu sobre quadros estáticos, e a fase pôde ser vista como pronta para o plan sem um protótipo interativo e clicável validado.

## O que foi decidido
1. Cenários visuais e protótipo são entregas diferentes e não se substituem.
2. Cenários visuais são quadros estáticos que servem para o usuário experimentar visualmente o fluxo da funcionalidade; não servem como protótipo.
3. Protótipo é uma entrega à parte, interativa e clicável, descartável e que nunca vira código de produção. Precisa da validação explícita do Elienaldo antes de seguir para o plan.
4. Para telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), o protótipo clicável é obrigatório na fase de research, junto com os cenários.
5. Os dois são entregues e validados separadamente.
6. Sem protótipo validado, quando ele for obrigatório, a research não avança para o plan. Nos demais casos, o protótipo continua entrando quando há dúvida visual ou de interação (feature nova, mudança grande de front ou pedido do humano), e o OK explícito do humano, quando houver protótipo, segue obrigatório antes do plan.

## Justificativa
O cenário visual deixa o humano ver o fluxo; o protótipo deixa clicar e experimentar a interação. Misturar os dois faz a research avançar com uma entrega que não cobre telas densas (campos, filtros, agrupamentos, ordenações). A validação em separado evita que o OK de um quadro estático conte como OK do protótipo.

## Fontes alteradas
- Skills `arquiteto-research` (principal, seção 25), `arquiteto-fases` (seções 14 e 22) e `arquiteto-regras` (§10 item 6), na biblioteca carregável do box e no espelho `skills\` da V2, que ficaram idênticos.
- `markdown\fases\fase-research.md` e `markdown\fases\fase-plan.md`.
- Fichas `markdown\modelos\arquiteto.md` e `markdown\modelos\fábrica-agêntica-v2.md`, e o README da V2.
- `contratos\execucao-verificacao\fluxo-contrato-verificacao.md`, para não ficar contraditório com a regra do Arquiteto.
- Texto completo novo da descrição do Arquiteto no app preparado em `/workspace/devlocal4/arquiteto-descricao-nova.md`, alinhado à ficha; a descrição no app não foi aplicada neste pacote.

## Pendências
- Aplicar no app a descrição nova do Arquiteto (o texto está pronto no box).
- Sem commit e sem push, como pedido.
- As skills `supervisor-fases` e `supervisor-research` no box ainda falam só em "protótipo", sem a distinção; não afirmam que cenários visuais são o protótipo e ficaram fora deste pacote (regra do bot Arquiteto).
- `checklist-v2.html` tem uma observação histórica de 15/11/2026 no card da fase research ("O OK do humano ao protótipo continua antes do plan"); não foi alterada por ser histórico do card.
- Os diagramas Excalidraw (`excalidraw/research/fase-research.excalidraw`, `excalidraw/plan/fase-plan.excalidraw`, `excalidraw/contrato/fluxo-contrato-verificacao.excalidraw` e os de visão geral) não foram atualizados neste pacote.

## Hashes (SHA-256, 8 primeiros)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| `arquiteto-research` (box e PC) | 866AE4AA | 28933B47 |
| `arquiteto-fases` (box e PC) | 0E24D975 | 21A473FE |
| `arquiteto-regras` (box e PC) | FE0CE31E | 3B8CB7D1 |
| `markdown\modelos\arquiteto.md` | 3C1E3F08 | 1B1925AB |
| `markdown\modelos\fábrica-agêntica-v2.md` | 7DE0BA7B | C3A42F72 |
| `README.md` | 433670B8 | 217FE9BC |
| `markdown\fases\fase-research.md` | 9CC674D6 | 54091D42 |
| `markdown\fases\fase-plan.md` | 56CDAF85 | D3036B77 |
| `contratos\execucao-verificacao\fluxo-contrato-verificacao.md` | 0C6658F5 | EDA57CE6 |
| Descrição do Arquiteto no app (texto preparado; app ainda na atual) | 31539BFA | F573AF64 |

Backup: `Documents\backups\prototipo-separado-cenarios-20261127-0133` (PC) e `/workspace/backups/prototipo-separado-cenarios-20261127-0133` (box).
