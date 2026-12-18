# Fábrica Agêntica V2

A Fábrica Agêntica V2 é a versão nova e atualizada da Fábrica Agêntica (V1): uma fábrica de desenvolvimento de software feita de bots do Grok Bot e agentes de nuvem do Cursor. Recebe um pedido do humano e entrega código mergeado, passando por research, plan, implement e review, com o humano só onde a decisão é dele.

A V2 foi otimizada para reduzir o consumo de tokens. A auditoria de consumo mostrou que a quantidade de bots era o grande vilão: o autoconsumo dos bots e o cache relido a cada mensagem. Por isso a V2 reduziu o número de bots. Os motivos são conhecidos, mas essa redução ainda não foi comprovada em teste real.

**Dono:** humano · **Última atualização deste README:** 2026-12-01

## grill-with-ui

A skill **grill-with-ui**, de [jasonku09](https://github.com/jasonku09/grill-with-ui), conduz as entrevistas da research. Na Fábrica Agêntica V2, ela é usada na fase de research: nas entrevistas com interface HTML, nos diagramas e no painel lateral de prós e contras com a opção recomendada.

*Tela de entrevista.*

![Tela de entrevista da grill-with-ui](docs/img/grill-with-ui/01-entrevista.png)

*Tela de questões com prós e contras.*

![Tela de questões com painel de prós e contras](docs/img/grill-with-ui/03-questoes-pros-contras.png)

*Exemplo de diagrama de decisão final gerado pela grill-with-ui*

*Diagrama de decisão final gerado pela grill-with-ui (artefato da entrevista).* Diagrama da entrevista "Dama do Ouro no Android ou na web": mostra como uma venda é salva hoje e as opções de plataforma para a próxima versão, com a opção A, manter venda e consulta no APK Android, marcada como decidida na Q1.

![Diagrama de decisão final gerado pela grill-with-ui: O caixa da feira e o acesso pela web](docs/img/grill-with-ui/05-diagrama-decisao-final.png)

## Cenários Visuais

Ilustre o fluxo, encontre lacunas e valide a experiência antes do código. A skill **Cenários Visuais** ([<owner>/cenarios-visuais](https://github.com/<owner>/cenarios-visuais)) ajuda a transformar um relato em uma experiência que o usuário final consegue percorrer e corrigir. É usada na descoberta, quando ainda dá para repensar o fluxo sem investir na implementação. Ela reconstrói o percurso atual pela perspectiva da pessoa, procura lacunas e apresenta quadros ilustrados com legendas curtas, comparando o antes com a proposta quando os dois são conhecidos.

*Remarcação de consulta pelo celular (caso fictício).* Seis quadros ilustrados: no fluxo atual (Hoje), a paciente é interrompida por uma ligação e precisa ligar para a clínica para saber qual horário vale; na Proposta, ao voltar ela vê o horário original confirmado, pode escolher outra opção se a escolhida ficou indisponível e confirma a troca vendo a nova data e hora.

![Storyboard da remarcação de consulta pelo celular, com seis quadros: Hoje e Proposta](docs/img/cenarios-visuais/01-remarcacao-consulta-storyboard.png)

*Super consulta com filtros em um projeto real (caso real, rodada 3, versão final).* Página final da skill, com sete quadros em ordem e sempre a mesma pessoa: os quadros 1 e 2 mostram o sistema de hoje (a lista é longa, a pesquisa só olha o nome e a busca pela destilaria deixa o Estoque vazio); os quadros 3 a 6 mostram as decisões fechadas (as três pilhas garrafas, doses e desejos; o mesmo card com a foto do rótulo e o tipo escrito; as duas sem número são NAS e "12 anos" conta como 12; "Doses de Springbank" só traz as doses); o quadro 7 traz as perguntas finais de validação.

![Captura da página final da super consulta, com os sete quadros em ordem](docs/img/cenarios-visuais/02-super-consulta-pagina-completa-rodada-3.png)

## Resumo visual da review (exclusivo da Fábrica)

Na fase de review, o Arquiteto transforma os findings da the-judge num HTML para o humano decidir, sempre pelo modelo [`exemplos/review-visual/modelo-resumo-review.html`](exemplos/review-visual/modelo-resumo-review.html). É um resultado exclusivo da Fábrica Agêntica.

Há uma versão preenchida do modelo com a review do PR #1 do Dama do Ouro (feat-dama-do-ouro-research; [1ª rodada](https://github.com/<owner>/dama-do-ouro/pull/1#pullrequestreview-6214655339) e [2ª rodada](https://github.com/<owner>/dama-do-ouro/pull/1#pullrequestreview-6214669041)): [`exemplos/review-visual/exemplo-pr07-no-modelo.html`](exemplos/review-visual/exemplo-pr07-no-modelo.html). the-judge, rodada 2 de 3. Veredito Bloqueado; 3 blockers (0 corrigidos, 3 abertos), 4 should-fix (1 corrigido, 3 abertos) e 1 nit (1 corrigido, 0 abertos).

Visualização:

![Resumo visual da review do PR #1 do Dama do Ouro, rodada 2](exemplos/review-visual/exemplo-dama-pr01-v3.png)

Modelo e exemplos: [`exemplos/review-visual/`](exemplos/review-visual/).

## Sumário
1. [Bots](#1-bots)
2. [Fluxo de uma feature](#2-fluxo-de-uma-feature)
3. [Comunicação](#3-comunicação)
4. [Criação de seção](#4-criação-de-seção)
5. [Destruição da feature](#5-destruição-da-feature)
6. [Avisos por webhook](#6-avisos-por-webhook)
7. [Padrões](#7-padrões)
8. [Estrutura de pastas](#8-estrutura-de-pastas)
9. [Onde vive cada coisa](#9-onde-vive-cada-coisa)
10. [Painel de demandas (desativado)](#10-painel-de-demandas-desativado)

## 1. Bots

| Bot | Tipo | Função |
| --- | --- | --- |
| **Bootstrapper** | Permanente (porta de entrada) | Recebe o pedido do humano, cria o nome da feature (`feat-...` ou `fix-...`), roda o script de criação de seção, confere a seção, cria o Arquiteto dentro dela e sai de cena. Também repassa o aviso do webhook de criação ao humano e, no fim da feature, recebe o handoff de encerramento do Arquiteto, valida as travas e roda `destruir-secao-api.py` inteiro (Arquiteto, seção e grupos). Não grava registro de conversa nem de evento. Não classifica e não fala com o Cursor. Ficha: `markdown/modelos/bootstrapper.md`. Skills: `bootstrapper-start`, `bootstrapper-criacao-arquiteto` e `bootstrapper-encerramento`. |
| **Arquiteto** | Um por feature, dentro da seção da feature | Conduz a feature de ponta a ponta: classifica, decide a fase, conduz research, plan, implement e review, opera o Cursor, faz o merge e, com autorização humana explícita de encerramento, só avisa o Bootstrapper (não exclui nada, nem a si mesmo). Não grava registro de conversa nem de evento: sem arquivo de estado (regra 32 removida em 01/12/2026), sem livro-razão, sem log. É o único bot da feature. Ficha: `markdown/modelos/arquiteto.md`. Skills: `arquiteto-regras` (camada 1) e 6 de camada 2. Criado dinamicamente pelo Bootstrapper, um por feature, logo depois da seção; nunca é criado à mão no app. |
| **Âncora V2** | Permanente, de apoio | Não participa da feature. O script de criação usa o Âncora V2 para abrir a seção nova e depois o devolve à seção Fábrica Agêntica V2. |

**Bootstrapper com dois papéis, por design:** (1) dar a partida de cada feature — criar o nome, a seção e o Arquiteto — e sair de cena; (2) encerrar a feature (validar o handoff do Arquiteto e rodar a destruição). O encerramento fica com o Bootstrapper porque ele é fixo e permanente: o Arquiteto é excluído nessa mesma execução e não pode encerrar a própria feature. Ele também repassa ao humano o aviso do webhook de criação.

**Cursor:** agentes de nuvem que escrevem o código numa VM própria, em branch própria. Só o Arquiteto abre sessão no Cursor.

## 2. Fluxo de uma feature

```mermaid
flowchart LR
  H((Humano)) --> B[Bootstrapper: nome, seção e Arquiteto]
  B --> C{Arquiteto classifica e decide a fase}
  C --> R[Research]
  C --> P[Plan]
  C --> I[Implement]
  R -- OK humano, em separado, dos cenários e do protótipo --> P
  P --> I
  I -- push cria o PR --> V[Review]
  V -- limpa, sem blocker --> M[Merge]
  M --> A[Aviso ao humano]
```

- **Classificação:** o Arquiteto classifica a demanda em criticidade, risco e complexidade (cada uma baixa, média ou alta) e responde SIM ou NÃO a estas 5 perguntas:
  1. **Muda arquitetura?** Pergunta se a demanda altera a arquitetura.
  2. **Afeta mais de um serviço, ou um componente de que muitos dependem?** Pergunta se o alcance vai além de um único serviço, ou se atinge um componente do qual muitos outros dependem.
  3. **Tem ambiguidade de requisito?** Pergunta se o requisito está ambíguo — se não está claro o que deve ser feito.
  4. **É difícil de desfazer?** Pergunta se a mudança é difícil de reverter: se mexe em dados persistidos, faz migração ou quebra contrato de API.
  5. **Toca autenticação, permissões, dados pessoais ou segredos?** Pergunta se a demanda entra em autenticação, permissões, dados pessoais ou segredos.

  Se a demanda trouxer a classificação indicada pelo humano (ex.: "utilize como alta"), essa tag tem prioridade e o Arquiteto a usa, sem passar pelas perguntas. Com as respostas e a avaliação, o Arquiteto decide a fase: research, plan ou implement. Não há roteamento fixo: o Arquiteto pode ir direto ao plan ou ao implement.
- **Research:** o Arquiteto acumula engenharia de produto, cenários visuais, protótipo e matriz de objeções. Cenários visuais (quadros estáticos do fluxo) e protótipo (interativo e clicável) são entregas distintas, validadas em separado; o OK humano ao protótipo é obrigatório antes do plan. Em telas com muitos campos, filtros, agrupamentos ou ordenações (complexidade média ou alta), o protótipo clicável é obrigatório na research, junto com os cenários; sem protótipo validado, a research não avança.
- **Plan e implement:** sessão nova do Cursor com a skill `tlc-spec-lean`.
- **Review:** obrigatória antes do merge, com a `the-judge`. No máximo 3 rodadas.
- **Depois do merge:** com a autorização explícita do humano, o Arquiteto executa no PC o script de atualização de dev do projeto, roda o smoke test do dev (porta/serviço + endpoint de saúde + consulta real à API e ao banco do projeto) e avisa o humano com o resultado (porta, smoke e commit), sem link de dev da nuvem. A subida de prod só vem com confirmação explícita e smoke dev OK, instalada em dev e prod (nunca só em prod), com os scripts de atualização de dev e de prod do projeto, seguida do smoke de prod. Smoke de prod falhou: rollback do backup do binário + banco e encerramento bloqueado. Scripts, portas e endpoints são os do próprio projeto, documentados no repositório dele. Com o smoke de prod OK, logo depois de avisar que instalou nos dois, o Arquiteto pergunta ao humano se quer encerrar a feature, sem esperar o pedido; a pergunta não é autorização.
- Detalhe de cada fase: `markdown/fases/fase-research.md`, `fase-plan.md`, `fase-implement.md` e `fase-review.md`.
- Fluxograma geral atualizado (11/12/2026, com smoke test e rollback na etapa 9): `excalidraw/geral/fluxograma-geral-fabrica-v2-20261211.excalidraw` (PNG e SVG ao lado) e o mapa de bots `excalidraw/geral/mapa-bots-e-criticas-v2-20261211.md`.

## 3. Comunicação

- Um grupo por fase: `<fase>-<feature>` (research, plan, implement, review), criado pelo Arquiteto. Membros: só o Arquiteto e o humano.
- O Cursor não entra em grupo. O retorno chega ao Arquiteto pela notificação de conclusão do agente de nuvem.
- O Bootstrapper só fala com o humano no pedido e nos avisos dos scripts.

## 4. Criação de seção

- Quem roda: o Bootstrapper.
- Comando: `py -3 scripts\criar-secao-feature.py "<nome-da-feature>"`.
- O script (`criar-secao-feature.py` + `criar-secao-feature.ps1`) usa o Âncora V2 para criar a seção, devolve o Âncora V2 à seção Fábrica Agêntica V2 e confere que a seção ficou vazia. Não cria bots.
- Só depois de sucesso confirmado o Bootstrapper cria, dentro da seção, o Arquiteto exclusivo daquela feature, a partir da ficha `markdown/modelos/arquiteto.md`. O Arquiteto não é criado à mão no app: cada feature nova ganha o seu.
- Contrato: `contratos/contrato-webhook-criacao.md`.

## 5. Destruição da feature

- Quem roda: o **Bootstrapper**, depois do handoff de encerramento do Arquiteto (nome da feature, id da seção, id do Arquiteto, ids e nomes dos grupos, texto e hora da autorização humana e o ponteiro `autorizacao_ref` da autorização do humano: conversa, posição e hora ISO, da mensagem digitada ou do cartão de pergunta respondido); esse handoff já traz a autorização do humano e o Bootstrapper o executa sem pedir a confirmação de novo, se passar nas travas (remetente = Arquiteto da seção, dry-run, ponteiro conferido no histórico do Arquiteto, sem divergência). Fora do handoff, ou com divergência, ele para e confirma direto com o humano (alvo e alcance). A autorização repassada por outro bot não vale como aprovação. O Arquiteto só avisa e não exclui nada, nem a si mesmo. Merge ou fim da feature, sozinhos, não autorizam. No cartão respondido no chat do próprio Arquiteto, a janela de 5 minutos não se aplica: a hora gravada é a do envio do cartão, e responder horas ou dias depois não invalida a autorização. Decisão: `markdown/decisoes/2026-12-01-cartao-tardio-encerramento.md`.
- Como o Bootstrapper processa o aviso: valida a seção por `ListSections` e pelo dry-run, só pergunta ao humano se houver divergência, roda com `--api-real --executar` e as confirmações exatas e reporta o resultado (skill `bootstrapper-encerramento`).
- Script: `scripts/destruir-secao-api.py`, com `grokbot_api_client.py` e `destruir-secao-config.json` (rota única: API interna; bot, seção e grupos validados no bloco `api_interna`).
- Ordem, em uma passagem: Arquiteto (etapa 4), seção (etapa 5) e grupos `<fase>-<feature>` (etapa 6, só com `--confirmar-grupos`).
- Sem registros (desde 01/12/2026): o script não apaga nem grava arquivo de estado da seção e não grava log em disco; o resultado sai só no JSON do terminal. O passo que apagava o arquivo de estado foi removido. Decisão: `markdown/decisoes/2026-12-01-painel-desligado-sem-registros.md`.
- Bots protegidos: o cliente da API (`FIXOS_POR_ID` em `scripts/grokbot_api_client.py`) recusa excluir três: Âncora V2 (`3aa31f55…`), Mestre de obras (`c48d6f40…`) e Bootstrapper (`f99cfa31…`); o script de destruição, no plano, bloqueia o Bootstrapper. Seções protegidas: Fábrica Agêntica V2, Fábrica Agêntica e Uso Pessoal.
- Sem `--executar` o script só planeja (dry-run).
- Contratos: `contratos/contrato-destruicao-api-interna.md` e `contratos/contrato-webhook-destruicao.md`. Desenho: `excalidraw/destruicao-api-interna.excalidraw`.

## 6. Avisos por webhook (só criação)

| | Criação |
| --- | --- |
| Quando envia | Sempre ao terminar (sucesso ou falha) |
| Notificador | `scripts/notificacao_criacao_v2.py` |
| Rotina do Bootstrapper | "Fábrica V2 — bloqueio criação" |
| Variáveis | `FABRICA_V2_CRIACAO_WEBHOOK_URL` / `_KEY` |

- As rotinas só avisam o humano. Não criam, não executam, não corrigem e não acionam outro bot.
- O script de criação lê as variáveis de ambiente da tabela acima. Só enxergam as variáveis em terminais abertos depois da gravação.
- Uma tentativa, sem retry. HTTP 200 não prova que o humano leu.
- O script de criação não grava log nem relatório em disco (desde 01/12/2026): o relatório do companion vai para um arquivo temporário, lido e apagado na hora; o resultado sai só no JSON do terminal.
- A destruição não envia webhook (desde 17/11/2026): o Bootstrapper roda o script, lê o resultado (`needs_human_notification`, `erro`, `motivos_aviso_humano`) e avisa o humano. `scripts/notificacao_bootstrapper.py`, as variáveis `FABRICA_V2_WEBHOOK_URL` / `_KEY` e a rotina "Fábrica V2 — bloqueio destruição" ficam sem uso.
- Testes puros (sem rede): `scripts/test_notificacao_criacao_v2.py`, `scripts/test_notificacao_bootstrapper.py` e `scripts/test_destruir_secao_api.py`.

## 7. Padrões

- **Branch por pedido:** `feat/YYYYMMDD-nome-da-task` ou `fix/YYYYMMDD-nome-da-task`. Nunca a `main`.
- **Modelo padrão do Cursor:** grok-4.7, fast false, context 500k, quando o pedido não indicar outro; reasoning_effort high só na research e medium em todas as demais fases, por economia de tokens.
- **Regra 28:** cada fase em conversa nova; o handoff leva só a decisão e o caminho do artefato na branch da feature, conferido no remoto; texto integral colado é proibido.
- **Sem registros (regra 32 removida em 01/12/2026):** o Arquiteto e o Bootstrapper não gravam registro de conversa nem de evento: sem arquivo de estado por seção, sem respostas do painel, sem livro-razão nem índice de branches, sem log nem anotação automática. A fonte é o próprio histórico do chat (ler não é gravar), o Cursor e o repositório. Decisão: `markdown/decisoes/2026-12-01-painel-desligado-sem-registros.md`.
- **Sem agente real em teste sem o ok do humano;** nunca expor chaves; nunca relançar em laço após erro.
- **Regra de ouro:** backup antes de alterar, hash antes e depois, reler o que foi salvo. Skills mudam no box, no espelho `skills/` e na descrição do bot ao mesmo tempo.

## 8. Estrutura de pastas

```
Fabrica-Agentica-V2/
├── README.md
├── skills/                    # espelho das skills do box: arquiteto-* (7) e bootstrapper-* (3)
├── contratos/
│   ├── contrato-webhook-criacao.md
│   ├── contrato-webhook-destruicao.md
│   ├── contrato-destruicao-api-interna.md
│   └── execucao-verificacao/fluxo-contrato-verificacao.md
├── scripts/                   # criação, destruição, notificadores e testes
├── excalidraw/                # diagramas (fonte); índice em LINKS.md
├── markdown/
│   ├── fases/                 # documento de cada fase (camada 3 do Arquiteto)
│   ├── modelos/               # fichas arquiteto.md e bootstrapper.md; visão geral fábrica-agêntica-v2.md
│   ├── regras/                # convencoes-fabrica.md
│   ├── automacoes/            # comunicacao-bidirecional-cursor.md
│   ├── decisoes/              # registro das decisões, por data
│   └── comunicacao.md
├── painel/                     # DESATIVADO desde 01/12/2026: código mantido, serviço parado, sem uso
│   ├── painel-de-demandas.html          # painel real (Atualizar chama 127.0.0.1:8790)
│   ├── painel-de-demandas-simulado.html # painel simulado, com dados de exemplo
│   ├── img/                             # capturas do painel
│   └── servico/                         # serviço local do painel, só em 127.0.0.1:8790
│       ├── servico-painel.ps1           # GET / (painel), POST /api/demandas/diff, POST /resposta-cartao (grava e avisa o Arquiteto), POST /api/vivo (desliga sozinho sem abas)
│       ├── iniciar-painel.cmd           # dois cliques: sobe o serviço oculto e abre o painel
│       └── parar-painel.cmd             # dois cliques: encerra só o serviço do painel
└── exemplos/
    └── review-visual/         # modelo e exemplos reais do resumo visual da review
```

## 9. Onde vive cada coisa

| O quê | Onde |
| --- | --- |
| Skills (fonte) | box: `/home/box/agent-data/workflows/arquiteto-*` e `bootstrapper-*`. Espelho no PC: `skills/`. |
| Fichas dos bots | `markdown/modelos/arquiteto.md` e `markdown/modelos/bootstrapper.md` |
| Visão geral e regras comuns | `markdown/modelos/fábrica-agêntica-v2.md` |
| Scripts, config e testes | `scripts/` |
| Diagramas | `excalidraw/`, índice em `excalidraw/LINKS.md` |
| Painel de demandas (desativado desde 01/12/2026) | `painel/painel-de-demandas.html` (real) e `painel/painel-de-demandas-simulado.html` (simulado), só como histórico |
| Arquivos de estado e respostas antigos (sem uso desde 01/12/2026) | `<pasta-do-usuario>\Projetos\Fabrica-Agentica-estado\`, fora do Git; ficaram como estavam e nada novo é gravado |
| Aviso da resposta ao Arquiteto (sem uso desde 01/12/2026) | webhook assinado (`X-Painel-Signature`, HMAC-SHA256) da rotina do Mestre de obras, que repassa por mensagem entre agentes só ao Arquiteto da seção. URL e segredo nas variáveis de usuário `FABRICA_V2_ARQUITETO_<8 primeiros do id>_WEBHOOK_URL` / `_KEY`, nunca no Git |
| Modelo e exemplos do resumo visual da review | `exemplos/review-visual/` |

## 10. Painel de demandas (desativado)

Desativado desde 01/12/2026, a pedido do humano: o serviço local foi parado e os arquivos em `painel/` ficam no repositório só como histórico (decisão: `markdown/decisoes/2026-12-01-painel-desligado-sem-registros.md`).
