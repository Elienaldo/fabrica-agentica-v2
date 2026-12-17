# Fábrica agêntica V2

Visão geral e regras comuns da Fábrica Agêntica V2, no estado atual. Cada bot tem a sua ficha em `modelos/` (`bootstrapper.md` e `arquiteto.md`); este documento guarda o que é comum à fábrica: fluxo, regras, limites, política de modelos, skills e ciclo de vida.

Dono do documento: humano. Redigido pelo Mestre de obras. Adaptado em 15/11/2026 a partir do documento geral da fábrica anterior (`fábrica-agêntica.md`).

Fontes: `README.md`, as fichas em `modelos/`, as skills `arquiteto-*` e `bootstrapper-*` (espelho em `skills/`) e os documentos de fase em `markdown/fases/`. Em caso de divergência, valem as skills e as fichas.

---

## 1. Visão geral

A fábrica recebe um pedido do humano e entrega código mergeado. Cada feature roda dentro de uma **seção própria** no app, com um único bot: o **Arquiteto** daquela feature.

### Fluxo, em fases

1. **Entrada (Bootstrapper):** recebe o pedido do humano, cria o nome da feature (`feat-...` ou `fix-...`), roda o script de criação de seção (`scripts/criar-secao-feature.py`, que usa o bot **Âncora V2** para abrir a seção nova e depois o devolve à seção Fábrica Agêntica V2), confere a seção pelo nome exato, cria o Arquiteto dentro dela e sai de cena. O Arquiteto não é criado à mão no app: é criado dinamicamente, um por feature. O Bootstrapper não classifica e não fala com o Cursor; mais tarde ele também encerra a feature (item 9).
2. **Avaliação e classificação (Arquiteto):** recebe do Bootstrapper só o pedido original e o nome da feature. Classifica criticidade, risco e complexidade (baixa, média ou alta) e responde às 5 perguntas SIM/NÃO: 1. muda arquitetura? 2. afeta mais de um serviço, ou um componente de que muitos dependem? 3. tem ambiguidade de requisito? 4. é difícil de desfazer (dados persistidos, migração ou quebra de contrato de API)? 5. toca autenticação, permissões, dados pessoais ou segredos? A tag do humano (ex.: "utilize como alta") tem prioridade e dispensa as perguntas. Não há roteamento fixo: o Arquiteto decide começar por research, plan ou implement.
3. **Research:** o Arquiteto acumula as funções de engenharia de produto, design de front-end (cenários visuais e protótipo, entregas distintas) e advogado do diabo (matriz de objeções). Usa as skills de research (seção 4). Entrevista humana obrigatória quando surgir pergunta que só o humano responde. Cenários visuais são quadros estáticos do fluxo e não servem como protótipo; o protótipo é interativo e clicável e exige OK explícito do humano antes do plan, em validação separada da dos cenários. Para telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), o protótipo clicável é obrigatório na research, junto com os cenários; sem protótipo validado, a research não avança. Saída: PRD (`tlc-prd`) ou design doc (`grill-with-ui`). Cada artefato gerado por skill fica onde a própria skill o salva, dentro da branch da feature. O push da branch é liberado (desde 01/12/2026).
4. **Plan:** sessão nova do Cursor com a `tlc-spec-lean` em modo plan (sempre pedir o plano completo, com `## Answers`, `## Must never` e `## External behavior`). Artefatos gerados pela skill 3.4.0: `plan.md` e, quando há decisão duradoura, `STATE.md` (na branch da feature, onde a skill os salva); `checks.md`, `verification.md` e `LESSONS.md` não existem mais. **Aprovação do plan fica só no plan.md (desde 01/12/2026).** Quando o humano aprovar o plan, peça à sessão do plan que anote a aprovação dentro do próprio `plan.md` (data e a frase do humano). Nunca grave a aprovação em arquivo de registro separado, log, arquivo de estado ou anotação automática. Com o plan aprovado e o `plan.md` conferido, o lançamento da sessão do implement no Cursor não pede nova aprovação do humano. Se o Auto-review mostrar um cartão nesse lançamento, isso é do app, não da fábrica: avise o humano em uma frase e siga quando ele permitir.
5. **Implement:** sessão nova do Cursor com a `tlc-spec-lean` em modo implement. Teste vermelho é parada e a asserção nunca é enfraquecida. A skill faz uma review interna (sub-agente novo, `review.md` com `verified_sha`, um fix pass com `fix_pass_sha`) antes do push. Com tudo verde, o modelo do Cursor faz o push na branch da feature, e o push final cria o PR. O push das fases anteriores (artefatos) é permitido e não abre PR; PR e rascunho de PR só nascem ao fim do implement verificado.
6. **Review:** obrigatória antes do merge. Sessão nova do Cursor com a `the-judge` no PR (`--pr <número>`). O Arquiteto gera o resumo visual em HTML para o humano, obrigatoriamente pelo modelo `exemplos/review-visual/modelo-resumo-review.html`, corrige should fix e nit na sessão da review e leva ao humano blocker, should fix complexo ou com risco e as travas anti-loop.
7. **Merge:** o Arquiteto dispara o merge no GitHub quando a última rodada da the-judge vem limpa e não há blocker pendente (nit pode ficar).
8. **Depois do merge:** com a autorização explícita do humano, o Arquiteto executa no PC do humano o script de atualização de dev do projeto, roda ele mesmo o smoke test automatizado do dev (porta/serviço de dev, endpoint de saúde e consulta real de leitura à API e ao banco do projeto) e avisa o humano com o resultado (porta, smoke e commit), sem link de dev vindo da nuvem; só pede o OK de prod (GATE 4) com o smoke dev OK. A subida de prod só vem com confirmação explícita e instala a correção em dev E prod (nunca só em prod), com os scripts de atualização de dev e de prod do projeto, seguida do smoke de prod. Se o smoke de prod falhar, o Arquiteto faz o rollback (para o serviço do projeto, restaura o backup do binário + banco, confere de novo e avisa o humano) e o GATE 5 fica bloqueado: sem pergunta de encerramento com produção quebrada. Scripts, portas e endpoints são os do próprio projeto, documentados no repositório dele. Com o smoke de prod OK, logo depois de avisar que instalou nos dois, o Arquiteto pergunta ao humano se quer encerrar a feature, sem esperar o pedido; a pergunta não é autorização.
9. **Encerramento da feature:** quando o humano autoriza explicitamente o encerramento, o Arquiteto só avisa o Bootstrapper (handoff com o nome da feature, o id da seção, o id do Arquiteto, os ids e nomes dos grupos o texto e a hora da autorização e o ponteiro `autorizacao_ref` da autorização do humano: conversa do Arquiteto, posição e hora ISO, da mensagem digitada ou do cartão de pergunta respondido) e não exclui nada. O Bootstrapper valida pelas travas (remetente = Arquiteto da seção, `ListSections`, dry-run e conferência do ponteiro: ele lê o histórico do Arquiteto e confere que a mensagem digitada do humano ou o cartão respondido existe, tem o texto e a hora do handoff; autorização só relatada por outro agente não vale; o app não mostra quem clicou no cartão) e, sem pedir a confirmação de novo (o humano já autorizou no handoff), roda `scripts/destruir-secao-api.py` inteiro: Arquiteto, seção e grupos. Com qualquer divergência, ou em pedido que não venha desse handoff, para e confirma direto com o humano (autorização repassada por outro bot não vale). Merge ou fim da feature, sozinhos, não autorizam. O Bootstrapper lê o resultado e avisa o humano.

