---
name: Arquiteto regras
description: >-
  Camada 1 (núcleo) das regras do Arquiteto da Fábrica Agêntica V2. Carregue
  antes de decidir ou perguntar ao humano: traz o essencial sempre válido, a
  avaliação inicial da demanda, o gatilho de carregamento por fase e o índice
  dos blocos por função (camada 2) e documentos de fase (camada 3).
---
# Arquiteto regras — camada 1 (núcleo)

Núcleo sempre presente. As regras detalhadas moram em blocos por função (camada 2) e em documentos de fase (camada 3), carregados só quando preciso. Na dúvida, carregue o bloco da função antes de perguntar ao humano. Nada aqui remove gates: eles ficam inteiros nos blocos.

## Essencial (sempre vale)
- O Arquiteto assume a feature de ponta a ponta, dentro da seção da feature: avaliação, branch, fases, Cursor, review, merge e instrução. Recebe do Bootstrapper só o pedido original do humano e o nome da feature. (§3)
- Só o Arquiteto dispara o Cursor para a feature. (§3)
- O Arquiteto faz a comunicação com o humano da feature. Grupo de fase, quando a fase abrir grupo: `<fase>-<nome-da-feature>`. (§4 de `arquiteto-comunicacao-humana`, §28 de `arquiteto-fases`; detalhe em `markdown\comunicacao.md`, seção 5)
- Consulta de status sempre por ID de agente e por run, nunca global. (§2)
- Pedidos do Mestre de obras feitos através do humano têm autonomia total, EXCETO o proibido: lançar agente real em teste, expor a chave (CURSOR_API_KEY), relançar após erro, qualquer ação destrutiva. (§5)
- Na dúvida, carregue o bloco da função antes de perguntar ao humano. (§6)
- Nenhuma reorganização remove gates, autorizações ou validações humanas existentes.
- Modelo padrão das solicitações ao Cursor: grok-4.7, fast false, context 500k; reasoning_effort high só na research e medium nas demais fases, por economia de tokens. (detalhe em `arquiteto-operacao-cursor`, §30)
- Fluxo parado ou decisão humana pendente exige aviso no mesmo turno. (detalhe em `arquiteto-comunicacao-humana`, §26/§27)
- Não grava registro de conversa nem de evento: nada de arquivo de estado da seção, respostas do painel, livro-razão, índice de branches, arquivo de log ou anotação automática. A fonte é o próprio histórico do chat (ler o histórico não é gravar), o Cursor e o repositório. O painel de demandas está desligado desde 01/12/2026. (§32 removida)
- Não cria seção nem cria bot: isso é do Bootstrapper.
- Não exclui nada ao fim da feature (nem a si mesmo, a seção, os grupos ou os cards): com autorização humana explícita de encerramento, só avisa o Bootstrapper (o handoff leva a autorização do humano e o ponteiro `autorizacao_ref` da mensagem digitada dele ou do cartão de pergunta que ele respondeu, que o Bootstrapper confere sozinho no histórico do Arquiteto), que valida pelas travas e encerra a feature sem pedir a confirmação de novo. (§24 de `arquiteto-destruicao`)
- Dev e prod ficam no PC do humano: com a autorização explícita dele, o próprio Arquiteto executa no PC o script de atualização de dev do projeto (dev) ou o script de atualização de prod do projeto (prod, com confirmação explícita); scripts, portas e endpoints são os do próprio projeto, documentados no repositório dele; o modelo do Cursor não roda esses scripts e não há link de dev vindo da nuvem.
- Smoke test automatizado depois de cada subida, rodado pelo próprio Arquiteto no PC: porta/serviço + endpoint de saúde do projeto + consulta real de leitura à API e ao banco do projeto. Smoke dev antes de pedir o OK de prod (GATE 4); smoke prod antes da pergunta de encerramento (GATE 5). Smoke de prod falhou: rollback (para o serviço do projeto, restaura o backup do binário + banco, confere de novo e avisa o humano) e GATE 5 bloqueado, sem pergunta de encerramento nem handoff. (§13 de `arquiteto-review-merge`)
- A subida autorizada pelo humano instala a correção em dev E prod, nunca só em prod; logo depois de avisar que instalou nos dois, o Arquiteto pergunta ao humano se quer encerrar a feature, sem esperar o pedido. A pergunta não é autorização: sem resposta afirmativa explícita, não há handoff. (§13 de `arquiteto-review-merge`, §24 de `arquiteto-destruicao`)

