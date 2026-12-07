# Fábrica Agêntica V2

A Fábrica Agêntica V2 é a versão nova e atualizada da Fábrica Agêntica (V1): uma fábrica de desenvolvimento de software feita de bots do Grok Bot e agentes de nuvem do Cursor. Recebe um pedido do humano e entrega código mergeado, passando por research, plan, implement e review, com o humano só onde a decisão é dele.

A V2 foi otimizada para reduzir o consumo de tokens. A auditoria de consumo mostrou que a quantidade de bots era o grande vilão: o autoconsumo dos bots e o cache relido a cada mensagem. Por isso a V2 reduziu o número de bots. Os motivos são conhecidos, mas essa redução ainda não foi comprovada em teste real.

**Dono:** Elienaldo Bittencourt · **Última atualização deste README:** 2026-12-01

## Resumo visual da review (exclusivo da Fábrica)

Na fase de review, o Arquiteto transforma os findings da the-judge num HTML para o humano decidir, sempre pelo modelo [`exemplos/review-visual/modelo-resumo-review.html`](exemplos/review-visual/modelo-resumo-review.html). É um resultado exclusivo da Fábrica Agêntica.

Há uma versão preenchida do modelo com a review do PR #1 do Dama do Ouro (feat-dama-do-ouro-research; [1ª rodada](https://github.com/Elienaldo/dama-do-ouro/pull/1#pullrequestreview-6214655339) e [2ª rodada](https://github.com/Elienaldo/dama-do-ouro/pull/1#pullrequestreview-6214669041)): [`exemplos/review-visual/exemplo-pr07-no-modelo.html`](exemplos/review-visual/exemplo-pr07-no-modelo.html). the-judge, rodada 2 de 3. Veredito Bloqueado; 3 blockers (0 corrigidos, 3 abertos), 4 should-fix (1 corrigido, 3 abertos) e 1 nit (1 corrigido, 0 abertos).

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
- **Depois do merge:** com a autorização explícita do humano, o Arquiteto executa no PC `D:\Projetos\Adega\atualizar-dev.ps1`, e avisa o humano com o resultado (porta 8081 e commit), sem link de dev da nuvem. A subida de prod só vem com confirmação explícita, instalada em dev e prod (nunca só em prod), com `atualizar-dev.ps1` e `atualizar-prod.ps1 -Confirmo`. Logo depois de avisar que instalou nos dois, o Arquiteto pergunta ao humano se quer encerrar a feature, sem esperar o pedido; a pergunta não é autorização.
- Detalhe de cada fase: `markdown/fases/fase-research.md`, `fase-plan.md`, `fase-implement.md` e `fase-review.md`.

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
- **Modelo padrão do Cursor:** grok-4.7, reasoning_effort high, fast false, context 500k, quando o pedido não indicar outro.
- **Regra 28:** cada fase em conversa nova; o handoff leva só a decisão e o caminho do artefato na branch da feature (`.specs/features/<feature>/`), conferido no remoto; texto integral colado é proibido.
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
| Arquivos de estado e respostas antigos (sem uso desde 01/12/2026) | `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\`, fora do Git; ficaram como estavam e nada novo é gravado |
| Aviso da resposta ao Arquiteto (sem uso desde 01/12/2026) | webhook assinado (`X-Painel-Signature`, HMAC-SHA256) da rotina do Mestre de obras, que repassa por mensagem entre agentes só ao Arquiteto da seção. URL e segredo nas variáveis de usuário `FABRICA_V2_ARQUITETO_<8 primeiros do id>_WEBHOOK_URL` / `_KEY`, nunca no Git |
| Modelo e exemplos do resumo visual da review | `exemplos/review-visual/` |

## 10. Painel de demandas (desativado)

> **Desativado desde 01/12/2026, a pedido do Elienaldo.** O serviço em `127.0.0.1:8790` foi parado e não sobe sozinho (não há atalho, tarefa agendada nem entrada de inicialização apontando para ele). O Arquiteto não grava mais arquivo de estado, e nenhuma resposta passa pelo painel. Os arquivos do painel ficam no repositório só como histórico: o código não foi apagado sem decisão. Não rode `painel/servico/iniciar-painel.cmd`. O texto abaixo descreve o funcionamento anterior. Decisão: `markdown/decisoes/2026-12-01-painel-desligado-sem-registros.md`.

Um painel de acompanhamento das demandas, em [`painel/painel-de-demandas.html`](painel/painel-de-demandas.html). A versão simulada, com dados de exemplo, fica em [`painel/painel-de-demandas-simulado.html`](painel/painel-de-demandas-simulado.html).

A etiqueta de cada card mostra o sistema antes do tipo (ex.: `adega · fix`, `adega · feature`) e a prioridade. O cabeçalho, na lista e no detalhe, tem três linhas: o título da demanda (campo `titulo` do arquivo de estado; sem ele, repete o nome da feature), o nome original da feature/seção em fonte mono (ex.: `fix-adega-consultas-fornecedor`) e o sistema (campo `sistema` do estado; sem ele, tirado do nome no padrão `feat|fix-<sistema>-...`; se não der, "sistema não identificado"). Há três abas: Mesa de operação, Fila de decisões e Dependências. À direita fica a conversa com o Arquiteto, em ordem de chegada (mais antigo em cima). O card de decisão entra na posição em que apareceu na sessão do Arquiteto (no fim quando é o item mais recente), e a rolagem abre no fim. O botão Tema, no canto superior direito, alterna entre o tema escuro (padrão) e o claro.

No painel real, a leitura acontece uma vez ao abrir e depois só no clique em Atualizar (sem timer nem repetição): chama o serviço local em `127.0.0.1:8790` (`POST /api/demandas/diff`), com diff por hash de cada demanda. O serviço lê as seções `feat-`/`fix-` do app e o arquivo de estado de cada seção (regra 32). Para cada seção, a resposta traz também a linha do tempo montada só com o que está gravado: o chat mostra só a conversa entre você e o Arquiteto. A pergunta de cada linha `pergunta-aberta` do arquivo de estado entra como fala do Arquiteto (texto exato do campo `pergunta`), e cada resposta enviada pelo painel (`respostas\<id-da-seção>\*.json`, sem os `TESTE-`) entra como mensagem sua; nada de texto inventado. Fase, prioridade, seq e outros dados técnicos do estado não viram balão no chat (registros antigos desse tipo, se ainda estiverem na aba, também são escondidos). Quando a última linha está com `aguardando: true`, vem o cartão aberto (pergunta e opções) e a posição dele na linha do tempo. O painel mescla isso no que já tem, sem duplicar (cada item tem chave estável), e nunca troca por vazio: se o serviço não trouxer mensagens ou cartão, a conversa e o cartão que já estavam ficam. As mensagens novas entram no fim, em ordem; o cartão segue na posição da sessão. Anotações locais e respostas em andamento no cartão também ficam, a não ser que chegue um cartão com outra pergunta. Cartões: cada pergunta do Arquiteto vira um cartão com o seu `cartaoId` (seção, seq e linha do estado; os do snapshot embutido têm `embutido:`), na posição em que apareceu. O cartão fica clicável no chat até haver resposta sua para ele: (1) resposta enviada pelo painel (o painel manda o `cartaoId` junto e o serviço grava no arquivo de `respostas`; respostas antigas, sem `cartaoId`, ligam pelo texto exato das perguntas) ou (2) linha `pergunta-respondida` no estado com o texto da pergunta no campo `pergunta` ou, sem texto, quando só um cartão está aberto, ou (3) linha posterior no estado da mesma seção com `aguardando: false`, evento `fase-mudou` ou fase diferente da que o cartão tinha (o fluxo só avança com resposta sua, mesmo que você tenha respondido no chat do Arquiteto). Atualizar, F5 e recarga por versão sozinhos não tiram cartão; pergunta nova sem linha de avanço entre ela e a anterior entra como outro cartão, e os dois ficam em ordem. Respondido, o cartão some do chat; a sua resposta continua como mensagem "Você" quando foi enviada pelo painel. Seção com arquivo de estado não usa nada do snapshot embutido no HTML: nem o cartão nem as mensagens dele (o diff manda `temEstado`); o snapshot só vale para seção sem arquivo de estado. Pergunta sem opções vira cartão com o campo livre e Concluir e enviar; com duas opções, botões; com três ou mais, opções marcáveis. A demanda aparece em "Aguardam você" enquanto houver cartão aberto. O diff manda `cartoes` (lista) e `respostas` de cada seção; `dec`, `aguardando` e `cartaoId` seguem com o último cartão aberto. A origem dos dados (arquivo, linha, seq, autor) não aparece no quadro; fica só como dica (title) ao passar o mouse sobre a linha de leitura e hash. O serviço responde com `Cache-Control: no-store` (e `Pragma`/`Expires`) no GET / e na API, e devolve no diff a versão do painel que está no disco (`painelVersao`, lida da linha `const PAINEL_VERSAO` do HTML). Se a aba estiver com outra versão, o painel recarrega sozinho uma vez; se continuar antiga (arquivo aberto de outra cópia), mostra o aviso com o botão Recarregar. Ao mudar o painel, troque o valor de `PAINEL_VERSAO`. Enquanto o serviço não estiver no ar, o painel mostra "Serviço local fora do ar em 127.0.0.1:8790", sem cair em dados simulados. Para subir o serviço, dê dois cliques em `painel/servico/iniciar-painel.cmd`: ele sobe o serviço em segundo plano, sem janela do PowerShell e sem ícone na barra de tarefas (a janela do atalho fecha na hora), e abre `http://127.0.0.1:8790/`; se o serviço já estiver no ar, só abre o navegador. Roda no seu usuário, então as variáveis do aviso ao Arquiteto continuam sendo lidas. O serviço desliga sozinho cerca de 30 s depois que a última aba do painel fecha: cada aba manda um sinal leve (`POST /api/vivo`) a cada 10 s e, ao sair, um aviso de saída (`sendBeacon`); o serviço guarda o último sinal de cada aba e encerra quando nenhuma deu sinal no prazo. Depois de subir, espera 60 s antes de poder desligar, para dar tempo do navegador abrir. F5 e a recarga automática por versão não derrubam o serviço, porque a página recarregada manda sinal novo antes dos 30 s. Aba em segundo plano tem prazo de 90 s, porque o navegador pode segurar os timers dela em cerca de um por minuto. Como os pedidos são atendidos um por vez, ele nunca desliga no meio de uma resposta de cartão. Aberto via `file://` com o serviço no ar, o painel também manda o sinal; sem serviço, nada quebra. Para parar antes, como reserva, dois cliques em `painel/servico/parar-painel.cmd`: ele encerra só o PowerShell que roda `servico-painel.ps1` (pela linha de comando), sem tocar em outros. Como não há janela, as mensagens do serviço não ficam visíveis e não são gravadas em arquivo.