```mermaid
flowchart LR
  H((Humano)) --> B[Bootstrapper: nome da feature]
  B --> S[Script de criação de seção com o Âncora V2]
  S --> B2[Bootstrapper confere a seção e cria o Arquiteto da feature]
  B2 --> C{Arquiteto classifica e decide a fase}
  C --> R[Research]
  C --> P[Plan: tlc-spec-lean]
  C --> I[Implement: tlc-spec-lean]
  R -- OK humano, em separado, dos cenários e do protótipo --> P
  P --> I
  I -- push cria o PR --> V[Review: the-judge]
  V -- limpa, sem blocker --> M[Arquiteto dispara o merge]
  M --> D[Dev: Arquiteto roda o script de dev do projeto no PC com autorização + smoke dev; subida em dev e prod só com confirmação + smoke prod; smoke prod falhou = rollback e encerramento bloqueado]
  V -. blocker, should fix complexo, 3 rodadas .-> H
  I -. vermelho após 3 rodadas .-> H
  H -- autoriza o encerramento --> A2[Arquiteto avisa o Bootstrapper com o handoff e o ponteiro da autorização]
  A2 --> B3[Bootstrapper valida as travas e confere o ponteiro no histórico do Arquiteto]
  B3 -. divergência: para e pergunta .-> H
  B3 -- travas ok, sem nova pergunta --> X[Bootstrapper roda destruir-secao-api.py: Arquiteto, seção, grupos]
+

+
+  B -. repassa avisos .-> H
  B -. repassa avisos .-> H
```

