# Fábrica agêntica - Fase IMPLEMENT

Registro em texto da fase IMPLEMENT na V2. Entra depois do handoff da fase PLAN, ou com o insumo direto quando a avaliação inicial do Arquiteto leva a demanda direto ao implement. O Arquiteto é o único bot da feature.

```mermaid
flowchart LR
  A[HANDOFF do PLAN: caminho dos artefatos do plan] -- como insumo de implementação --> B[Arquiteto]
  B -- solicita ao Cursor sessão nova e dispara o modelo --> S
  subgraph S[TLC Spec Lean, modo IMPLEMENT, via Cursor, modelo informado ou padrão; review interna e commits internos]
    BU[Build: executa o que foi planejado] --> TU[Testes unitários locais]
    TU --> V{Testes e review interna: tudo verde?}
    V -- NÃO --> CO[Rodada de correção, até 3]
    CO --> TU
  end
  V -- SIM --> PU[O modelo do Cursor faz o push na branch da task, nunca na main; o push cria o PR]
  PU --> N[Modelo avisa o Arquiteto, pela notificação: push feito, PR criado]
  N --> RV[Arquiteto abre nova sessão no Cursor: fase REVIEW]
  CO -- após 3 rodadas --> AR[Arquiteto]
  AR -- avisa --> E((Humano))
```

## Peças

| Peça | O que faz |
| --- | --- |
| HANDOFF do PLAN | Entrega o caminho dos artefatos do plan (`plan.md`). |
| Arquiteto | Solicita ao Cursor a sessão nova da fase e o disparo da skill pelo modelo (só o Arquiteto dispara o Cursor). Orienta o modelo a fazer o push ao final se a verificação passar. Não escreve código. |
| TLC Spec Lean (modo implement) | Disparada via Cursor, com o modelo informado ou o padrão. Recebe só o caminho dos artefatos do plan (conferido no remoto, na branch) e executa o que foi planejado. |
| Build | A skill executa o que foi planejado. |
| Testes unitários | Rodam localmente, a partir dos critérios do `plan.md`. |
| Review interna | Subtarefa interna da skill (parte da TLC Spec Lean 3.4.0, não é fase nem agente do fluxo): ao fim do build, um sub-agente novo, que não escreveu o código, revisa uma única vez e grava o `review.md`, que começa pela linha `verified_sha`. Um único fix pass corrige os findings confirmados e, se commitar código, grava `fix_pass_sha`. Não substitui a the-judge da fase REVIEW. O build segue por fatias, com um commit por fatia, também interno da skill. |
| Rodada de correção | Até 3 rodadas, voltando a testar. |
| Escalar | Depois de 3 rodadas sem ficar verde, o Arquiteto avisa o humano. |
| Regra | Teste vermelho é parada. Não se enfraquece a asserção. |
| Handoff final | Com a verificação ok, o modelo do Cursor faz o push na branch da task (nunca na main) e o push cria o PR. O modelo avisa o Arquiteto pela notificação, e o Arquiteto abre uma nova sessão para a fase REVIEW. Se a verificação falhar, não há push do código nem PR. O PR só nasce desse push final: o push da branch nas fases anteriores é permitido (artefatos) e não abre PR; nenhuma fase anterior abre PR ou rascunho de PR, e PR aberto antes do fim do implement é desvio que o Arquiteto avisa ao humano. Detalhe na seção 12 de `arquiteto-review-merge`. O prompt de lançamento da implementação leva, de forma explícita, a ordem de que o agente NÃO deve se inscrever em eventos de PR nem de CI depois de abrir o pull request: não chamar `subscribe_github_pr` nem `subscribe_github_ci`. |

## Nota

A skill real é `tlc-spec-lean` 3.4.0 (a `tlc-plan` e a `tlc-implement` foram deprecadas e removidas em 11/12/2026). A escalada vai ao humano pelo Arquiteto.

Toda fase nova (research, plan, implement e review) começa com o Arquiteto solicitando ao Cursor que abra uma nova sessão, com contexto limpo, sem exceção. A implement começa com o Arquiteto abrindo a sessão nova, e a review também. O handoff entre fases passa sempre pelo Arquiteto, que dispara a sessão nova.

**Sem inscrição em PR/CI e arquivamento do agente da implementação (desde 13/12/2026):** o prompt de lançamento da fase IMPLEMENT inclui explicitamente a ordem de que o agente NÃO deve se inscrever em eventos de PR nem de CI depois de abrir o pull request: não chamar `subscribe_github_pr` nem `subscribe_github_ci`. Assim que a implementação terminar e a fase REVIEW for aberta, o Arquiteto arquiva imediatamente o agente da fase anterior (implementação), porque arquivar encerra o ciclo de vida do agente e impede que assinaturas de PR ou CI voltem a acordá-lo.

Quando a fase IMPLEMENT abrir grupo (regra 28), ele se chama `implement-<nome-da-feature>` (exemplo: `implement-feat-nome-da-feature`), com o nome da feature igual ao da seção criada (prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens). Regra em `../comunicacao.md`, seção 5.
