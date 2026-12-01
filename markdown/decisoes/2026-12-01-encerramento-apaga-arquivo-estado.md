# Decisão: o encerramento da feature apaga o arquivo de estado da seção

**Data:** 01/12/2026, 00:04 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Status:** REVOGADA em 01/12/2026, por `2026-12-01-painel-desligado-sem-registros.md` (painel desligado, sem arquivo de estado nem registros).
**Complementa:** `2026-11-17-encerramento-feature-bootstrapper.md` (a cadeia de exclusão continua igual) e a regra §32 de `arquiteto-regras` (arquivo de estado por seção).

## Problema
A regra §32 do Arquiteto cria, fora do Git, um arquivo de estado por seção para o painel de demandas: `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\<id-da-seção>.jsonl`. Quando o Bootstrapper encerra a feature, a seção é destruída, mas o arquivo ficaria órfão na pasta.

## O que foi decidido
1. No encerramento da feature, `scripts/destruir-secao-api.py` ganha UM passo novo no final da cadeia. A cadeia existente (Arquiteto na etapa 4, seção na etapa 5, grupos na etapa 6) não muda em nada: nenhuma linha existente do script foi alterada, só acrescentadas.
2. **Ordem:** o passo novo roda depois de toda a cadeia e só se a exclusão do Arquiteto e a da seção tiverem sucesso confirmado (o Arquiteto em `removed`, `failed` vazio e `secao_excluida` verdadeiro, fora de dry-run). Se só os grupos falharem, o arquivo é apagado, porque o Arquiteto e a seção já saíram.
3. **Sem histórico:** a seção é destruída e o arquivo vai junto. Nada é copiado nem arquivado.
4. **Só aquele caminho exato:** o id tem de seguir o padrão `section-...` (letras, números e hífens), o caminho resolvido tem de ficar dentro da pasta `Fabrica-Agentica-estado` e o nome tem de ser exatamente `<id-da-seção>.jsonl`, sem curingas. Link, pasta ou id fora do padrão: recusa, não apaga nada e liga o aviso ao humano.
5. **Se faltar o arquivo (ou a pasta):** registra `não havia arquivo de estado` e segue, sem erro.
6. **Se a exclusão do Arquiteto ou da seção falhar ou for bloqueada, ou em dry-run:** o arquivo NÃO é apagado (fica preservado).
7. **Registro:** o resultado JSON ganha o campo `arquivo_estado` (`executado`, `apagado`, `resultado`, `erro`, `caminho`) e o log `scripts/logs/destruir-secao-api.jsonl` ganha uma linha a mais com `stage` `apagar-arquivo-estado`. Recusa ou falha nesse passo não muda o status nem o exit da exclusão, mas liga `needs_human_notification` com o motivo em `motivos_aviso_humano`. O Bootstrapper conta ao humano o que aconteceu com o arquivo.

## Como foi feito
O passo novo é um acréscimo no fim do script, logo depois de `executar()`: a função `etapa_final_apagar_arquivo_estado` e um invólucro com o mesmo nome `executar`, que chama a cadeia original sem alterá-la e só então avalia o arquivo de estado. A pasta padrão é a constante `PASTA_ESTADO`; os testes a trocam por pasta temporária e nunca tocam a pasta real.

## Testes
`scripts/test_destruir_secao_api.py`: as 43 verificações existentes continuam passando e foram acrescentadas 11, só com pasta temporária: sucesso apaga só o arquivo da seção (e registra no log); falha dos grupos depois da seção ainda apaga; falha do Arquiteto, falha da seção, bloqueio e dry-run preservam; sem arquivo e sem pasta seguem; id inválido, curinga, caminho fora da pasta e caminho que não é arquivo são recusados; recusa liga o aviso sem mudar o status.

## O que mudou
- `scripts/destruir-secao-api.py` (só linhas acrescentadas) e `scripts/test_destruir_secao_api.py` (só linhas acrescentadas).
- Skill `bootstrapper-encerramento` (biblioteca carregável e espelho em `skills/`): um item novo na seção 4 e um na seção 5.
- `markdown/modelos/bootstrapper.md`, `README.md` (seção 5) e `contratos/contrato-destruicao-api-interna.md` (ordem de exclusão): só o passo final acrescentado.
- A descrição do Bootstrapper no app é igual à ficha `bootstrapper.md`; precisa ser atualizada para bater com a ficha nova.
