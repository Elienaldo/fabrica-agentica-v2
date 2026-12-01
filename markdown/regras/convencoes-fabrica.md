# Convenções da fábrica agêntica

**Data:** 2026-11-02 · **Adaptado para a V2:** 2026-11-15

## Branches

Toda nova solicitação cria uma branch nova. Nunca se reutiliza branch de outra solicitação.

**Padrão de nome:** `feat/YYYYMMDD-nome-da-task`

- `feat` é a abreviação de feature.
- `YYYYMMDD` é ano, mês e dia.
- `nome-da-task` é o slug gerado automaticamente pelo Arquiteto a partir das palavras principais da solicitação, sem artigos e preposições, com até uns três termos e hífen entre eles. O slug é o mesmo nome da task.

**Exemplo:** `feat/20261102-botao-login`

**Por quê:** isola uma solicitação da outra e deixa o merge limpo.

## Campos que a notificação de conclusão não traz

A notificação de conclusão do agente de nuvem não traz o campo tipo nem o slug de origem. Os dois vêm do Arquiteto, que os registra no livro-razão ao lançar o agente e os recupera pelo ID do agente. Quem preenche esses campos é o Arquiteto, não o agente que roda. Não há webhook no fluxo.

## Criação de bots: sempre pelo modelo

Na V2, o único bot criado pela fábrica é o Arquiteto, e quem cria é o Bootstrapper. O Arquiteto não é criado à mão no app: é criado dinamicamente, um por feature. O Bootstrapper recebe a feature, roda o script que cria a seção com o nome da feature e, com a seção confirmada, cria o Arquiteto exclusivo daquela feature dentro dela.

- O modelo do Arquiteto é a ficha `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-V2\markdown\modelos\arquiteto.md`: nome, job, anti-jobs, voz, quando acorda e como concreto. O Bootstrapper não cria o Arquiteto de cabeça nem a partir de descrição solta no pedido.
- Se o pedido contradisser a ficha, vale a ficha; a divergência vai ao Elienaldo antes de criar.
- Passos e limites da criação: skills `bootstrapper-start` e `bootstrapper-criacao-arquiteto`. Encerramento da feature: skill `bootstrapper-encerramento`.

**Por quê:** mantém cada Arquiteto igual ao que foi desenhado e aprovado.

## Modelo padrão

O modelo padrão da fábrica é o grok-4.7 com reasoning_effort high, fast false e context 500k (ver seção 30 de arquiteto-operacao-cursor): toda solicitação ao Cursor sem modelo explícito usa esse padrão. Se o humano solicitar um modelo específico no início do fluxo, ele segue em todas as fases até o final. A troca de modelo no meio do fluxo não é automática. Se o grok-4.7 estiver com créditos esgotados, usa outro modelo disponível, nunca o esgotado.

## Regra de ouro de atualização