### Quem é quem

| Bot | Papel | Ficha |
| --- | --- | --- |
| Bootstrapper | Permanente, porta de entrada. Recebe o pedido, cria o nome da feature, roda o script de criação de seção, confere a seção, cria o Arquiteto dentro dela e sai de cena. Recebe o aviso de criação de seção por webhook (rotina "Fábrica V2 — bloqueio criação") e repassa ao humano. No fim da feature, recebe o handoff de encerramento do Arquiteto, valida as travas e roda `destruir-secao-api.py` inteiro (Arquiteto, seção e grupos) sem pedir a confirmação de novo; só pergunta ao humano com divergência ou se o pedido não vier do handoff. Não classifica e não fala com o Cursor. | `bootstrapper.md` |
| Arquiteto | Um por feature, criado dinamicamente pelo Bootstrapper dentro da seção da feature. Único bot da feature: classifica, decide a fase, conduz research, plan, implement e review, opera o Cursor, faz o merge, cuida do dev e da produção com confirmação humana e, com autorização humana explícita de encerramento, só avisa o Bootstrapper (não exclui nada, nem a si mesmo). Faz a comunicação com o humano durante a feature. | `arquiteto.md` |
| Âncora V2 | Permanente, de apoio. Não participa da feature: é o alvo do script de criação de seção, que o move para abrir a seção nova e o devolve à seção Fábrica Agêntica V2. | sem ficha |

**Cursor:** agentes de nuvem que escrevem o código numa VM própria, em branch própria. Só o Arquiteto abre sessão no Cursor; o retorno chega pela notificação de conclusão do agente (`automacoes/comunicacao-bidirecional-cursor.md`).

---

## 2. Regras gerais

### 2.1 Nome da feature e paralelismo

- O nome da feature é o prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens (ex.: `feat-nome-da-feature`). É também o nome da seção e a base dos grupos de fase (`<fase>-<nome-da-feature>`).
- A branch de cada pedido segue `feat/` ou `fix/YYYYMMDD-nome-da-task`, nunca a `main`.
- Cada feature tem a sua seção e o seu Arquiteto, então várias features rodam em paralelo sem compartilhar estado.
- Se o nome da feature já existir ativo (seção ou Arquiteto com o mesmo nome), o Bootstrapper recusa a criação e avisa o humano.

### 2.2 Toda fase nova começa com sessão nova

Toda fase nova (research, plan, implement e review) começa com o Arquiteto solicitando ao Cursor uma sessão nova, com contexto limpo, antes de passar qualquer informação. O handoff entre fases passa sempre pelo Arquiteto. Continuações dentro da mesma fase (correção, nova rodada da the-judge, ajuste pedido pelo humano) seguem na sessão da própria fase. O ambiente dev depois do merge é atualizado pelo próprio Arquiteto no PC do humano, com os scripts locais (`arquiteto-review-merge`, seção 13).

### 2.3 Research com funções acumuladas

