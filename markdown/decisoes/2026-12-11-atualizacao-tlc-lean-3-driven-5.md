# Decisão: atualização das skills TLC (lean 3.4.0 e driven 5.1.0) e remoção da tlc-plan e da tlc-implement

**Data:** 11/12/2026 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Complementa:** a seção 14 de `arquiteto-fases`, `2026-12-01-aprovacao-plan-no-plan-md.md` e `2026-11-27-pr-so-apos-implementacao.md` (arquivos históricos mantidos como estão).

## Contexto

A TechLeads.club publicou o release da `tlc-spec-lean` 3.4.0 e da `tlc-spec-driven` 5.1.0 e avisou que a `tlc-plan` e a `tlc-implement` estão deprecadas em favor da `tlc-spec-lean`. O Adega usava a lean 2.1.0 e a driven 4.0.0. A lean 3 não gera mais `checks.md`, `verification.md` nem `LESSONS.md`; o plano passa a ter `## Answers`, `## Must never` e `## External behavior`, e a revisão vai para `review.md` com `verified_sha` e `fix_pass_sha`.

## Decisões do Elienaldo

1. **Atualizar o Adega e adaptar a V2 juntos, agora,** antes do plan da `feat/perfil-sensorial`: Adega em `tlc-spec-lean` 3.4.0 e `tlc-spec-driven` 5.1.0; regras e documentos da V2 ajustados ao novo formato.
2. **Remover as skills deprecadas** `tlc-plan` e `tlc-implement`, no Adega (pasta de skills e lockfile) e nas regras e documentos da V2.
3. **Deixar a `fabrica-agentica` V1 (legado) intocada.**

## O que mudou na V2

- `checks.md` deixa de ser exigido: o Arquiteto confere o `plan.md` com as três seções novas antes de abrir o implement. Os critérios do `plan.md` viram os testes.
- `verification.md` e o Verifier saem do texto: entra a review interna da skill (`review.md` com `verified_sha`; um único fix pass com `fix_pass_sha`). Ela não substitui a the-judge da fase review.
- A aprovação do plan continua só no `plan.md` (a skill 3.4.0 grava a linha `**Approved**` no próprio plano).
- A regra de 3 rodadas de correção para teste vermelho continua como regra da fábrica; a skill, por conta própria, faz uma review e um fix pass.
- A `tlc-spec-driven` 5.1.0 fica instalada, mas só é usada quando o humano pedir (código legado, revisão detalhada).

## Arquivos alterados

- `skills/arquiteto-fases.md` (espelho; a skill carregável `arquiteto-fases` no box é atualizada com o mesmo conteúdo).
- `markdown/fases/fase-plan.md`, `markdown/fases/fase-implement.md`.
- `contratos/execucao-verificacao/fluxo-contrato-verificacao.md`.
- `markdown/modelos/fábrica-agêntica-v2.md`.
- Este registro.

## Pendências

- Os diagramas `.excalidraw` da V2 (plan, implement, contrato e fluxo completo) não foram alterados e ainda podem citar `checks.md`, `verification.md` ou o Verifier; ficam para revisão do Elienaldo.
- Commit e push dos dois repositórios aguardam autorização.
