# Fábrica Agêntica V2 — mapa dos bots e críticas (11/12/2026)

Diagrama: `fluxograma-geral-fabrica-v2-20261211.excalidraw` (PNG e SVG ao lado). Fontes lidas: `fabrica-agentica-v2` (README, `markdown/modelos/`, `markdown/fases/`, `skills/`, `markdown/decisoes/`) e as skills `arquiteto-*` e `bootstrapper-*` do box. Estado alvo adotado hoje: `tlc-spec-lean` 3.4.0 (`plan.md` + `review.md`, sem `checks.md`/`verification.md`), `tlc-plan`/`tlc-implement` removidas.

## Mapa dos bots

| Ator | Tipo | Job | Ciclo de vida |
| --- | --- | --- | --- |
| Humano (Elienaldo) | pessoa | Pede a feature; decide os gates: OK separado dos cenários e do protótipo, aprovação do plan, blocker/should fix complexo/travas, review antes do merge, dev e prod, encerramento | sempre |
| Bootstrapper | bot permanente | Papel 1: recebe o pedido, cria o nome `feat-`/`fix-`, roda `criar-secao-feature.py`, confere a seção, cria o Arquiteto e sai. Papel 2: no encerramento valida as travas e roda `destruir-secao-api.py`. Repassa o aviso do webhook de criação | permanente |
| Âncora V2 | bot permanente de apoio | Alvo do script de criação: é movida para abrir a seção e devolvida. Sem ficha | permanente |
| Arquiteto | bot por feature | Avalia/classifica (5 perguntas), decide a fase, conduz research/plan/implement/review, opera o Cursor, faz merge, roda dev/prod no PC com autorização, avisa o Bootstrapper do encerramento. Único canal com o humano | 1 por feature, criado e apagado pelo Bootstrapper |
| Cursor (agentes de nuvem) | executor | Uma sessão nova por fase, VM e branch próprias. Só o Arquiteto abre sessão. Retorno por notificação de conclusão | por fase |
| Mestre de obras | bot de manutenção | Fora do fluxo da feature: mantém skills, fichas e docs (regra de ouro: backup, hash antes e depois, biblioteca e docs juntos) | permanente |

Skills (não são agentes): `grill-with-ui`, `tlc-prd`, `prototype`, `cenários visuais` (research); `tlc-spec-lean` 3.4.0 (plan e implement); `the-judge` (review do PR); `wayfinder` (opcional, só início de projeto).

## Decisões do diagrama
- 5 raias (Bootstrapper, Humano, Arquiteto, Cursor, GitHub/PC/apoio) e 10 colunas: entrada, seção+Arquiteto, avaliação, research, plan, implement, review, merge, dev/prod, encerramento.
- Todo handoff entre fases passa pelo Arquiteto e leva só a decisão e o caminho do artefato (regra 28), com sessão nova do Cursor em cada fase.
- PR aparece só depois do push final do implement; the-judge revisa o PR; merge só com última rodada limpa.
- A revisão interna da lean (`review.md`, `verified_sha`, `fix_pass_sha`) fica dentro da sessão de implement; a regra do Arquiteto diz que ela não substitui a the-judge.
- Âncora V2, script de destruição, branch, PR e scripts do PC ficam como apoio; o Mestre de obras aparece tracejado, fora do fluxo.
- Riscos são numerados 1 a 5 no diagrama e batem com as críticas abaixo; pontos fortes F1 e F2 em verde. Crítica 5 resolvida: no diagrama a etapa 9 ganhou SMOKE DEV, SMOKE PROD e ROLLBACK DE PROD (selo azul "novo · crítica 5") e o selo 5 do painel ficou verde.
- Renderização: PNG/SVG gerados da mesma cena do `.excalidraw` por `src/gen_fluxograma.py` + `src/render.py` (não pelo editor do Excalidraw).

