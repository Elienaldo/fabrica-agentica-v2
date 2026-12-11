# Fábrica agêntica - Fase PLAN

Registro em texto da fase PLAN na V2. O Arquiteto é o único bot da feature: recebe os insumos, abre a sessão nova no Cursor e confere o resultado. Esta fase fica entre o pedido de feature (ou a fase RESEARCH) e a fase IMPLEMENTAÇÃO.

```mermaid
flowchart LR
  A["Pedido de feature"] --> B["Arquiteto"]
  B --> D{"5 perguntas e avaliação: o Arquiteto decide a fase"}
  D -- "research" --> R["Fase RESEARCH: entrega o design doc ou PRD"]
  R -- "design doc ou PRD, cenários visuais e o protótipo validado pelo humano, quando houver ou for obrigatório" --> AR["Arquiteto: recebe os insumos e decide se é plan"]
  D -- "plan, sem research: solicitação direta" --> AR
  AR -- "1. solicita ao Cursor a abertura da sessão nova da fase plan" --> CS["Cursor: sessão nova, contexto limpo, no início da fase plan"]
  CS -- "2. na sessão nova, dispara a skill" --> M["Modelo do Cursor: TLC Spec Lean, modo PLAN, modelo informado ou padrão"]
  M -- "a skill gera o plano" --> H["Artefato da skill: plan.md, com Answers, Must never e External behavior; STATE.md quando há decisão duradoura"]
  M -- "3. notificação de conclusão" --> AR2["Arquiteto: confere o resultado"]
  AR2 --> C{"falhou ou precisa de humano?"}
  C -- "SIM" --> HU(("Humano"))
  C -- "NÃO: pasta como insumo de implementação" --> I["Fase IMPLEMENTAÇÃO: os critérios do plan.md viram os testes"]
```

## Peças

| Peça | O que faz |
| --- | --- |
| Pedido de feature | Entrada da fase. |
| Arquiteto | Responde às 5 perguntas de classificação, recebe os insumos (design doc, PRD ou solicitação direta) e decide a fase. Solicita ao Cursor a abertura da sessão nova da fase plan, com contexto limpo. Recebe a notificação de conclusão e confere o resultado. Faz a comunicação com o humano. |
| 5 perguntas | 1. Muda arquitetura? 2. Afeta mais de um serviço, ou um componente de que muitos dependem? 3. Tem ambiguidade de requisito? 4. É difícil de desfazer? Mexe em dados persistidos, faz migração ou quebra contrato de API? 5. Toca autenticação, permissões, dados pessoais ou segredos? Com as respostas e a avaliação, o Arquiteto decide a fase: research, plan ou implement. Não há roteamento fixo. |
| Fase RESEARCH | Entrega o design doc ou PRD que alimenta o plan, os cenários visuais quando houver, e o protótipo quando houver ou for obrigatório, depois do OK explícito e separado do humano a cada entrega. Cenários visuais não substituem o protótipo. |
| TLC Spec Lean (modo plan) | O Arquiteto abre a sessão nova, com contexto limpo, e nela o modelo (informado ou padrão) dispara a skill, com projeto, feature e modelo. Recebe só o caminho do design doc ou PRD na branch da feature, ou a solicitação direta. Se houver protótipo, registra a referência a ele no `plan.md`; não registra cenários visuais como se fossem o protótipo. Quando o protótipo for obrigatório, essa referência é condição para o plan. Gera o `plan.md` (critérios em EARS, `## Answers` com as respostas literais do humano, `## Must never`, `## External behavior` e portas sem volta; antes de chegar ao humano, um sub-agente novo tenta quebrar o plano quando há escrita em terceiro ou porta sem volta), salvo onde a própria skill define, na branch da feature, e registra em `STATE.md` as decisões duradouras. A `tlc-spec-lean` 3.4.0 não gera `checks.md`, `verification.md` nem `LESSONS.md`; o `review.md` só nasce depois do build. Não cria tasks. O prompt pede de forma explícita o plano (`plan.md`); o Arquiteto confere que ele traz as três seções antes do implement. O prompt leva também, literal, o bloco de restrição da fase: só planejar e reportar, sem PR nem rascunho de PR por nenhum meio nem por iniciativa própria; o git push é permitido só na branch da feature, nunca na `main`, e os artefatos ficam onde a skill os salva (seção 14 de `arquiteto-fases`). Ao fim, o Arquiteto confere que o `plan.md` existe no remoto, na branch, e que não há PR nem rascunho de PR; o PR só nasce do push ao fim do implement (seção 12 de `arquiteto-review-merge`). |
| Handoff | Ao concluir, o modelo notifica o Arquiteto, que confere o resultado. Se falhou ou precisa de humano, o Arquiteto avisa o humano. Se deu certo, o Arquiteto confere o `plan.md` e pede a aprovação do plan ao humano. A aprovação fica só no `plan.md`; com o plan aprovado, o Arquiteto abre a sessão nova do implement, sem pedir nova aprovação (seção 14 de `arquiteto-fases`). |
| Fase IMPLEMENTAÇÃO | Os critérios do `plan.md` viram os testes da implementação. |

## Nota

A skill real é `tlc-spec-lean`, na versão 3.4.0 (a `tlc-spec-driven` 5.1.0 só entra se o humano pedir, por exemplo para código legado). A `tlc-plan` e a `tlc-implement` foram deprecadas pela TLC e removidas da fábrica em 11/12/2026; a `tlc-spec-lean` faz as duas coisas. Registro em `../decisoes/2026-12-11-atualizacao-tlc-lean-3-driven-5.md`.

**Aprovação do plan fica só no plan.md (desde 01/12/2026).** Quando o humano aprovar o plan, peça à sessão do plan que anote a aprovação dentro do próprio `plan.md` (data e a frase do humano). Nunca grave a aprovação em arquivo de registro separado, log, arquivo de estado ou anotação automática. Com o plan aprovado e o `plan.md` conferido, o lançamento da sessão do implement no Cursor não pede nova aprovação do humano. Se o Auto-review mostrar um cartão nesse lançamento, isso é do app, não da fábrica: avise o humano em uma frase e siga quando ele permitir.

Toda comunicação da fase passa pelo Arquiteto: Arquiteto → Cursor → Arquiteto.

Toda fase nova (research, plan, implement e review) começa com o Arquiteto solicitando ao Cursor que abra uma nova sessão, com contexto limpo, sem exceção. No plan, o Arquiteto abre a sessão nova e só então passa as informações. O handoff entre fases passa sempre pelo Arquiteto, que dispara a sessão nova.

Quando a fase PLAN abrir grupo (regra 28), ele se chama `plan-<nome-da-feature>` (exemplo: `plan-feat-nome-da-feature`), com o nome da feature igual ao da seção criada (prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens). Regra em `../comunicacao.md`, seção 5.
