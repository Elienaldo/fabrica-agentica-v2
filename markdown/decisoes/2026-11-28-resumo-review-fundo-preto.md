# Decisão: paleta de fundo preto no resumo visual da review

**Data:** 28/11/2026, 23h50 (horário da Bahia)
**Pedido de:** Elienaldo
**Executado por:** Mestre de obras
**Substitui:** o item 4 (paleta clara) de `2026-11-27-modelo-resumo-visual-review.md`. Os demais itens daquela decisão (modelo obrigatório, seções fixas, selo, checagens e legenda) permanecem.

## Problema
O modelo oficial do resumo visual da review usava paleta clara. O Elienaldo aprovou uma versão com fundo preto (exemplo do PR #17) e pediu que esse visual passasse a ser o oficial.

## O que foi decidido
1. A paleta oficial do modelo `exemplos/review-visual/modelo-resumo-review.html` passa a ser a de fundo preto. A estrutura do modelo não muda.
2. No fim do `<style>` entra o bloco aprovado no exemplo do PR #17, que sobrescreve as variáveis de `:root` (`--bg #000`, `--card #0f0f0f`, `--line #262626`, `--text #e5e7eb`, `--muted #9ca3af` e fundos escuros para verde, âmbar e azul) e o fundo do `code`, das tags e dos status. A paleta clara deixa de ser a oficial.
3. O exemplo visível no README da V2 (versão preenchida do PR 7 e o PNG) foi regenerado nesse visual. O exemplo preenchido do PR #17 ficou em `exemplos/review-visual/pr17-fornecedores.html`.

## Justificativa
Decisão do Elienaldo, depois de aprovar a versão preta do resumo da review do PR #17, para leitura no app do Grok Bot.

## Fontes alteradas
- `exemplos\review-visual\modelo-resumo-review.html`, no box (`/workspace/modelo-review-visual/`) e no PC, que ficaram idênticos.
- `exemplos\review-visual\exemplo-pr07-no-modelo.html` e `exemplo-pr07.png` (regenerados no visual preto; o PNG é o que o README principal da V2 exibe).
- `exemplos\review-visual\pr17-fornecedores.html` (novo; cópia do exemplo preenchido do PR #17).
- `exemplos\review-visual\README.md` (paleta e linha do PR #17).
- Este registro, e nota de atualização em `markdown\decisoes\2026-11-27-modelo-resumo-visual-review.md`.
- A descrição do Arquiteto no app e as skills `arquiteto-*` (box e espelho `skills\` da V2) não citam a paleta e não foram alteradas. Os docs `markdown\fases\fase-review.md`, `markdown\modelos\arquiteto.md`, `markdown\modelos\fábrica-agêntica-v2.md`, `contratos\execucao-verificacao\fluxo-contrato-verificacao.md` e o README principal da V2 também não citam a paleta e não foram alterados.

## Pendências
- Sem commit e sem push, como pedido.

## Hashes (SHA-256, 8 primeiros)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| `exemplos\review-visual\modelo-resumo-review.html` (box e PC) | C8F5ADE4 | B4553372 |
| `exemplos\review-visual\exemplo-pr07-no-modelo.html` (box e PC) | 0A2F2373 | C4B85152 |
| `exemplos\review-visual\exemplo-pr07.png` (box e PC) | B70A4FE5 | 2FB58711 |
| `exemplos\review-visual\pr17-fornecedores.html` | (novo) | C1D5839D |
| `exemplos\review-visual\README.md` | F3C32AD3 | 14E9C87C |
| `markdown\decisoes\2026-11-27-modelo-resumo-visual-review.md` | 9D24E073 | 2C6577E3 |
| Descrição do Arquiteto no app | (não cita a paleta; não alterada) | 8CAE547E |

Backup: `backups\modelo-review-black-20261128-2347` (PC) e `/workspace/backups/modelo-review-black-20261128-2347` (box).
