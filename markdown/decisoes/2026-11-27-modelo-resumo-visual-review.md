# Decisão: modelo do resumo visual da review

**Data:** 27/11/2026, 23h36 (horário da Bahia)
**Pedido de:** Elienaldo
**Executado por:** Mestre de obras
**Atualização (28/11/2026):** o item 4 (paleta clara) foi substituído pela paleta de fundo preto. Ver `2026-11-28-resumo-review-fundo-preto.md`.

## Problema
O resumo visual da review já era gerado pelo Arquiteto depois da the-judge, mas não havia um modelo obrigatório. Cada HTML saía com estrutura e tom diferentes, e a V2 não tinha um padrão para o Arquiteto seguir.

## O que foi decidido
1. O Arquiteto usa obrigatoriamente o modelo `exemplos/review-visual/modelo-resumo-review.html` para o resumo visual da review.
2. As seções fixas do modelo, nesta ordem, são: cabeçalho; veredito com selo; contagem; legenda dos tipos; precisa da sua decisão (ou "Nada para decidir"); blockers; should fix; nits; próximo passo; checagens.
3. O selo do veredito é Aprovado, Aprovado com ressalvas ou Bloqueado. "Aprovado com ressalvas" vale só quando há should fix aberto; nit aberto continua Aprovado, porque o merge pode seguir. Bloqueado vale quando há blocker aberto.
4. A paleta do modelo é a clara, no estilo do PR 7, pensada para leitura no app do Grok Bot; não se usa a paleta escura dos resumos dos PRs 13 e 14.
5. Checagens (testes e CI) são seção obrigatória. Se nenhuma checagem rodou, o Arquiteto escreve "Nenhuma checagem rodou". A seção não é removida.
6. O modelo traz uma legenda fixa, logo abaixo dos cartões de contagem, com uma linha para cada tipo, em linguagem simples: Blocker é problema sério que impede o merge e precisa ser resolvido antes; Should fix deveria ser corrigido (não quebra o app agora, mas vale corrigir antes ou logo depois do merge); Nit é detalhe pequeno de acabamento (nome, estilo), não muda o funcionamento e pode ficar para depois.

## Justificativa
O resumo visual é um resultado exclusivo da Fábrica Agêntica. Sem modelo, o humano recebe HTMLs diferentes a cada review, e a decisão (blockers, should fix e o que precisa dele) fica mais difícil de ler. O modelo, a legenda e as checagens obrigatórias deixam o resultado previsível.

## Fontes alteradas
- Skill `arquiteto-review-merge` (passo "Resumo visual" da seção 17), na biblioteca carregável do box e no espelho `skills\` da V2, que ficaram idênticos.
- `markdown\fases\fase-review.md` (linha Resumo visual), `markdown\modelos\arquiteto.md`, `markdown\modelos\fábrica-agêntica-v2.md` (item 6 Review e saída the-judge) e `contratos\execucao-verificacao\fluxo-contrato-verificacao.md` (linha 6. Review).
- `exemplos\review-visual\`: modelo, versão preenchida do PR 7, print e README da pasta.
- README principal da V2, com a seção visível "Resumo visual da review (exclusivo da Fábrica)".
- Texto completo novo da descrição do Arquiteto no app preparado em `/workspace/modelo-review-visual/arquiteto-descricao-nova.md`, alinhado à ficha; a descrição no app não foi aplicada neste pacote.
- As skills `arquiteto-regras` e `arquiteto-fases` não citam o resumo visual e não foram alteradas.

## Pendências
- Aplicar no app a descrição nova do Arquiteto (o texto está pronto no box).
- Sem commit e sem push, como pedido.

## Hashes (SHA-256, 8 primeiros)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| `arquiteto-review-merge` (box e PC) | E0305225 | 637B7514 |
| `markdown\fases\fase-review.md` | 96581628 | 4A5B2B95 |
| `markdown\modelos\arquiteto.md` | 1B1925AB | 5FF63AF6 |
| `markdown\modelos\fábrica-agêntica-v2.md` | C3A42F72 | D3B9D138 |
| `contratos\execucao-verificacao\fluxo-contrato-verificacao.md` | EDA57CE6 | 6DE1CF74 |
| `README.md` | E614BBE2 | DBFB8956 |
| `exemplos\review-visual\README.md` | 8187E66C | F3C32AD3 |
| `exemplos\review-visual\modelo-resumo-review.html` | (novo) | C8F5ADE4 |
| `exemplos\review-visual\exemplo-pr07-no-modelo.html` | (novo) | 0A2F2373 |
| `exemplos\review-visual\exemplo-pr07.png` | (novo) | B70A4FE5 |
| Descrição do Arquiteto no app (texto preparado; app ainda na atual) | F573AF64 | 8CAE547E |

Backup: `backups\modelo-review-visual-20261127-2336` (PC) e `/workspace/backups/modelo-review-visual-20261127-2336` (box).
