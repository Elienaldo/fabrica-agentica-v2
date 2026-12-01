# Decisão: cartão de encerramento respondido tarde continua válido

**Data:** 01/12/2026 (horário da Bahia)
**Pedido de:** Elienaldo (confirmado no chat do Bootstrapper)
**Executado por:** Mestre de obras
**Complementa:** `2026-11-20-ponteiro-autorizacao-encerramento.md` e `2026-11-29-autorizacao-por-cartao-encerramento.md` (a trava e, o campo `autorizacao_ref` e o cartão respondido continuam; no cartão, a janela de 5 minutos deixa de se aplicar).

## Problema
No encerramento da feat-adega-iniciar-sem-console, o Arquiteto enviou o cartão de pergunta às 17:03 e o Elienaldo respondeu por volta das 17:37. A trava e exigia que a hora do cartão caísse na janela de 5 minutos de `hora_iso`. As ferramentas de transcrição gravam a hora do ENVIO do cartão, não a da resposta. A regra antiga travou. O Bootstrapper encerrou com o sim direto do Elienaldo.

## O que foi decidido
No encerramento da feature, um cartão de pergunta respondido no chat do próprio Arquiteto vale mesmo se a resposta vier horas ou dias depois do envio. Responder tarde não invalida a autorização.

- Para o cartão, a janela de 5 minutos não se aplica: o histórico grava a hora do ENVIO do cartão, não a da resposta.
- `hora_iso` no `autorizacao_ref` (e `autorizacao_hora`) é, no cartão, essa hora gravada do envio; o handoff informa isso.
- A prova da hora é: `hora_iso` igual ou posterior ao envio do cartão, e igual ou anterior à primeira mensagem do Arquiteto depois do cartão.
- Continua obrigatório que não haja revogação posterior.
- Na busca por texto literal quando a posição não confere, o cartão é procurado sem janela de hora, e só serve se houver exatamente um cartão de encerramento respondido.
- Mensagem digitada continua com a janela de 5 minutos.
- Resposta repassada por outro bot (por exemplo pelo painel de demandas) continua não valendo.

## O que mudou
- Skill `bootstrapper-encerramento` no box: já aplicada (sha 221d533c); o espelho `skills/bootstrapper-encerramento.md` no PC foi alinhado a ela.
- Skill `arquiteto-destruicao`: texto final em staging no box (esta rodada não aplica a skill no app); espelho `skills/arquiteto-destruicao.md` no PC, idêntico ao staging.
- Fichas: `markdown/modelos/arquiteto.md` e `markdown/modelos/bootstrapper.md`.
- Contrato: `contratos/contrato-destruicao-api-interna.md`.
- `README.md` (seção 5, com o link desta decisão).
- Descrição do Arquiteto restante (6c20f4e9): não afirma a janela de 5 minutos para cartão. O parágrafo da ficha foi atualizado; o trecho antigo e o novo ficaram em staging para aplicar na descrição.
- Não alterados: o script `destruir-secao-api.py`, as decisões antigas, e docs que não descreviam a janela de 5 minutos no cartão.

## Arquivos e hashes (SHA-256, 8 primeiros caracteres)
| Arquivo (V2) | Antes | Depois |
| --- | --- | --- |
| `skills/arquiteto-destruicao.md` | C6694534 | F4674C03 |
| `skills/bootstrapper-encerramento.md` | 1D71B504 | 221D533C |
| `markdown/modelos/arquiteto.md` | EE8FD9F5 | 80DA5D9E |
| `markdown/modelos/bootstrapper.md` | F58EE51B | E633BC9F |
| `contratos/contrato-destruicao-api-interna.md` | C3BEC949 | 2A81D64C |
| `README.md` | 73392634 | 907D5947 |