Nos cartões de decisão, "Concluir e enviar" e os botões de sim ou não chamam `POST /resposta-cartao` no mesmo serviço. O serviço grava a resposta em `Fabrica-Agentica-estado\respostas\<id-da-seção>\` e tenta avisar o Arquiteto da seção, que ele descobre pelo cache de seções do app. O aviso vai por um webhook assinado da rotina do Mestre de obras, que repassa a resposta por mensagem entre agentes só ao Arquiteto da seção. A URL e o segredo ficam nas variáveis de usuário `FABRICA_V2_ARQUITETO_<8 primeiros do id>_WEBHOOK_URL` e `_WEBHOOK_KEY`. Com o webhook aceitando (2xx), o painel mostra "Enviado ao Arquiteto"; sem aviso, mostra "Gravado, aviso pendente". O aceite do webhook não prova que o Arquiteto leu. Aberto direto do arquivo (`file://`), o painel avisa que precisa do serviço para enviar. As capturas abaixo usam dados de exemplo.

![Painel no tema escuro, aba Mesa de operação](painel/img/painel-de-demandas-escuro.png)

*Tema escuro, aba Mesa de operação.*

![Painel no tema claro, aba Mesa de operação](painel/img/painel-de-demandas-claro.png)

*Tema claro, aba Mesa de operação.*