## Críticas (por ordem de peso)
1. **Arquiteto é ponto único de falha e gargalo.** Conduz as 4 fases, opera o Cursor, roda scripts no PC, faz o merge e é o único canal com o humano; na research também avalia o que ele mesmo produziu (advogado do diabo). Sem registros de estado, a retomada depende só do histórico do chat. A V2 reduziu bots de propósito, mas isso ainda não foi comprovado em teste real (README).
2. **Revisão dupla depois da lean 3.4.0.** Review interna (`review.md`) no implement e the-judge no PR. Custa tokens, e o `verified_sha` fica velho quando a the-judge pedir correção. Definir o que cada uma cobre e quem atualiza o sha. Ponto de atenção: a lean diz que push exige ok explícito, e a V2 manda o modelo fazer push.
3. **Handoff Cursor → Arquiteto sem dono para erro e timeout.** O retorno é só a notificação de conclusão; erro e timeout nunca foram observados (doc de comunicação), a varredura de status foi vetada (decisão 15/11) e a V2 não foi testada de ponta a ponta com o Arquiteto.
4. **Bootstrapper com dois papéis é saudável, com ressalva.** Não se sobrepõem no tempo e o Arquiteto não pode apagar a si mesmo (decisão 15/11). A dependência Bootstrapper ↔ Arquiteto é circular mas controlada (um cria, o outro pede a destruição). Risco: o papel 2 é destrutivo e sem volta, e a autorização por cartão tem autoria que o app não mostra. Exigir texto digitado para destruir.
5. **Dev e prod com verificação fraca — RESOLVIDA em 11/12/2026 (etapa 9, decisão do Elienaldo).** Antes: OK só na porta e teste manual do humano; prod conferia só a porta. Agora (regra permanente e válida para qualquer projeto, §13 de `arquiteto-review-merge`, decisão `markdown/decisoes/2026-12-11-smoke-test-e-rollback-dev-prod.md`), usando script, executável, banco, endpoints e portas do próprio projeto:
   - **Smoke dev:** logo após o script de atualização de dev do projeto, o Arquiteto roda o smoke automatizado no PC (porta/serviço + endpoint de saúde + consulta real de leitura à API e ao banco do projeto) antes de pedir o OK de prod no GATE 4. Falhou: não pede o OK de prod.
   - **Smoke prod:** logo após o script de atualização de prod do projeto (com confirmação explícita), o mesmo smoke, antes da pergunta de encerramento (GATE 5).
   - **Rollback:** smoke de prod falhou (ou regressão crítica): para o serviço do projeto, restaura o backup do binário + banco feito pelo deploy, confere o serviço, avisa o humano e bloqueia o GATE 5 (não pergunta encerramento, não envia handoff ao Bootstrapper).

## O que está bom
- **F1:** gates humanos explícitos e loops com saída (3 rodadas e escala; blocker é sempre humano; review obrigatória; prod só com confirmação; encerramento com travas e dry-run).
- **F2:** sessão nova por fase e handoff só com caminho conferido no remoto; quem cria (Bootstrapper) não é quem conduz (Arquiteto); o plan passa por sub-agente que tenta quebrá-lo antes do humano.

## Observações
- Ao ler (≈11h BRT), os docs da V2 no clone (`fase-plan.md`, `fábrica-agêntica-v2.md`) e as skills do espelho ainda citavam `checks.md`/`verification.md` e `tlc-plan`/`tlc-implement`; a skill `arquiteto-fases` do box foi atualizada às 11:17 para a 3.4.0. O diagrama segue o alvo; a atualização casada dos docs e do espelho é de outra tarefa e não foi tocada aqui.
- 1ª versão (≈11h BRT): nada foi alterado em nenhum projeto, na V1, no git ou no PC do Elienaldo.
- Atualização da crítica 5 (≈13h BRT, 11/12/2026): diagrama, docs da V2, ficha do Arquiteto e skills `arquiteto-review-merge`, `arquiteto-regras` e `arquiteto-comunicacao-humana` atualizados juntos. Versão agnóstica a projeto (≈13h30 BRT): removidas todas as referências a projeto, executável, caminho, banco, endpoint, porta e script específicos; backups em `backups/antes-critica5-20261211/` e `backups/antes-agnostica-20261211/`.
- **Regra para cada projeto:** a fábrica não fixa scripts, portas nem endpoints. Cada projeto deve fornecer, no próprio repositório (por exemplo, no `AGENTS.md` ou no `README.md`), o script de atualização de dev e o de prod (com confirmação explícita), a cópia de segurança do binário + banco, o endpoint de saúde e a consulta de leitura do smoke. Sem isso, o Arquiteto avisa o humano e pede a definição.
