# Decisão: pergunta-respondida com o texto exato da pergunta (arquivo de estado do painel)

**Data:** 01/12/2026, 13:08 (horário da Bahia)
**Pedido de:** Elienaldo (autorização para ajustar a regra dos dois Arquitetos)
**Executado por:** Mestre de obras
**Status:** REVOGADA em 01/12/2026, por `2026-12-01-painel-desligado-sem-registros.md` (painel desligado, sem arquivo de estado nem registros).

## Problema
O painel de demandas mostrava cartão velho como pendente. Na seção `section-mx3g4jyo-1` (fix-adega-consultas-fornecedor), o Arquiteto 6c20f4e9 gravou a pergunta das 11:07 (`pergunta-aberta`) e depois só `fase-mudou` (12:08 e 12:29), porque a resposta veio pelo chat. E a linha `pergunta-respondida` das 10:46 veio com `pergunta` `null`, como a §32 mandava ("com `false`, `null` e `[]`"), então o painel não sabia qual cartão ela fechava.

## Fonte real encontrada
A gravação vem da §32 da skill `arquiteto-regras` (camada 1, `/home/box/agent-data/workflows/arquiteto-regras/SKILL.md`, espelho `skills/arquiteto-regras.md`), resumida na linha do "Essencial" e na ficha `markdown/modelos/arquiteto.md`. Nenhuma outra skill do Arquiteto trata do arquivo de estado. A regra nova entra no mesmo lugar, sem duplicar.

## O que foi decidido
- Pergunta que bloqueia o fluxo: linha `pergunta-aberta` com `aguardando` `true`, a pergunta exata e as opções.
- Resposta do humano (no chat ou pelo painel): linha `pergunta-respondida` com `aguardando` `false` e `pergunta` com o texto exato da pergunta respondida.
- Mudança de fase: `fase-mudou` (depois da `pergunta-respondida`, se a mudança veio da resposta).
- Seção nova cria o arquivo na primeira linha.
- Não gravar `aguardando` `false` nem `fase-mudou` com pergunta ainda sem resposta: o painel (desde 1332d05) trata essas linhas como resposta e tira o cartão.
- O formato continua v1; só o campo `pergunta` passa a ser preenchido em `pergunta-respondida`. O serviço do painel já liga `pergunta-respondida` ao cartão pelo texto da pergunta.

## O que mudou
- Skill `arquiteto-regras` no box: texto final em staging, aplicado pelo Elienaldo.
- Espelho `skills/arquiteto-regras.md`, idêntico ao staging.
- Ficha `markdown/modelos/arquiteto.md` (parágrafo "Arquivo de estado"); o mesmo trecho vai para a descrição dos dois Arquitetos, aplicada pelo Elienaldo.
- Cópias da §32 em `markdown/regras/convencoes-fabrica.md` e `markdown/modelos/fábrica-agêntica-v2.md`, e a regra 32 no `README.md`.

## Aplicação
- aplicado no box e nas descrições 13:14, descrições afbf87ef -> aabb90cd

## Arquivos e hashes (SHA-256, 8 primeiros caracteres)
| Arquivo | Antes | Depois |
| --- | --- | --- |
| `skills/arquiteto-regras.md` | 6D2FEC79 | EA903F76 |
| `markdown/modelos/arquiteto.md` | 17CF075F | EE8FD9F5 |
| `markdown/regras/convencoes-fabrica.md` | 05FC973C | ACFB27D7 |
| `markdown/modelos/fábrica-agêntica-v2.md` | 1156CA2D | 038680CC |
| `README.md` | BD9580DD | 73392634 |