**Regra de ouro de atualização (decisão do Elienaldo; dono: Mestre de obras):** toda atualização de regra de um bot da fábrica é conduzida pelo Mestre de obras, que no mesmo trabalho atualiza a documentação do projeto (`C:\Users\Elienaldo\Projetos\Fabrica-Agentica-V2`) e a biblioteca correspondente, com backup antes e hash antes/depois. A biblioteca do Arquiteto é o conjunto das skills (`arquiteto-regras` na camada 1 e as 7 de camada 2; no box, `/home/box/agent-data/workflows/arquiteto-*`; no PC, o espelho `skills\arquiteto-*.md`). No Bootstrapper, a biblioteca são as skills `bootstrapper-*` (box e espelho `skills\`), a descrição do bot no app e a ficha `markdown\modelos\bootstrapper.md`. Documento e biblioteca não podem ficar com versões diferentes. Vale para todos os trabalhos futuros, sem precisar reescrever cada perfil.

## Economia de contexto (regra 28) vale para todos os bots

Decisão do Elienaldo (12/11/2026): a regra 28 (conversa nova por fase, handoff enxuto, economia de contexto) aplica-se a todos os bots da fábrica, sem exceção. O Arquiteto carrega a regra 28 na skill `arquiteto-fases` (camada 2) e na ficha `markdown\modelos\arquiteto.md`; o Bootstrapper, na ficha `markdown\modelos\bootstrapper.md`, adaptada a ele. Não há texto canônico único: cada ficha carrega a sua versão.

## Regras do Arquiteto em 3 camadas (economia de contexto)
Decisao do Elienaldo em 12/11/2026. A biblioteca de regras do Arquiteto e carregada em camadas, nao inteira a cada turno:
- Camada 1 (`arquiteto-regras`): nucleo sempre presente, com o essencial (inclui a §32, arquivo de estado por seção para o painel de demandas), o gatilho de carregamento por fase e o indice dos blocos.
- Camada 2 (6 skills por funcao): `arquiteto-fases`, `arquiteto-research`, `arquiteto-review-merge`, `arquiteto-destruicao` (aviso de encerramento ao Bootstrapper), `arquiteto-operacao-cursor` e `arquiteto-comunicacao-humana` — carregadas so quando o Arquiteto assume aquela funcao.
- Camada 3: documentos de fase em `markdown\fases`, anexados sob demanda.
A mensagem de handoff traz o nome da fase e dispara o carregamento das camadas 2 e 3. Biblioteca e documentacao sao mantidas alinhadas (regra de ouro). Nenhum gate, autorizacao ou validacao humana foi removido.

## Nome dos grupos (13/11/2026)
Decisão do Elienaldo (13/11/2026, 14:21 Bahia): o grupo de cada fase se chama `<fase>-<nome-da-feature>`, por exemplo `research-feat-nome-da-feature`, com o nome da feature igual ao da seção criada (prefixo `feat` ou `fix`, hífen e o nome em minúsculas com hífens), gerado automaticamente. Não se usa prefixo `grupo-`. Não existe grupo inicial nem grupo de direção: a comunicação é um grupo por fase, criado pelo Arquiteto, só com ele e o humano. Regra completa em `markdown\comunicacao.md`, seção 5.

## 32. Arquivo de estado por seção (painel de demandas)
Decisão do Elienaldo em 01/12/2026, ~00:03 (horário da Bahia, por voz). Texto canônico na skill `arquiteto-regras` (§32), copiado abaixo, sem divergir. Atualizada em 01/12/2026, 13:08 (autorização do Elienaldo): pergunta que bloqueia o fluxo grava `pergunta-aberta`; a resposta (no chat ou pelo painel) grava `pergunta-respondida` com o texto exato da pergunta; mudança de fase grava `fase-mudou` (`markdown/decisoes/2026-12-01-estado-pergunta-respondida.md`). A pasta de estado é criada pelos Arquitetos, não nesta documentação.

O arquivo de estado mantém o painel fiel ao fluxo. No mesmo turno do evento, o Arquiteto acrescenta uma linha:
- **Pergunta que bloqueia o fluxo** (cartão ou mensagem que espera resposta do humano): `evento` `pergunta-aberta`, `aguardando` `true`, `pergunta` com o texto exato e `opcoes` com as opções exatas (`[]` se for resposta livre). Duas perguntas abertas são duas linhas.
- **Humano respondeu** (no chat ou pelo painel): `evento` `pergunta-respondida`, `aguardando` `false` e `pergunta` com o texto exato da pergunta respondida (o mesmo da linha `pergunta-aberta`). Uma linha por pergunta respondida.
- **Mudou de fase:** `evento` `fase-mudou`. Grave a resposta antes (linha `pergunta-respondida`) se a mudança veio dela.
- **Prioridade definida ou mudou:** `evento` `prioridade-definida`.
- Não grave `aguardando` `false` nem `fase-mudou` com pergunta ainda sem resposta: o painel trata linha posterior com `aguardando` `false` ou mudança de fase como resposta e tira o cartão.
- Caminho, no PC do humano: `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\<id-da-seção>.jsonl`. Um arquivo por seção, fora do repositório e do Git. Seção nova: crie a pasta e o arquivo na primeira linha (primeira pergunta ou mudança de fase), com `seq` 1.
- Só acrescenta (append). Uma linha JSON por evento, UTF-8 sem BOM. Nunca edita nem apaga linhas anteriores. No PowerShell 5: `[IO.File]::AppendAllText($caminho, $linha + "`n", (New-Object Text.UTF8Encoding $false))`.
- Cada linha é o retrato completo da demanda naquele momento. O serviço do painel lê todas as linhas (conversa e cartões, em ordem) e usa a última como situação atual.
- Campos, nesta ordem:
  - `v`: 1 (versão do formato).
  - `seq`: número crescente; o da última linha + 1 (1 no arquivo novo).
  - `em`: data/hora ISO 8601 com fuso -03:00.
  - `secao`: id da seção (ex.: `section-mx3cnx08-1`).
  - `demanda`: nome oficial da feature (ex.: `feat-adega-iniciar-sem-console`).
  - `sistema`, `tipo` (`feature` ou `fix`), `titulo` (curto, legível).
  - `fase`: `pesquisa`, `planejamento`, `implementacao`, `revisao`, `testes` ou `concluida`.
  - `evento`: `fase-mudou`, `pergunta-aberta`, `pergunta-respondida` ou `prioridade-definida`.
  - `aguardando`: `true` ou `false`. Com `true`, `pergunta` (texto exato) e `opcoes` (lista) preenchidos. Com `false`, `opcoes` `[]` e `pergunta` `null`, exceto em `pergunta-respondida`, que leva o texto exato da pergunta respondida.
  - `prioridade`: `P1`, `P2`, `P3` ou `null`.
  - `prioridadeDefinidaPor`: `humano`, `arquiteto-sugestao` ou `null`.
  - `prioridadeMotivo`: motivo curto, opcional, ou `null`.
  - `autor`: id do Arquiteto que escreveu a linha.
- Prioridade só com fonte: a que o humano definiu, ou sugestão do Arquiteto marcada como `arquiteto-sugestao`. Sem fonte, `null`. Nunca inventar nenhum campo.
- Falha ao gravar não trava o fluxo: avisa o humano no mesmo turno e segue.
- Não substitui o livro-razão nem o registro do estado da demanda (§10); é só o retrato para o painel.

Exemplo de linha:
```json
{"v":1,"seq":7,"em":"2026-11-30T14:40:00-03:00","secao":"section-mx3cnx08-1","demanda":"feat-adega-iniciar-sem-console","sistema":"adega","tipo":"feature","titulo":"Iniciar sem console","fase":"testes","evento":"pergunta-aberta","aguardando":true,"pergunta":"Posso instalar no ambiente de testes (porta 8081)?","opcoes":["Sim, pode instalar no dev","Ainda não"],"prioridade":null,"prioridadeDefinidaPor":null,"prioridadeMotivo":null,"autor":"04e56f4f-0bbc-490f-bc6d-f69d77d344c3"}
```

Resposta à mesma pergunta (linha seguinte):
```json
{"v":1,"seq":8,"em":"2026-11-30T15:02:00-03:00","secao":"section-mx3cnx08-1","demanda":"feat-adega-iniciar-sem-console","sistema":"adega","tipo":"feature","titulo":"Iniciar sem console","fase":"testes","evento":"pergunta-respondida","aguardando":false,"pergunta":"Posso instalar no ambiente de testes (porta 8081)?","opcoes":[],"prioridade":null,"prioridadeDefinidaPor":null,"prioridadeMotivo":null,"autor":"04e56f4f-0bbc-490f-bc6d-f69d77d344c3"}
```
