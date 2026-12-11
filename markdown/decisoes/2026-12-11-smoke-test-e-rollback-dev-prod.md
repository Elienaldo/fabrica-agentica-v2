# 11/12/2026 — Smoke test depois de cada subida e rollback de produção (crítica 5)

**Decisão do Elienaldo, 11/12/2026, em chamada de voz com o Mestre de obras.** Resolve a crítica 5 do fluxograma geral da V2 (“dev e prod com verificação fraca”: o documentado era só OK na porta 8081/8080 e o teste manual do humano; faltava smoke test e critério de volta para prod).

## Regra permanente (etapa 9, DEV / PROD)

1. **Smoke dev (porta 8081):** logo depois de `D:\Projetos\Adega\atualizar-dev.ps1`, o próprio Arquiteto roda no PC do humano o smoke test automatizado e só então diz que o dev está pronto e pede o OK de produção (GATE 4). Smoke falhou: não pede o OK de prod; avisa qual prova falhou e pede a decisão.
2. **Smoke prod (porta 8080):** logo depois de `D:\Projetos\Adega\atualizar-prod.ps1 -Confirmo`, o mesmo smoke, antes do aviso de que instalou nos dois ambientes e antes da pergunta de encerramento (GATE 5).
3. **Provas do smoke (só leitura, nunca grava no banco):** (a) a porta responde; (b) `GET /api/ambiente` responde 200 com `env` igual ao ambiente (`dev` ou `prod`); (c) `GET /api/catalogo/rotulos` responde 200 com JSON válido (consulta real ao SQLite). Quem roda é o Arquiteto; o modelo do Cursor não roda scripts nem smoke.
4. **Rollback de produção (critério explícito):** o deploy de prod faz cópia do binário e do SQLite antes de trocar. Se o smoke de prod falhar em qualquer prova, o Arquiteto faz o rollback na hora, sem nova autorização: para o `Adega.exe`, restaura o par binário + SQLite da cópia desse deploy (os dois juntos), sobe com `abrir-adega.ps1`, roda o smoke de prod de novo e avisa o humano o que falhou e o que foi restaurado. Regressão crítica apontada pelo humano depois do smoke também dispara o rollback; se já houver gravações em prod depois da cópia, o Arquiteto avisa que elas se perdem e pede a confirmação.
5. **GATE 5 bloqueado:** sem smoke de prod OK, não há pergunta de encerramento nem handoff ao Bootstrapper. A feature segue aberta até a correção passar de novo por merge, dev, smoke dev, OK do humano, prod e smoke prod. Nunca encerrar a feature nem destruir o Arquiteto com produção quebrada.
6. Nada aqui remove gates existentes: dev e prod continuam exigindo autorização explícita do humano, e prod continua exigindo `-Confirmo` e subida em dev E prod.

## Onde a regra vive (mesma versão em todos)

- Biblioteca do Arquiteto: `arquiteto-review-merge` §13 (regra completa), `arquiteto-regras` (núcleo), `arquiteto-comunicacao-humana` (aviso ao humano); espelhos em `skills/`.
- Ficha do Arquiteto: descrição do bot e `markdown/modelos/arquiteto.md` (item 6 e gates humanos).
- Docs: `markdown/fases/fase-review.md` (seções de smoke e rollback), `markdown/modelos/fábrica-agêntica-v2.md`, `README.md`.
- Diagrama: `excalidraw/geral/fluxograma-geral-fabrica-v2-20261211.excalidraw` (etapa 9: SMOKE DEV, SMOKE PROD, ROLLBACK DE PROD; crítica 5 marcada como resolvida) e `excalidraw/geral/mapa-bots-e-criticas-v2-20261211.md`.

## Pendência conhecida

Na data desta decisão, `atualizar-dev.ps1` e `atualizar-prod.ps1` não existem em `D:\Projetos\Adega` nem no git do Adega (só `abrir-adega.ps1`, `abrir-adegadev.ps1` e `build-exes.ps1`). A regra de subida, smoke e rollback depende desses scripts e do backup que eles fazem; criá-los (ou apontar o caminho certo) é tarefa no repositório do Adega, fora desta mudança.

## Backup

Antes da mudança: `C:\Users\Elienaldo\Projetos\backups-fabrica-v2\backup-v2-critica5-20261211\` (PC) e `/workspace/diagramas-v2/backups/antes-critica5-20261211/` (box), com `sha256-antes.txt`.
