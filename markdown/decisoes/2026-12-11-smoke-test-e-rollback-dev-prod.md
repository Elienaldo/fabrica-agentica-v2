# 11/12/2026 — Smoke test depois de cada subida e rollback de produção

**Decisão do humano, 11/12/2026, em chamada de voz com o Mestre de obras.** Contexto: o documentado para dev e prod era só OK na porta e o teste manual do humano; faltava smoke test e critério de volta para prod. A regra está registrada na seção “Smoke test e rollback de dev e prod (etapa 9, 11/12/2026)” de `excalidraw/geral/mapa-bots-e-criticas-v2-20261211.md`.

**A fábrica serve a qualquer projeto.** A atualização, o smoke test e o rollback usam o script, o executável, o banco, os endpoints e as portas **do próprio projeto**. A V2 não fixa nomes de projeto, de executável, de caminho, de banco, de endpoint, de porta nem de script. Cada projeto fornece e documenta isso no próprio repositório (por exemplo, no `AGENTS.md` ou no `README.md` do projeto): script de atualização de dev, script de atualização de prod (com confirmação explícita), cópia de segurança do binário + banco, endpoint de saúde e a consulta de leitura usada no smoke. Se o projeto não tiver algum desses itens, o Arquiteto não improvisa: avisa o humano e pede a definição.

## Regra permanente (etapa 9, DEV / PROD)

1. **Smoke dev:** logo depois do script de atualização de dev do projeto, o próprio Arquiteto roda no PC do humano o smoke test automatizado e só então diz que o dev está pronto e pede o OK de produção (GATE 4). Smoke falhou: não pede o OK de prod; avisa qual prova falhou e pede a decisão.
2. **Smoke prod:** logo depois do script de atualização de prod do projeto (com confirmação explícita), o mesmo smoke, antes do aviso de que instalou nos dois ambientes e antes da pergunta de encerramento (GATE 5).
3. **Provas do smoke (só leitura, nunca grava no banco):** (a) a porta/serviço do ambiente responde; (b) o endpoint de saúde do projeto responde com sucesso e, quando a resposta informa o ambiente, com o ambiente certo (dev ou prod); (c) uma consulta real de leitura à API e ao banco do projeto responde com sucesso e dados válidos. Quem roda é o Arquiteto; o modelo do Cursor não roda scripts nem smoke.
4. **Rollback de produção (critério explícito):** o deploy de prod faz cópia do binário e do banco do projeto antes de trocar. Se o smoke de prod falhar em qualquer prova, o Arquiteto faz o rollback na hora, sem nova autorização: para o serviço/executável do projeto, restaura o backup do binário + banco (os dois juntos), sobe o serviço de prod do projeto, roda o smoke de prod de novo e avisa o humano o que falhou e o que foi restaurado. Regressão crítica apontada pelo humano depois do smoke também dispara o rollback; se já houver gravações em prod depois da cópia, o Arquiteto avisa que elas se perdem e pede a confirmação.
5. **GATE 5 bloqueado:** sem smoke de prod OK, não há pergunta de encerramento nem handoff ao Bootstrapper. A feature segue aberta até a correção passar de novo por merge, dev, smoke dev, OK do humano, prod e smoke prod. Nunca encerrar a feature nem destruir o Arquiteto com produção quebrada.
6. Nada aqui remove gates existentes: dev e prod continuam exigindo autorização explícita do humano, e prod continua exigindo confirmação explícita e subida em dev E prod.

## Onde a regra vive (mesma versão em todos)

- Biblioteca do Arquiteto: `arquiteto-review-merge` §13 (regra completa), `arquiteto-regras` (núcleo), `arquiteto-comunicacao-humana` (aviso ao humano); espelhos em `skills/`.
- Ficha do Arquiteto: descrição do bot e `markdown/modelos/arquiteto.md` (item 6 e gates humanos).
- Docs: `markdown/fases/fase-review.md` (seções de smoke e rollback), `markdown/modelos/fábrica-agêntica-v2.md`, `README.md`.
- Diagrama: `excalidraw/geral/fluxograma-geral-fabrica-v2-20261211.excalidraw` (etapa 9: SMOKE DEV, SMOKE PROD, ROLLBACK DE PROD) e `excalidraw/geral/mapa-bots-e-criticas-v2-20261211.md` (seção “Smoke test e rollback de dev e prod”).

## Backup

Antes da primeira versão: `<pasta-do-usuario>\Projetos\backups-fabrica-v2\backup-v2-critica5-20261211\`. Antes da versão agnóstica a projeto: `<pasta-do-usuario>\Projetos\backups-fabrica-v2\backup-v2-agnostica-20261211\`.
