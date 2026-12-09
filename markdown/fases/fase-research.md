# Fábrica agêntica - Fase RESEARCH (fundo preto)

Registro em texto da fase RESEARCH na V2. O Arquiteto é o único bot da feature e conduz a research sozinho.

```mermaid
flowchart LR
  AR[ARQUITETO] -- pedido de feature --> D1{5 perguntas e avaliação: o Arquiteto decide a fase}
  D1 -- research --> T
  subgraph T[RESEARCH CONDUZIDA PELO ARQUITETO]
    E1[ESCOPO, PRIORIDADE E COMO TÉCNICO]
    FE[EXPERIÊNCIA, CENÁRIOS VISUAIS E PROTÓTIPO]
    AD[OBJEÇÕES: MATRIZ]
  end
  GM[[SKILL grill-with-ui]] -.-> T
  WF[[SKILL wayfinder opcional: decide o Arquiteto]] -.-> T
  PR[[SKILL prototype]] -.-> T
  T -- pergunta que só o humano responde --> H((HUMANO))
  H -- resposta registrada --> T
  T -- matriz --> D2{TODA OBJEÇÃO COM RESPOSTA REGISTRADA?}
  D2 -- NÃO: escolha sem resolução --> H
  H -- decisão registrada na matriz --> T
  D2 -- SIM --> DD[SAÍDA: DESIGN DOC OU PRD]
  DD -- cenários e, quando houver ou for obrigatório, o protótipo --> HV{OK HUMANO SEPARADO A CADA ENTREGA?}
  HV -- SIM --> PL[FASE PLAN]
  DD -- sem protótipo obrigatório e sem protótipo --> PL
```

| Peça | Forma | O que faz |
| --- | --- | --- |
| Arquiteto | caixa | Recebe o pedido, responde SIM ou NÃO às 5 perguntas de classificação e, com as respostas e a avaliação, decide a fase. |
| 5 perguntas | losango | 1. Muda arquitetura? 2. Afeta mais de um serviço, ou um componente de que muitos dependem? 3. Tem ambiguidade de requisito? 4. É difícil de desfazer? Mexe em dados persistidos, faz migração ou quebra contrato de API? 5. Toca autenticação, permissões, dados pessoais ou segredos? Com as respostas e a avaliação, o Arquiteto decide a fase: research, plan ou implement. Não há roteamento fixo. |
| Research conduzida pelo Arquiteto | caixa | O Arquiteto decide escopo, prioridade e o como técnico, com a prioridade única de entregar valor ao usuário; decide a experiência com base nas práticas atuais de UX e UI, cria cenários visuais (quadros estáticos do fluxo, que não servem como protótipo) e cria o protótipo (interativo e clicável) quando há dúvida visual ou de interação e, de forma obrigatória, em telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), junto com os cenários; e levanta as objeções ao que está sendo decidido. |
| Skills grill-with-ui (Jason Ku: https://github.com/jasonku09/grill-with-ui), wayfinder (opcional), prototype | caixa tracejada de cantos retos | Entrevista com interface HTML e perguntas duras; mapa de projeto muito grande (decide o Arquiteto; humano só se ele não conseguir); protótipo descartável, interativo e clicável (não é cenário visual). |
| Matriz de objeções | losango | Objeções claras e enumeradas, cada uma com o porquê, as causas, os riscos e os possíveis problemas futuros, e com resposta, evidências/limites, decisão ou estado e motivo. Nenhuma objeção sem resposta registrada segue para a síntese. |
| Humano | círculo | Responde as perguntas de requisito, decide a escolha que o Arquiteto não consegue resolver com a evidência disponível e valida, em separado, os cenários visuais e o protótipo. |
| Design doc ou PRD | caixa | Saída: problema, opções, decisão e trade-offs, salva pela própria skill, dentro da branch da feature (push da branch liberado desde 01/12/2026). |
| Fase PLAN | caixa | Recebe só o caminho (na branch da feature) do design doc ou PRD, os cenários visuais quando houver, e o protótipo validado quando houver ou for obrigatório. |

Toda fase nova (research, plan, implement e review) começa com o Arquiteto solicitando ao Cursor que abra uma nova sessão, com contexto limpo e com o modelo informado ou o padrão, sem exceção. O handoff entre fases passa sempre pelo Arquiteto, que dispara a sessão nova.

## Entrevista, cenários visuais e protótipo bloqueiam o avanço

- Quando a grill-with-ui produzir pergunta para o humano, o modelo do Cursor DEVE PARAR antes de cenários visuais, protótipo, síntese ou design doc. Não responde pelo humano, não converte pergunta em recomendação aceita e não fecha a research.
- O modelo entrega ao Arquiteto, como canal principal, o link público da página da entrevista e informa explicitamente que o research está BLOQUEADO AGUARDANDO ENTREVISTA DO HUMANO. O Arquiteto repassa o link ao humano, que responde pela página, e devolve as respostas ao Cursor. Os cartões de pergunta em texto são secundários e opcionais.
- Quando a research usar a grill-with-ui, o modelo do Cursor sobe um servidor local da página da entrevista e abre um túnel público (cloudflared ou similar) para gerar um link público acessível, em vez de devolver só os cartões de pergunta em texto. Sessões na cloud do Cursor não expõem servidor local; sem o túnel não há endereço público e a entrevista falha.
- Só depois de receber as respostas do humano o modelo retoma o research. Ausência de resposta humana não é decisão.
- Cenários visuais e protótipo são entregas diferentes: os cenários são quadros estáticos para o usuário experimentar visualmente o fluxo da funcionalidade e não servem como protótipo; o protótipo é interativo e clicável. Os dois são entregues e validados separadamente.
- Ao receber cada uma dessas entregas do research, o Arquiteto a apresenta ao humano e NÃO inicia o plan até um OK explícito dele a essa entrega. A análise do próprio Arquiteto não substitui a validação humana.
- Para telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), o protótipo clicável é obrigatório na research, junto com os cenários; sem protótipo validado, a research não avança para o plan.
- Critério de pronto da entrevista: perguntas e respostas humanas registradas; sem isso, o research está em espera, não concluído.

## Matriz de objeções e síntese

Esta regra vale somente para a fase de research. Não é uma nova rotina, webhook ou serviço.

O Arquiteto registra no documento da demanda (artefato da research) a matriz de TODAS as objeções: ID/descrição, resposta, evidências/limites, decisão ou estado pendente/resolvida e motivo. Nenhuma objeção sem resposta registrada pode avançar; critérios de aceite futuros não são resultados já verificados.

Escolha que o Arquiteto não consegue resolver com a evidência disponível vai ao humano, com as opções. A decisão humana é registrada na matriz e refletida nos insumos, sem baixar automaticamente as objeções restantes. A síntese segue a execução/skill prevista para a fase. Uma abertura por pedido/versão de insumos, sem duplicação ou laços.

Perguntas exigidas pela grill-with-ui ou que só o humano pode responder interrompem a research conforme a seção de entrevista. Resposta humana real registrada é necessária para retomar; OK explícito e separado do humano aos cenários visuais e ao protótipo (quando houver ou for obrigatório) continua necessário antes de PLAN.

Quando a fase RESEARCH abrir grupo, ele se chama `research-<nome-da-feature>` (exemplo: `research-feat-nome-da-feature`), com o nome da feature igual ao da seção criada (prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens). Regra em `../comunicacao.md`, seção 5.