Não há grupo de bots de research. O Arquiteto faz escopo, prioridade e o como técnico, a experiência, os cenários visuais e o protótipo (entregas distintas), e as objeções (matriz de objeções). Nenhuma objeção sem resposta registrada segue para síntese; o que ele não consegue resolver vai ao humano, com as opções.

### 2.4 Skills que faltam

O Arquiteto decide quais skills do fluxo serão usadas e passa essas decisões ao Cursor de forma integral. Ele não instala skills: a instalação, se necessária, é do Cursor.

### 2.5 Limites de rodadas

- Implement: até 3 rodadas de correção na verificação; depois escala ao humano.
- the-judge: máximo de 3 rodadas de revisão por execução; 3 rodadas com blocker param e escalam ao humano.
- Correção dos findings: máximo de 3 rodadas; depois trava e escala ao humano. Should fix gerado 3 vezes seguidas após correções também trava.

### 2.6 Regras para o humano

- **Blocker é sempre humano.** Não se corrige blocker sem autorização humana; com a autorização (e, se houver, a sugestão de correção), a the-judge valida e, se passar, o merge segue sem nova avaliação humana.
- Should fix complexo ou com risco escala ao humano.
- Durante a feature, a comunicação com o humano é do Arquiteto, no grupo da fase. O Bootstrapper só fala com o humano no pedido e nos avisos dos scripts.
- Gates humanos: OK, em separado, dos cenários visuais e do protótipo antes do plan (protótipo obrigatório em telas de complexidade média ou alta, com muitos campos, filtros, agrupamentos ou ordenações); review obrigatória antes do merge (bypass só por escrito do humano); produção só com confirmação explícita (a subida vale para dev e prod); nenhum agente real em teste sem o ok do humano; destruição só com autorização explícita de alvo e alcance.

### 2.7 Regra de ouro de atualização

Toda atualização de regra de um bot da fábrica é conduzida pelo **Mestre de obras**, com backup antes, hash antes e depois e releitura do que foi salvo. Skills mudam ao mesmo tempo no box (`/home/box/agent-data/workflows`), no espelho `skills/` da V2 e na descrição do bot no app; fichas e documentação ficam alinhadas.

## 3. Política de modelos

Modelo padrão das solicitações ao Cursor: grok-4.7, fast false, context 500k, quando o pedido não indicar outro; reasoning_effort high só na research e medium em todas as demais fases, por economia de tokens. Se o humano pedir um modelo específico no início do fluxo, ele segue em todas as fases. Se o grok-4.7 estiver com créditos esgotados, usa outro modelo disponível, nunca o esgotado.

---

## 4. Skills

Skills não são agentes: são instruções que o modelo do Cursor executa a pedido do Arquiteto. Não há criação ou destruição de skill por feature.

### 4.1 the-judge

- **O que é:** skill de **review de PR**.
- **Quem usa:** o modelo do Cursor, solicitado pelo Arquiteto na fase de review, em sessão nova.
- **Como funciona:** até **3 rodadas** por execução; classifica cada finding em **blocker**, **should fix** ou **nit**. Nova rodada, depois de uma correção, só revisa o diff novo.
- **Saída:** findings, que o Arquiteto transforma no resumo visual para o humano, obrigatoriamente pelo modelo `exemplos/review-visual/modelo-resumo-review.html`, e usa na correção.

### 4.2 TLC Spec Lean (versão 3.4.0)

- **O que é:** skill de especificação e execução (nome real: `tlc-spec-lean`).
- **Usos na fábrica:**
  - **Plan:** gera o `plan.md` (critérios em EARS, `## Answers`, `## Must never`, `## External behavior`, portas sem volta; quebrado por um sub-agente novo antes da aprovação quando há escrita em terceiro ou porta sem volta) e `STATE.md` quando há decisão duradoura. Não gera mais `checks.md`, `verification.md` nem `LESSONS.md`.
  - **Implement:** constrói por fatias, com um commit por fatia, e termina com uma review interna: sub-agente novo, uma vez, que grava `review.md` com `verified_sha`, seguida de um único fix pass que grava `fix_pass_sha`. Os commits, os gates e a review são internos da skill e não substituem a the-judge da fase review.
