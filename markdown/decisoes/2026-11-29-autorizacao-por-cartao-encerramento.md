# Decisão: autorização de encerramento também por cartão de pergunta

**Data:** 29/11/2026 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Complementa:** `2026-11-20-ponteiro-autorizacao-encerramento.md` (a trava e e o campo `autorizacao_ref` continuam; passa a valer também o cartão respondido).

## Problema
O humano autorizou o encerramento clicando num cartão de pergunta no chat do Arquiteto. As ferramentas de transcrição gravam essa resposta no cartão (por exemplo `[question card] ... outcome: answered "<texto>"`), em geral como mensagem do assistente e sem `speakerId` `cu:`. A trava e de 20/11/2026 só aceitava mensagem digitada com `role` `user` e `speakerId` `cu:`. O Arquiteto não conseguia montar o `autorizacao_ref` e o handoff ficava parado, mesmo com a autorização dada.

## O que foi decidido
Além da mensagem digitada `user`/`cu:`, vale como `autorizacao_ref` o cartão de pergunta respondido no próprio histórico do Arquiteto, nestas condições:
1. a mensagem imediatamente anterior é a pergunta de encerramento, com alcance igual ao `escopo`;
2. nenhuma mensagem posterior do humano (`cu:`) revoga;
3. `autorizacao_texto` é o texto literal da opção escolhida.

Autorização só relatada por outro agente (`agent:`) continua inválida. O log de encerramento registra a posição, a janela de hora, o texto da opção e se a autorização veio de mensagem digitada ou de cartão/botão.

## Ressalva
As ferramentas de transcrição, no estado verificado em 29/11/2026, não mostram quem clicou no cartão (`speakerId` `cu:` não vem nessa mensagem). A prova do cartão é a posição no histórico do Arquiteto, o texto da opção, a pergunta imediatamente anterior e a ausência de revogação posterior. Se o app passar a expor quem clicou, a regra deve exigir esse campo.

O id curto de mensagem do turno (do tipo `t12u`) continua sem uso como ponteiro nem como prova.

## O que mudou
- Skills (biblioteca carregável e espelho no PC): `bootstrapper-encerramento` (trava e), `arquiteto-destruicao` (como montar o ponteiro), `arquiteto-regras`, `bootstrapper-start` e `arquiteto-review-merge`.
- Fichas: `markdown\modelos\arquiteto.md`, `bootstrapper.md`, `fábrica-agêntica-v2.md`.
- Também: `markdown\fases\fase-review.md`, `contratos\contrato-destruicao-api-interna.md`, `contratos\contrato-webhook-destruicao.md` e `README.md`.
- Descrição do Bootstrapper no app: a ficha `bootstrapper.md` mudou; a descrição no app precisa ser atualizada para bater. A descrição do Arquiteto no app não foi preparada nesta rodada: a ficha `arquiteto.md` já cobre os próximos Arquitetos.
- Não alterados: o script `destruir-secao-api.py` e as decisões antigas.

## Arquivos e hashes (SHA-256, 8 primeiros caracteres)
| Arquivo (V2) | Antes | Depois |
| --- | --- | --- |
| `skills\bootstrapper-encerramento.md` | 9FC757E4 | 3D2FAB03 |
| `skills\arquiteto-destruicao.md` | 58FE2B7E | C6694534 |
| `skills\arquiteto-regras.md` | 3B8CB7D1 | E1C66B7C |
| `skills\bootstrapper-start.md` | 0701601E | BC400286 |
| `skills\arquiteto-review-merge.md` | 637B7514 | 8691DD43 |
| `markdown\modelos\arquiteto.md` | 5FF63AF6 | F6C19761 |
| `markdown\modelos\bootstrapper.md` | 3040D55B | 49607741 |
| `markdown\modelos\fábrica-agêntica-v2.md` | D3B9D138 | 64E5F820 |
| `markdown\fases\fase-review.md` | 4A5B2B95 | 62F0BCBE |
| `contratos\contrato-destruicao-api-interna.md` | 026D83C9 | 4491885F |
| `contratos\contrato-webhook-destruicao.md` | ECFBB2C8 | 0DFA671A |
| `README.md` | DBFB8956 | 2981CB11 |

Backup do PC: `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-V2\backups\autorizacao-cartao-20261129-1004`. Backup do box: `/workspace/backups/autorizacao-cartao-20261129-1004`.
