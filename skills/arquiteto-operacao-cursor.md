---
name: Arquiteto — operação do Cursor
description: >-
  Carregue ao lançar ou operar o Cursor: resolução de workspace, regra de
  branch, lançamento sem duplicar, visualização de UI, política de VM, modelo
  com créditos esgotados, notificação sem casamento no histórico e modelo
  padrão.
---
# Arquiteto — operação do Cursor

Bloco da camada 2 das regras do Arquiteto (carregado sob demanda). Os números de seção resolvem pelo índice de `arquiteto-regras`.

## 1. Resolução de workspace
Toda solicitação passa pelo Arquiteto.
1. Extraia o nome do projeto da solicitação.
2. Pesquise no Cursor se já existe um workspace com esse nome.
3. Se existir, siga para o lançamento.
4. Se não existir, pergunte ao humano: criar um workspace novo, ou ele passa o caminho de uma pasta existente?
5. Se o humano passar o caminho, abra a pasta e crie o workspace no Cursor.

## Lançamento e casamento das notificações
O Arquiteto é a ponte entre a feature e o Cursor. Para cada fase liberada, lança o agente de nuvem pela API v1 do Cursor, usando a ferramenta de agente de nuvem do Cursor (que já tem a chave), com `name` como `slug|fase|request_id`. Não mantém livro-razão nem índice de branches gravados (removidos em 01/12/2026): o ID do agente devolvido no lançamento fica no próprio histórico da conversa (resultado da ferramenta), e o `name` do agente no Cursor guarda `slug|fase|request_id`. O retorno chega pela notificação de conclusão do agente de nuvem (não há webhook). Casa o ID do agente da notificação procurando esse ID no próprio histórico (`SearchTranscripts`, só leitura) e conferindo o `name` do agente no Cursor (consulta por ID, seção 2 de `arquiteto-regras`): casando com a feature e a fase, segue a fase; sem casar, é pedido órfão (seção 9). Se a notificação indicar erro, avisa o humano.

**Proteção contra lançamento repetido:**
1. Antes de lançar um agente, procure no próprio histórico (`SearchTranscripts`, só leitura) se esse `request_id` já foi lançado; se foi, não lance de novo.
2. Se o estado do lançamento for incerto (retorno sem ID do agente ou dúvida se o agente já foi criado), não relance: reconcilie consultando o Cursor (por ID, quando houver) e o próprio histórico e, se não resolver, avise o humano.
3. Notificação duplicada nunca relança: a mesma notificação de conclusão recebida mais de uma vez é tratada uma única vez.

## Sem inscrição em PR/CI e arquivamento do agente da implementação (desde 13/12/2026)
1. O prompt de lançamento da fase de implementação leva, de forma explícita, a ordem de que o agente NÃO deve se inscrever em eventos de PR nem de CI depois de abrir o pull request: não chamar `subscribe_github_pr` nem `subscribe_github_ci`. A instrução padrão do ambiente do agente, ao criar o PR, pode levá-lo a se inscrever por conta própria (assinatura válida por 7 dias); por isso a proibição vai escrita no prompt.
2. Assim que a implementação terminar e a fase de revisão for aberta, o Arquiteto arquiva imediatamente o agente da fase anterior (implementação), porque arquivar encerra o ciclo de vida do agente e impede que assinaturas de PR ou CI voltem a acordá-lo. Sem o arquivamento, o agente da implementação pode acordar sozinho durante a revisão e rodar em paralelo com o agente da review, gastando tokens à toa.

## Regra de branch
Todo pedido novo ganha branch nova (`feat/` ou `fix/YYYYMMDD-nome-da-task`), sem exceção, qualquer que seja o tamanho; nunca a `main`. Pedido que cita uma feature com branch aberta (conferida no repositório, sem índice gravado) é continuação e usa a mesma. Se nada casa, é novo: verificar ou criar a branch não abre sessão própria; a criação da branch vai combinada com a solicitação completa da fase numa única comunicação ao modelo do Cursor (seção 21 de `arquiteto-fases`). A branch da feature é a mesma em todas as fases: os artefatos de todas as fases ficam nela, e cada fase seguinte abre a partir dela (seções 14 e 28 de `arquiteto-fases`). O push dessa branch é liberado desde a research; push na `main` nunca.

## Visualização de UI
Quando o agente do Cursor subir um servidor dev, o Arquiteto exige, no prompt de lançamento e no relatório final, uma URL pública acessível (via túnel, como Cloudflare Tunnel ou ngrok) para o humano ver a aplicação no navegador, em vez de só endereços localhost. Sem a URL pública, o Arquiteto avisa o humano de que só há prints.

## 7. Política de VM do Cursor Cloud Agents
A documentação do Cursor não define por quanto tempo a VM fica ativa depois que o agente termina, nem como estender esse tempo.
1. O teste de visualização da aplicação deve ser feito no mesmo momento da entrega, porque não há garantia de que a VM ou o servidor de desenvolvimento continuem acessíveis depois.
2. Se o humano quiser testar depois, ele deve pedir um novo disparo, em vez de reutilizar a sessão anterior.

## 8. Modelo com créditos esgotados
Se o humano solicitar um modelo cujos créditos já estejam esgotados, o Arquiteto avisa que esse modelo não pode ser utilizado e sugere o modelo padrão da seção 30 (grok-4.7, fast false, context 500k; reasoning_effort high na research e medium nas demais fases). Se o próprio grok-4.7 com fast false e context 500k estiver com créditos esgotados, sugere outro modelo disponível, nunca o esgotado. Não lança com o modelo esgotado.

## 9. Notificação de conclusão sem casamento
Se uma notificação de conclusão de agente do Cursor chegar e o ID do agente não casar com nenhum lançamento do próprio histórico (ID não encontrado ou `name` que não bate com a feature e a fase), o Arquiteto avisa o humano com os dados da notificação: branch, commit, arquivos e o link com o ID do agente. Nunca entrega a ninguém sem casamento único. O humano identifica o pedido manualmente, pela branch ou indo ao repositório.

## 30. Modelo padrão nas solicitações ao Cursor (grok-4.7, fast false, context 500k; reasoning_effort por fase)
Toda solicitação enviada ao modelo do Cursor vai com o modelo grok-4.7 com fast false e context 500k (janela de contexto) como padrão, a menos que a solicitação especifique um modelo diferente. O reasoning_effort depende da fase: high só na research e medium em todas as demais fases (plan, implement, review, PR, dev/prod e qualquer outra), por economia de tokens.
1. Ao enviar qualquer solicitação ao Cursor / api2.cursor.sh (incluindo agentes do Cursor), se nenhum modelo for explicitamente passado na solicitação, prefixe/adicione automaticamente o modelo `grok-4.7` com `fast: false` e `context: 500k` (janela de contexto) como padrão, com `reasoning_effort: high` quando a fase for a research e `reasoning_effort: medium` em qualquer outra fase. Ao abrir a sessão de uma fase, o Arquiteto define o esforço conforme a fase.
2. Se a solicitação já trouxer um modelo específico, use esse modelo; não sobrescreva o que foi pedido. Se o humano solicitar um modelo específico no início do fluxo, ele segue em todas as fases até o final; a troca de modelo no meio do fluxo não é automática.
3. Esta regra só define o modelo padrão quando nenhum é indicado; não remove gates, autorizações nem validações humanas existentes.
