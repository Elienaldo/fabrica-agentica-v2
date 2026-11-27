# Decisão: PR só depois da implementação, pelo push

**Data:** 27/11/2026 (horário da Bahia)
**Pedido de:** Elienaldo
**Executado por:** Mestre de obras

## Problema
O modelo do Cursor abriu um PR na fase plan sem ser pedido. Como foi ele quem abriu, acompanhou e releu tudo no implement e na review, o que gastou tokens à toa, contra a decisão de 11/11/2026 sobre economia de contexto e handoff enxuto (seção 28 de `arquiteto-fases`).

## O que foi decidido
1. O PR só nasce do push que o modelo do Cursor faz ao final de uma implementação verificada sem erros. Research e plan não abrem PR, rascunho de PR nem push, e nunca sem solicitação.
2. Ao abrir as sessões de research, plan e implement, o Arquiteto escreve no pedido ao Cursor: "Não abra PR nem faça push antes do fim da implementação verificada; o PR só nasce desse push."
3. Verificação: ao iniciar a review, o Arquiteto confere que o PR foi criado pelo push final do implement, e não antes. PR aberto antes disso é desvio: o Arquiteto não o acompanha nem relê nas fases seguintes, registra o desvio e avisa o humano antes de seguir.
4. Nada muda nos gates existentes (review obrigatória, merge, dev e prod).

## Fontes alteradas
Skills `arquiteto-review-merge` (seção 12, principal) e `arquiteto-fases` (seção 14), na biblioteca carregável e no espelho `skills\` da V2, idênticas; `markdown\fases\fase-plan.md` (linha da TLC Spec Lean em modo plan) e `markdown\fases\fase-implement.md` (handoff final). A ficha `markdown\modelos\arquiteto.md` e a descrição do Arquiteto no app não tratam de PR, então não mudaram.

## Hashes (SHA-256, 8 primeiros)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| arquiteto-review-merge | F415A76F | ACE0CB01 |
| arquiteto-fases | 54D9841D | 5145AC6A |
| fase-plan.md | B7334DD1 | 93DAAB06 |
| fase-implement.md | 22F61649 | 0891C20E |

Backup: `Documents\backups\arquiteto-pr-so-apos-implement-20261127-0012` no PC e `/workspace/backups/arquiteto-pr-so-apos-implement-20261127-0012` no computador do Mestre de obras.

## Complemento (27/11/2026, mesmo dia)
1. **Mecanismo, não só pedido.** O modelo do Cursor abriu o PR sozinho, sem pedido do Arquiteto, então não basta não pedir. Os prompts de abertura de research e de plan passam a levar, literal e no início, um bloco obrigatório de restrição: só planejar (ou pesquisar) e reportar, sem git push e sem PR ou rascunho de PR por nenhum meio (git, gh, ferramenta de PR do Cursor) nem por iniciativa própria; se o modelo achar que precisa, para e pergunta ao Arquiteto. O texto exato está na seção 14 de `arquiteto-fases`. Ao fim do research e do plan, o Arquiteto confere que não há PR nem push da branch, e não espera a review para isso.
2. **Plan pede planejamento e checks.** A documentação já dizia que a `tlc-spec-lean` em modo plan gera `checks.md`, mas a regra do Arquiteto não pedia os checks de forma explícita. Agora o prompt do plan pede os dois entregáveis, `plan.md` e `checks.md`, e o Arquiteto só abre o implement depois de conferir que os dois existem.
3. Limite conhecido: o bloco é uma instrução ao modelo, não um bloqueio técnico. Uma proteção técnica (por exemplo, uma regra do Cursor no repositório do projeto) depende de decisão do Elienaldo.

| Arquivo | Antes do complemento | Depois |
| --- | --- | --- |
| arquiteto-review-merge | ACE0CB01 | E3DFF6E4 |
| arquiteto-fases | 5145AC6A | 0E24D975 |
| fase-plan.md | 93DAAB06 | 56CDAF85 |

Backup do complemento: `arquiteto-pr-complemento-20261127-0013`, no PC e no computador do Mestre de obras.
