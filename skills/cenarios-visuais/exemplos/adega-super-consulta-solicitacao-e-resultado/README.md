# Exemplo 2: Adega, Super consulta (solicitação x resultado da skill)

## Solicitação

Pedido do Elienaldo em 26/11/2026, 20:13 (horário da Bahia), por voz, registrado pelo Arquiteto no handoff do Bootstrapper. No registro original aparece "Dega", que depois foi corrigido para Adega.

> Super consulta no sistema Dega com múltiplos filtros e formas de pesquisa: por nome, por destilaria, por engarrafadora (com ordenação e filtro por engarrafadora), ABV maior que 50%, bourbons da adega e uísques NAS (sem idade declarada). ANTES de propor ou implementar qualquer coisa, pesquisar no próprio sistema Dega as funcionalidades existentes de consulta, agrupamentos, filtros e sugestões adicionais que possam entrar nessa super consulta, além do que o humano citou. Usar a skill de cenários visuais para o humano se sentir dentro da solução projetada antes de qualquer linha de código ou protótipo, validando se é o que ele espera do sistema Dega.

## Resultado da skill

A skill gerou uma página HTML que conta a história em quadros ilustrados, com a mesma pessoa e suas garrafas e laptop. Cada versão foi mostrada ao Elienaldo antes de qualquer código. Os arquivos estão no repositório Elienaldo/Adega, branch `feat/20261126-super-consulta-dega-cenarios-visuais`, pasta `.specs/features/feat-super-consulta-dega-cenarios-visuais/research/cenarios/`.

### Rodada 1: quatro quadros

1. Hoje, a lista longa do Estoque. Imagem: [01-quadro-hoje-lista.jpg](../adega-super-consulta-rodada-1/01-quadro-hoje-lista.jpg)
2. Busca vazia ao procurar pela destilaria, porque a busca atual só olha o nome. Imagem: [02-quadro-hoje-vazio.jpg](../adega-super-consulta-rodada-1/02-quadro-hoje-vazio.jpg)
3. Hipótese: só garrafas, ou garrafa, dose e desejo na mesma fila. Imagem: [03-quadro-hipotese-pilhas.jpg](../adega-super-consulta-rodada-1/03-quadro-hipotese-pilhas.jpg)
4. Garrafas NAS: uma com idade vazia e outra com texto que não é número. Imagem: [05-quadro-lacuna-idade.jpg](../adega-super-consulta-rodada-1/05-quadro-lacuna-idade.jpg)

### Rodada 2: frase livre

A frase "Doses de Springbank" traz só os frascos (commit `71bb6a1` no repositório Adega). Imagem: [06-quadro-frase-doses.jpg](../adega-super-consulta-rodada-1/06-quadro-frase-doses.jpg)

### Rodada 3

Em andamento.

As imagens ficam só no exemplo 1 (`adega-super-consulta-rodada-1`), sem cópia duplicada aqui.