- **Quem usa:** o modelo do Cursor, disparado pelo Arquiteto. A `tlc-plan` e a `tlc-implement` foram deprecadas pela TLC e removidas da fábrica em 11/12/2026; a `tlc-spec-lean` faz as duas coisas. A `tlc-spec-driven` 5.1.0 fica instalada no projeto, mas só se usa quando o humano pedir (por exemplo, código legado com revisão detalhada). Decisão em `markdown/decisoes/2026-12-11-atualizacao-tlc-lean-3-driven-5.md`.

### 4.3 grill-with-ui

- **O que é:** skill de Jason Ku ([jasonku09/grill-with-ui](https://github.com/jasonku09/grill-with-ui)) que conduz a **entrevista com interface HTML** (perguntas duras), para qualquer projeto. O Arquiteto a usa na research.
- **O que a fábrica usa:** perguntas em cartões com opções e uma recomendada, painel de prós e contras ("Explore deeper"), diagramas ("Visualize"), discussão por questão e o design doc final (documento e visual em HTML), com saída em português via `AGENTS.md`.
- **Instalação da grill-with-ui:** nome: `grill-with-ui`; link: https://github.com/jasonku09/grill-with-ui; o que faz: conduz a entrevista da research com interface HTML, com perguntas em cartões, painel de prós e contras e diagramas.
- **Atenção:** pergunta para o humano interrompe a research até a resposta real ser registrada.
- **Link público da entrevista:** quando a research usar a grill-with-ui, o modelo do Cursor sobe um servidor local da página da entrevista e abre um túnel público (cloudflared ou similar) para gerar um link público acessível, em vez de devolver só os cartões de pergunta em texto. Sessões na cloud do Cursor não expõem servidor local; sem o túnel não há endereço público e a entrevista falha.

### 4.4 wayfinder

- **O que é:** skill de mapa de decisões, opcional, **só para início de projeto**; convive com a grill-with-ui, e um não substitui o outro.
- **Quem decide:** o Arquiteto; se ele não conseguir decidir, pergunta ao humano.

### 4.5 prototype

- **O que é:** skill de **protótipo descartável**, interativo e clicável, que nunca vira código de produção. Não é cenário visual: cenários visuais são quadros estáticos para o usuário experimentar o fluxo da funcionalidade e não substituem o protótipo.
- **Quando usa:** dúvida visual ou de interação (feature nova, mudança grande de front-end ou pedido do humano); e, de forma obrigatória, em telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), junto com os cenários visuais. Os dois são entregues e validados em separado. O OK explícito do humano ao protótipo é obrigatório antes do plan; quando o protótipo for obrigatório, sem essa validação a research não avança.

### 4.7 tlc-prd

- **O que é:** skill do Tech Leads Club que conduz uma **entrevista** e gera um **PRD**, em `.prd/<slug>.md` (situação, problema, sucesso, fronteira e tabela de journey). Para antes de qualquer design técnico.
- **to-spec:** fora da fábrica, por ser redundante com a tlc-prd.

---

## 5. Ciclo de vida

| Momento | Quem faz | O quê |
| --- | --- | --- |
| Pedido chega | Bootstrapper | Cria o nome da feature e roda o script de criação de seção. |
| Criação | Bootstrapper | Confere a seção pelo nome exato e cria nela o Arquiteto exclusivo da feature; entrega ao humano o nome da feature, a confirmação da seção e o ID do Arquiteto; sai de cena. |
| Execução | Arquiteto | Conduz as fases, cada uma com sessão nova do Cursor e grupo `<fase>-<nome-da-feature>` só com ele e o humano. |
| Merge | Arquiteto | Dispara o merge com a review limpa e sem blocker pendente. |
| Depois do merge | Arquiteto | Dev: com autorização, o Arquiteto roda o script de atualização de dev do projeto no PC, roda o smoke dev (porta/serviço + endpoint de saúde + consulta real à API e ao banco do projeto) e avisa o humano (porta, smoke e commit); subida só com confirmação explícita e smoke dev OK, instalada em dev e prod (scripts de atualização de dev e de prod do projeto), seguida do smoke prod; smoke prod falhou: rollback do backup do binário + banco e encerramento bloqueado; com smoke prod OK, pergunta ao humano se quer encerrar a feature (a pergunta não é autorização). |
| Encerramento da feature (destruição) | Bootstrapper, por `scripts/destruir-secao-api.py`, depois do aviso do Arquiteto | Com a autorização do humano que vem no handoff do próprio Arquiteto da seção, depois de passar nas travas (remetente, `ListSections`, dry-run, ponteiro da autorização conferido no histórico do Arquiteto, mensagem digitada ou cartão respondido); fora do handoff, ou com qualquer divergência, só com a confirmação direta do humano ao Bootstrapper (alvo e alcance). A autorização repassada por outro bot não vale. Ordem: Arquiteto, seção e grupos `<fase>-<feature>` (grupos só com `--confirmar-grupos`). Sem `--executar`, só planeja. O Bootstrapper é protegido. |
| Avisos dos scripts | Bootstrapper | Recebe por webhook o aviso de criação e repassa ao humano. O script de destruição não envia webhook: o Bootstrapper lê o resultado e avisa o humano. Não corrige, não reexecuta e não decide. |

## 28. Conversa nova por fase e handoff enxuto (economia de contexto)
Decisão do humano em 11/11/2026. Cada fase abre uma conversa, grupo ou sessão nova; o handoff leva só a decisão tomada e o link ou caminho do artefato; evita-se vaivém de status; com os agentes do Cursor, o pedido completo vai só na abertura da sessão da fase; confirmação de sim ou não em uma frase. Texto completo em cada ficha (`modelos/arquiteto.md`, `modelos/bootstrapper.md`) e na skill `arquiteto-fases`. A regra não remove gates, autorizações nem validações humanas.

**Artefatos na branch da feature, push liberado e handoff só com caminho (desde 01/12/2026).** Decisão do humano (por voz). Texto canônico nas seções 14 e 28 de `arquiteto-fases` e na seção 12 de `arquiteto-review-merge`:
1. Cada artefato gerado por skill fica onde a própria skill o salva, dentro da branch da feature; as regras não fixam caminho nem quem cria a pasta, porque a skill já sabe onde salvar e isso pode mudar (decisão do humano em 09/12/2026).
2. O push da branch da feature é liberado desde a research (nunca na `main`). PR e rascunho de PR continuam proibidos até o implement verificado; o prompt de research e de plan leva o bloco de restrição, agora sem a proibição de push.
3. Cada fase abre a partir dessa branch e recebe só o caminho do artefato. É proibido colar o texto integral de artefato no prompt. Imagens e binários continuam como anexo de arquivo no lançamento.
   a. Validação mecânica: antes de abrir a fase, o Arquiteto confirma que o arquivo existe no remoto, na branch.
   b. Se não existir: retry automático; o Arquiteto pede a recriação do artefato na branch e só escala ao humano se a recriação falhar duas vezes.
4. Resolve a contradição entre a proibição de push em research e plan (seção 14, reforçada na seção 12) e o handoff só com caminho (seção 28, item 2). Decisão em `markdown/decisoes/2026-12-01-pasta-feature-push-handoff-caminho.md`.

## 32. Arquivo de estado por seção (removida em 01/12/2026)
Removida a pedido do humano em 01/12/2026 (por voz): o painel de demandas foi desligado e o Arquiteto e o Bootstrapper não gravam registro de conversa nem de evento (arquivo de estado, respostas do painel, livro-razão, log ou anotação automática). Os arquivos antigos em `<pasta-do-usuario>\Projetos\Fabrica-Agentica-estado\` ficaram como estavam. Decisão: `../decisoes/2026-12-01-painel-desligado-sem-registros.md`.
