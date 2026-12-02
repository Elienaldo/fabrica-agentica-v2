# Decisão: pasta da feature fixa, push liberado desde a research e handoff só com caminho

**Data:** 01/12/2026 (horário da Bahia)
**Pedido de:** Elienaldo (por voz, 22:06)
**Executado por:** Mestre de obras
**Complementa:** a seção 14 de `arquiteto-fases`, a seção 12 de `arquiteto-review-merge` e `2026-11-27-pr-so-apos-implementacao.md` (o PR só depois do implement continua valendo).

## Contradição resolvida

A seção 14 de `arquiteto-fases` proibia o git push em research e plan (reforçada na seção 12 de `arquiteto-review-merge`), enquanto a seção 28, item 2, mandava o handoff levar só o caminho do artefato. Sem push, o caminho não existia no remoto para a fase seguinte. A decisão libera o push da branch e mantém a proibição do PR.

## Decisão

1. **Pasta da feature fixa:** `.specs/features/<feature>/`, no repositório do sistema. O esqueleto `.specs/features/` existe vazio na `main` (com `.gitkeep`); a subpasta da feature é criada pela research dentro da branch da feature.
2. **Push da branch da feature liberado desde a research** (nunca na `main`). PR e rascunho de PR continuam proibidos até o implement verificado.
3. **Cada fase abre a partir dessa branch recebendo só o caminho do artefato.** Proibido colar o texto integral de artefato no prompt. Imagens e binários continuam como anexo de arquivo no lançamento.
   - a) **Validação mecânica no handoff:** antes de abrir a fase, o Arquiteto confirma que o arquivo existe no remoto, na branch.
   - b) **Se não existir:** retry automático; o Arquiteto pede a recriação do artefato na pasta padrão da branch e só escala ao Elienaldo se a recriação falhar duas vezes.

## O que mudou

- Skills do Arquiteto (texto novo em staging no box, aplicado por Elienaldo): `arquiteto-fases` (seções 14, 15 e 28), `arquiteto-review-merge` (seção 12), `arquiteto-research` (seção 25, item 7) e `arquiteto-operacao-cursor` (regra de branch).
- Descrição do Arquiteto: item 5 (opera o Cursor) e seção 28, item 2.
- Bloco de restrição do prompt de research e plan: sai "Não execute git push"; entra "Salve os artefatos na pasta `.specs/features/<feature>/` e faça git push só da branch da feature, nunca da `main`", mantendo a proibição de PR e rascunho de PR.
- Verificação ao fim de research e plan: confere que o artefato existe no remoto e que não há PR nem rascunho de PR (o push deixou de ser desvio).
- Docs: `markdown/modelos/fábrica-agêntica-v2.md`, `markdown/modelos/arquiteto.md`, `markdown/fases/fase-research.md`, `fase-plan.md`, `fase-implement.md` e `README.md` (regra 28).
- Os diagramas excalidraw não mostram a proibição de push; não foram alterados. O texto "push cria o PR" do implement continua válido para o push final.
- Os espelhos `skills/<id>.md` só são atualizados depois de Elienaldo aplicar as skills.

## Pontos em aberto (não decididos)

- **Push que abre PR sozinho:** na API do Cursor, a abertura automática de PR é parâmetro do lançamento (`autoCreatePR`), separado do push. Os lançamentos de research e plan não devem pedir PR automático; conferir no lançamento.
- **Código no push do implement:** se a verificação falhar, a regra segue sem push do código da implementação (comportamento anterior mantido).
- **"Falhar duas vezes":** interpretado como duas tentativas de recriação sem o arquivo no remoto.
- **`.gitkeep` do repositório Adega** (e esqueleto `.specs/features/` na `main`): autorização do Elienaldo em 01/12/2026 (voz, 23:12). Não aplicado: em `origin/main` a pasta `.specs/features/` já existe com conteúdo (dezenas de subpastas de feature; 221 arquivos; sem `.gitkeep`). A `main` local estava 60 commits atrás e com alteração local em `abrir-adega.ps1` e `abrir-adegadev.ps1` que conflita com o remoto; não houve pull, commit nem push.
- **V1 não alterado:** `supervisor-review-merge`, `supervisor-research` e `supervisor-fases` citam push, PR e handoff por link, e permanecem como estão.

## Pendência (não aplicada)

**Ponto 4 — nome da branch no lançamento do agente de nuvem (PENDÊNCIA DOCUMENTADA, 01/12/2026).** Sem alterar regra. A API v1 do Cursor não aceita nome de branch customizado no lançamento; a v0 legada tinha `target.branchName`. A ferramenta de agente de nuvem só expõe `starting_ref`, que por padrão é a branch padrão do repositório. Hoje o nome da branch vai por instrução no prompt e nenhuma regra manda passar `starting_ref` com a branch da feature, o que conflita com "cada fase abre a partir da branch". Esta pendência fica só registrada; não muda skill, descrição nem documento de fase.