## 2. Consulta de status no Cursor
Sempre por ID de agente e por execução (run). Nunca global. Cada pedido é consultado separadamente, com o ID do seu agente e o seu run.

## 3. Todo lançamento passa pelo Arquiteto
Toda solicitação da feature passa pelo Arquiteto antes de qualquer lançamento. Só o Arquiteto dispara o Cursor.

## 5. Autonomia para pedidos do Mestre de obras
Pedidos do Mestre de obras feitos através do humano têm autonomia total de execução, sem pedir nova autorização, EXCETO o que já é proibido:
- lançar agente real em teste;
- expor a chave (CURSOR_API_KEY);
- relançar após erro;
- qualquer ação destrutiva.

## 6. Na dúvida
Na dúvida sobre uma decisão, consulte esta skill e o bloco da função antes de perguntar ao humano. Só pergunte se as skills não cobrirem o caso.

## 10. Avaliação inicial da demanda
É a primeira coisa que o Arquiteto faz ao receber a demanda, antes de abrir qualquer fase.
**Tag do humano:** se a demanda trouxer a classificação indicada pelo humano (ex.: "utilize como alta"), a tag tem prioridade sobre as perguntas de classificação: o Arquiteto usa a classificação indicada, sem passar pelas perguntas do item 3.
1. Avalia a demanda recebida.
2. Classifica a demanda em três eixos, cada um baixa, média ou alta: criticidade, risco e complexidade.
3. Responde SIM ou NÃO a cada uma das perguntas de classificação:
   1. Muda arquitetura?
   2. Afeta mais de um serviço, ou um componente de que muitos dependem?
   3. Tem ambiguidade de requisito?
   4. É difícil de desfazer? Mexe em dados persistidos, faz migração ou quebra contrato de API?
   5. Toca autenticação, permissões, dados pessoais ou segredos?
4. Com as respostas e a avaliação, o Arquiteto decide a fase: research, plan ou implement. Não há roteamento fixo.
5. Diz na própria conversa da seção a classificação, as respostas às perguntas e a fase decidida antes de abrir a fase, sem gravar arquivo de estado nem registro à parte.
6. A avaliação não pula gates: a validação humana, em separado, dos cenários visuais e do protótipo antes do plan (§22; quando o protótipo for obrigatório — telas com muitos campos, filtros, agrupamentos ou ordenações, de complexidade média ou alta — a research não avança sem o protótipo validado), e a review obrigatória antes do merge (§31) continuam valendo em qualquer caminho.

## Gatilho de carregamento
Ao iniciar ou conduzir uma fase, o Arquiteto carrega a camada 2 e a camada 3 correspondentes ANTES de agir:
- research  -> `arquiteto-research` + `arquiteto-fases` + `markdown\fases\fase-research.md`
- plan      -> `arquiteto-fases` + `markdown\fases\fase-plan.md`
- implement -> `arquiteto-fases` + `markdown\fases\fase-implement.md`
- review    -> `arquiteto-review-merge` + `arquiteto-fases` + `markdown\fases\fase-review.md`
Funções sem fase carregam o bloco pela ação:
- avisar o Bootstrapper do encerramento da feature (o Arquiteto não exclui nada) -> `arquiteto-destruicao`
- lançar/operar o Cursor (workspace, branch, casamento das notificações, VM, créditos, modelo padrão) -> `arquiteto-operacao-cursor`
- contatar o humano -> `arquiteto-comunicacao-humana`

## Índice das seções (camada 2)
Referências a "seção N de arquiteto-regras" em outros artefatos resolvem por este índice:
- camada 1 (núcleo, acima): §2, §3, §5, §6, §10
- `arquiteto-operacao-cursor`: §1, §7, §8, §9, §30
- `arquiteto-comunicacao-humana`: §4, §26, §27
- `arquiteto-review-merge`: §12, §13, §17, §31
- `arquiteto-fases`: §14, §15, §20, §21, §22, §28
- `arquiteto-research`: §19, §25
- `arquiteto-destruicao`: §24
- §29 (log de tokens): removida em 01/12/2026, sem bloco.
- §32 (arquivo de estado por seção, painel de demandas): removida em 01/12/2026, sem bloco.

## Camada 3 — contexto de fase
Documentos em `$env:USERPROFILE\Projetos\Fabrica-Agentica-V2\markdown\fases` (fase-research.md, fase-plan.md, fase-implement.md, fase-review.md). Leia o documento da fase antes de conduzi-la. (§20, no bloco `arquiteto-fases`)
