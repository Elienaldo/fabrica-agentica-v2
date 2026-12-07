# Exemplos do resumo visual da review

Na fase de review, o Arquiteto transforma os findings da skill the-judge num HTML visual, em linguagem simples, para o humano decidir. O HTML é visto no app do Grok Bot. O Arquiteto usa obrigatoriamente o modelo [modelo-resumo-review.html](modelo-resumo-review.html).

O modelo tem seções fixas: cabeçalho, veredito com selo, contagem, legenda dos tipos, precisa da sua decisão, blockers, should fix, nits, próximo passo e checagens. A legenda explica Blocker, Should fix e Nit para quem não é técnico. Checagens são obrigatórias: se nenhuma rodou, o texto é "Nenhuma checagem rodou". O selo do veredito é Aprovado, Aprovado com ressalvas (só quando há should fix aberto) ou Bloqueado. A paleta é de fundo preto.

Esse resumo visual é um resultado exclusivo da Fábrica Agêntica.

Há uma versão preenchida do modelo com a review do PR #1 do Dama do Ouro (feat-dama-do-ouro-research; [1ª rodada](https://github.com/Elienaldo/dama-do-ouro/pull/1#pullrequestreview-6214655339) e [2ª rodada](https://github.com/Elienaldo/dama-do-ouro/pull/1#pullrequestreview-6214669041)): [exemplo-pr07-no-modelo.html](exemplo-pr07-no-modelo.html). the-judge, rodada 2 de 3. Veredito Bloqueado; 3 blockers (0 corrigidos, 3 abertos), 4 should-fix (1 corrigido, 3 abertos) e 1 nit (1 corrigido, 0 abertos).

Visualização:

![Resumo visual da review do PR #1 do Dama do Ouro, rodada 2](exemplo-dama-pr01-v3.png)

## Exemplos reais

| Arquivo | PR | Feature | O que ilustra |
| --- | --- | --- | --- |
| [pr07-ambiente-dev-rodada1.html](pr07-ambiente-dev-rodada1.html) | PR #7 | feat-ambiente-dev-testes-locais (req-20261113-001) | Estrutura completa: contagem de blockers, should fix e nits, e seção de decisão humana. |
| [pr11-foto-colada.html](pr11-foto-colada.html) | PR #11 | Correção da foto colada | Should fix aberto, com pedido de decisão humana antes de corrigir. |
| [pr13-consulta.html](pr13-consulta.html) | PR #13 | Nova Consulta | Aprovado (duas rodadas). Sem problema grave e sem ajuste importante. Três nits já corrigidos. |
| [pr14-ajustes-consulta.html](pr14-ajustes-consulta.html) | PR #14 | Ajustes da Consulta e do menu (v1.3) | Aprovado. Sem problema grave e sem ajuste importante. Um nit já corrigido. Junto com o PR #13, é um dos exemplos mais recentes. |
| [pr17-fornecedores.html](pr17-fornecedores.html) | PR #17 | feat-refatoracao-fornecedores-adega | Aprovado (rodada 2). Should fix e nit já corrigidos. Exemplo no visual de fundo preto. |

Há também um exemplo em Page (não é arquivo HTML) da decisão da review do PR #4 (Fornecedores): [PR 4 · Decisão da review de Fornecedores](https://cursor.com/canvas/store-cd3ab03d-ef33-48b9-85a4-d796d059d2e0/abcdbb61-2445-4c21-ab3f-07766540a6ea).
