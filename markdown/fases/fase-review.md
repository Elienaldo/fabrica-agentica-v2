# Fábrica agêntica - Fase REVIEW

Registro em texto da fase REVIEW na V2. Entra depois do handoff da fase IMPLEMENT e termina com o PR mergeado. O Arquiteto é o único bot da feature e conduz a review inteira.

```mermaid
flowchart LR
  A[PR aberto, vem da fase IMPLEMENT] --> N["NOVA SESSÃO NO CURSOR (ARQUITETO)<br/>aberta antes de passar info; passa projeto, feature e número do PR; modelo informado ou padrão"]
  N -- "Arquiteto solicita ao modelo do Cursor que dispare a skill the-judge com --pr número" --> J[the-judge: review do PR]
  J -- resultado --> C[Arquiteto: resumo visual em HTML]
  C -. decisão informada .-> H((HUMANO))
  H -- decisão --> AR[ARQUITETO]
  J -- limpo, sem blocker pendente --> M[Arquiteto: merge]
  J -- should fix ou nit --> S[Correção dos findings]
  S -- devolve --> J
  J -- blocker --> H
  S -- complexo ou com risco, ou 3 rodadas --> H
  AR -- flag autoriza blocker --> S
  M --> F[PR mergeado]
  F -. aviso de merge .-> H
  M -. "merge quebrou: conflito ou CI vermelho" .-> H
  subgraph DEV["DEPOIS DO MERGE: AMBIENTE DEV"]
    DS["ARQUITETO<br/>depois do merge,<br/>pede autorização ao humano<br/>e roda o script no PC"]
    DM["SCRIPT LOCAL NO PC<br/>Arquiteto roda o script de atualização de dev do projeto<br/>gera só o executável de dev do main,<br/>troca o binário e confere a porta de dev"]
    SK["SMOKE TEST NO PC<br/>Arquiteto roda depois de cada script:<br/>porta/serviço + endpoint de saúde<br/>+ consulta real de leitura à API e ao banco do projeto"]
    DN["Fase dev, depois do merge<br/>com smoke dev OK, o humano testa o dev local<br/>e pede ajustes ao modelo, pelo Arquiteto<br/>prod só com o script de prod do projeto (confirmação explícita),<br/>depois que o humano validar, + smoke prod<br/>smoke prod falhou: rollback e encerramento bloqueado"]
  end
  F --> DS
  DS -- "com o sim do humano, executa o script no PC" --> DM
  DM -- "OK na porta de dev e commit" --> DS
  DS -- "logo depois do script" --> SK
  SK -- "smoke OK ou prova que falhou" --> DS
  DS -. "avisa: dev atualizado, endereço local do dev" .-> H
  linkStyle 13 stroke:#f87171,stroke-dasharray:5 3,color:#f87171
  linkStyle 16 stroke:#4ade80
  linkStyle 18 stroke:#4ade80
  linkStyle 19 stroke:#f87171,stroke-dasharray:5 3,color:#f87171
```

## Peças

| Peça | O que faz |
| --- | --- |
| the-judge | Review de PR. Classifica findings em blocker, should fix e nit. No máximo 3 rodadas por execução. Se estourar 3 rodadas com blocker, para e escala pro humano. Nova rodada, depois de uma correção, só revisa o diff novo. |
| Resumo visual | O Arquiteto transforma o resultado da the-judge em um HTML visual, com linguagem direta e simples, para facilitar a decisão. O HTML é visto no app do Grok Bot. Blockers e itens não bloqueantes (should fix e nit) ficam em destaque, e o que precisa de decisão humana é destacado. Usa obrigatoriamente o modelo `exemplos/review-visual/modelo-resumo-review.html`. Exemplos reais em `exemplos/review-visual/`. |
| Correção dos findings | Corrige should fix e nit, mexendo só no necessário, na sessão da review. Não reclassifica nem muda a severidade dos findings. Should fix complexo ou com risco de efeito colateral vai pro humano. Blocker nunca é corrigido sem flag de autorização humana. Depois de corrigir, devolve pra the-judge. No máximo 3 rodadas de correção; depois trava e escala. |
| Arquiteto (merge) | Dispara o merge no GitHub só se não houver blocker pendente e o veredito da última rodada da the-judge passou limpo. Nit pode permanecer. Se a correção usou flag de blocker autorizado e a the-judge validou, o merge é automático, sem nova avaliação humana. |
| Arquiteto | Faz a comunicação com o humano: leva as escaladas, registra as decisões e avisa o humano no merge. |
| Humano | Decide blocker, should fix complexo ou com risco e as travas anti-loop. Autoriza correção de blocker com flag. |
| PR mergeado | Handoff final da fábrica. |

