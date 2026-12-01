# Decisão: arquivo de estado por seção para o painel de demandas

**Data:** 01/12/2026, ~00:03 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Status:** REVOGADA em 01/12/2026, por `2026-12-01-painel-desligado-sem-registros.md` (painel desligado, sem arquivo de estado nem registros).

## Problema
O painel de demandas precisa refletir a fase e as pendências de cada seção sem gastar uma rodada de bot a cada clique em Atualizar. O Arquiteto já está no turno quando a fase muda ou quando abre (e quando o humano responde) uma pergunta ou decisão.

## O que foi decidido
Nova regra §32 do Arquiteto, na camada 1 (`arquiteto-regras`): um arquivo de estado por seção, fora do Git, em `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\<id-da-seção>.jsonl`. Sempre que o Arquiteto muda a fase, abre uma pergunta/decisão para o humano, o humano responde, ou a prioridade é definida ou muda, ele acrescenta uma linha nesse arquivo no mesmo turno. O serviço local do painel ainda não foi construído. A pasta de estado não é criada nesta rodada: os Arquitetos a criam quando forem gravar.

Esta §32 não restabelece a regra 32 removida em 17/11/2026 (`markdown/decisoes/2026-11-17-remover-regra32-v2.md`, sobre exclusão de cards de execução). É uma regra nova, no número que ficou livre no índice da camada 1.

## Formato
Texto canônico, igual ao da skill `arquiteto-regras`:

## 32. Arquivo de estado por seção (painel de demandas)
Sempre que o Arquiteto muda a fase da demanda ou abre uma pergunta/decisão para o humano (cartão ou mensagem que espera resposta dele), acrescenta, no mesmo turno, uma linha ao arquivo de estado da seção. Grava também quando o humano responde (aguardando volta a false) e quando a prioridade é definida ou muda, para o painel não ficar com pendência velha.
- Caminho, no PC do humano: `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\<id-da-seção>.jsonl`. Um arquivo por seção, fora do repositório e do Git. Crie a pasta e o arquivo se não existirem.
- Só acrescenta (append). Uma linha JSON por evento, UTF-8 sem BOM. Nunca edita nem apaga linhas anteriores. No PowerShell 5: `[IO.File]::AppendAllText($caminho, $linha + "`n", (New-Object Text.UTF8Encoding $false))`.
- Cada linha é o retrato completo da demanda naquele momento. O serviço do painel lê só a última linha de cada arquivo.
- Campos, nesta ordem:
  - `v`: 1 (versão do formato).
  - `seq`: número crescente; o da última linha + 1 (1 no arquivo novo).
  - `em`: data/hora ISO 8601 com fuso -03:00.
  - `secao`: id da seção (ex.: `section-mx3cnx08-1`).
  - `demanda`: nome oficial da feature (ex.: `feat-adega-iniciar-sem-console`).
  - `sistema`, `tipo` (`feature` ou `fix`), `titulo` (curto, legível).
  - `fase`: `pesquisa`, `planejamento`, `implementacao`, `revisao`, `testes` ou `concluida`.
  - `evento`: `fase-mudou`, `pergunta-aberta`, `pergunta-respondida` ou `prioridade-definida`.
  - `aguardando`: `true` ou `false`. Com `true`, `pergunta` (texto exato) e `opcoes` (lista) preenchidos; com `false`, `null` e `[]`.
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

## O que mudou
- Biblioteca carregável no box: `arquiteto-regras` (já atualizada pelo Elienaldo; não editada nesta rodada).
- Espelho no PC: `skills\arquiteto-regras.md`.
- Documentação: `markdown\regras\convencoes-fabrica.md`, `markdown\modelos\fábrica-agêntica-v2.md` e `README.md` (Padrões, regra 32).
- Fichas e descrições do Arquiteto no app (`markdown\modelos\arquiteto.md` e as descrições dos bots): não alteradas nesta rodada. A descrição já lista deveres e a regra 28, e precisa receber a §32; o Elienaldo atualiza as descrições.

## Arquivos e hashes (SHA-256, 8 primeiros caracteres)
| Arquivo (V2) | Antes | Depois |
| --- | --- | --- |
| `skills\arquiteto-regras.md` | E1C66B7C | 3791B02E |
| `markdown\regras\convencoes-fabrica.md` | A25BC843 | 76484850 |
| `markdown\modelos\fábrica-agêntica-v2.md` | 35B3A26A | 1156CA2D |
| `README.md` | D9D84E59 | DDB96E37 |
