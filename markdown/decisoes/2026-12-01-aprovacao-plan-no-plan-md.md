# Decisão: aprovação do plan fica só no plan.md

**Data:** 01/12/2026 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Complementa:** a seção 14 de `arquiteto-fases` e `2026-12-01-painel-desligado-sem-registros.md` (a aprovação não vai para arquivo de registro separado).

## Decisão

1. A aprovação do plan pelo humano fica só no próprio `plan.md`: a sessão do plan anota a data e a frase do humano. Nunca em arquivo de registro separado, log, arquivo de estado ou anotação automática.
2. Com o plan aprovado e `plan.md` e `checks.md` conferidos, o lançamento da sessão do implement no Cursor não pede nova aprovação do humano.
3. Foi proposta ao Elienaldo uma regra de Auto-review do app para lançar e responder agentes do Cursor nos repositórios Adega e fabrica-agentica-v2. Essa regra é do app, não da fábrica: se o Auto-review mostrar um cartão no lançamento do implement, o Arquiteto avisa o humano em uma frase e segue quando ele permitir.

## Texto canônico (seção 14 de `arquiteto-fases`)

**Aprovação do plan fica só no plan.md (desde 01/12/2026).** Quando o humano aprovar o plan, peça à sessão do plan que anote a aprovação dentro do próprio `plan.md` (data e a frase do humano). Nunca grave a aprovação em arquivo de registro separado, log, arquivo de estado ou anotação automática. Com o plan aprovado e `plan.md` e `checks.md` conferidos, o lançamento da sessão do implement no Cursor não pede nova aprovação do humano. Se o Auto-review mostrar um cartão nesse lançamento, isso é do app, não da fábrica: avise o humano em uma frase e siga quando ele permitir.

## O que mudou

- A skill `arquiteto-fases` no box, já aplicada, ganhou o bullet acima na seção 14.
- O espelho `skills/arquiteto-fases.md` no repositório foi alinhado ao arquivo aplicado (hash `1341f611`).
- O mesmo texto foi incluído em `markdown/modelos/fábrica-agêntica-v2.md` (fluxo, item Plan) e em `markdown/fases/fase-plan.md`.
- A ficha `markdown/modelos/arquiteto.md` não foi alterada.