## Review obrigatória antes do merge

Toda solicitação passa pela fase de review antes do merge, sem exceção de caminho. O Arquiteto não dispara merge nem trata autorização de PR como dispensa da review. A única exceção é quando o humano afirma por escrito que assume a responsabilidade e solicita bypass explícito do review.

## Travas anti-loop e escalada

- 3 rodadas da the-judge com blocker: para e escala pro humano.
- Correção dos findings: no máximo 3 rodadas; depois trava e escala.
- Should fix gerado 3 vezes seguidas após correções: trava para intervenção humana.
- Blocker novo: sempre vai pro humano.
- Should fix complexo ou com risco de efeito colateral: humano.
- Blocker com decisão humana que inclui sugestão de correção: corrige com a flag, a the-judge valida, e se passou o merge é automático, sem nova avaliação humana.

## Sessão da review

A review começa com o Arquiteto solicitando ao Cursor uma nova sessão, com contexto limpo e com o modelo informado ou o padrão, sem exceção, antes de passar qualquer informação. O handoff entre fases passa sempre pelo Arquiteto, que dispara a sessão nova. As rodadas da the-judge e da correção seguem na sessão da review.

**Arquivamento do agente da implementação (desde 13/12/2026):** assim que a implementação terminar e a fase REVIEW for aberta, o Arquiteto arquiva imediatamente o agente da fase anterior (implementação), porque arquivar encerra o ciclo de vida do agente e impede que assinaturas de PR ou CI voltem a acordá-lo. Na implementação, o prompt de lançamento já proíbe o agente de se inscrever em eventos de PR e de CI depois de abrir o PR (não chamar `subscribe_github_pr` nem `subscribe_github_ci`); ver `fase-implement.md`.

## AMBIENTES DEV E PROD: SCRIPTS LOCAIS

Não existe link de dev vindo da nuvem. Os dois ambientes do projeto ficam no PC do humano, na pasta/repositório local do projeto, e são atualizados por scripts versionados no repositório do próprio projeto. A fábrica serve a qualquer projeto: scripts, executáveis, bancos, portas e endpoints são os do projeto e ficam documentados no repositório dele (por exemplo, no `AGENTS.md` ou no `README.md` do projeto). Se o projeto não os definir, o Arquiteto não improvisa: avisa o humano e pede a definição.

| Script | Ambiente | O que faz |
| --- | --- | --- |
| Script de atualização de dev do projeto | dev, serviço/executável de dev, porta de dev do projeto | Busca o `origin/main` numa pasta de trabalho separada, gera só o executável de dev, para o serviço antigo, faz cópia de segurança do binário e do banco de dev, troca o binário, sobe o serviço e confere a porta. Se não responder, volta o binário anterior. |
| Script de atualização de prod do projeto (com confirmação explícita) | prod, serviço/executável de prod, porta de prod do projeto | O mesmo para prod, em pasta de trabalho própria. Sem a confirmação explícita não roda. |

Nenhum dos dois substitui banco, configuração nem arquivos de dados do projeto. **Gate:** nenhum script roda sem autorização explícita do humano. **Quem roda é o próprio Arquiteto, direto no PC do humano**; o modelo do Cursor não roda esses scripts. Regra na seção 13 de `arquiteto-review-merge`.

### Smoke test depois de cada subida (desde 11/12/2026)

OK na porta não basta. Logo depois de cada script, o próprio Arquiteto roda no PC o smoke test do ambiente (só leitura, nunca grava no banco). Passa só com as três provas:

| Prova | Dev | Prod |
| --- | --- | --- |
| Porta/serviço do ambiente responde | porta de dev do projeto | porta de prod do projeto |
| Endpoint de saúde do projeto | sucesso (e ambiente dev, quando a resposta informa) | sucesso (e ambiente prod, quando a resposta informa) |
| Consulta real de leitura à API e ao banco do projeto | sucesso com dados válidos | sucesso com dados válidos |

- **Smoke dev:** antes de dizer que o dev está pronto e antes de pedir o OK de prod (GATE 4). Falhou: não pede o OK de prod; avisa qual prova falhou e pede a decisão.
- **Smoke prod:** logo depois do script de atualização de prod do projeto, antes do aviso de que instalou nos dois e antes da pergunta de encerramento (GATE 5).

### Rollback de produção (critério explícito, desde 11/12/2026)

O deploy de prod faz cópia do binário e do banco do projeto antes de trocar. Smoke de prod falhou em qualquer prova: o Arquiteto faz o rollback na hora (1) para o serviço/executável do projeto; (2) restaura o backup do binário + banco da cópia desse deploy, os dois juntos; (3) sobe o serviço de prod do projeto e roda o smoke de prod de novo; (4) avisa o humano o que falhou e o que foi restaurado. Regressão crítica apontada pelo humano depois do smoke também dispara o rollback; se já houver gravações em prod depois da cópia, o Arquiteto avisa que elas se perdem e pede a confirmação. **GATE 5 bloqueado:** sem smoke de prod OK, não há pergunta de encerramento nem handoff ao Bootstrapper. Decisão: `markdown/decisoes/2026-12-11-smoke-test-e-rollback-dev-prod.md`.

## SUBIDA PARA PRODUÇÃO

1. O smoke dev passa e o humano aprova o ambiente de dev.
2. Após essa aprovação, o Arquiteto pergunta ao humano se ele quer subir para o ambiente de produção e fazer o build de prod.
3. O Arquiteto só executa o script de atualização de prod do projeto depois que o humano confirmar explicitamente. Ambiente de produção não pode ser atualizado de forma automática sem confirmação humana.
4. **A subida vale para os DOIS ambientes, dev e prod.** Com a confirmação, o Arquiteto executa no PC, a partir do mesmo commit do `main`, o script de atualização de dev do projeto (se o dev ainda não estiver nesse commit) e o script de atualização de prod do projeto, acompanha até os dois terminarem com OK na porta e roda o smoke de prod. Nunca faz só prod. Se um falhar ou ficar pendente, não diz que subiu: avisa qual falhou, o que o script restaurou, e pede a decisão.
5. **Smoke de prod falhou: rollback.** Para o serviço do projeto, restaura o backup do binário + banco da cópia do deploy, confere de novo, avisa o humano e não faz a pergunta de encerramento (GATE 5 bloqueado).
6. **Pergunta de encerramento, logo depois.** Só com o smoke de prod OK. No mesmo turno do aviso de que instalou nos dois ambientes, o Arquiteto pergunta ao humano se quer encerrar a feature, sem esperar o pedido, dizendo o alcance exato (Arquiteto, seção e grupos, sem volta). A pergunta não é autorização: só a resposta afirmativa explícita do humano (digitada ou pelo cartão/botão) gera o aviso ao Bootstrapper (`arquiteto-destruicao`, seção 24, com o ponteiro dessa resposta). Sem resposta, resposta ambígua ou "depois", não há aviso e a feature segue aberta.

Quando a fase REVIEW abrir grupo, ele se chama `review-<nome-da-feature>` (exemplo: `review-feat-nome-da-feature`), com o nome da feature igual ao da seção criada (prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens). Regra em `../comunicacao.md`, seção 5.
