# Decisão: painel de demandas desligado e Bootstrapper e Arquiteto sem registros

**Data:** 01/12/2026, 20:18 (horário da Bahia)
**Pedido de:** Elienaldo (por voz)
**Executado por:** Mestre de obras
**Revoga:** `2026-12-01-arquivo-estado-por-secao.md`, `2026-12-01-estado-pergunta-respondida.md` e `2026-12-01-encerramento-apaga-arquivo-estado.md`.

## Decisão

1. O painel de demandas fica desligado por completo. O serviço local `painel/servico/servico-painel.ps1`, em `127.0.0.1:8790`, não roda e não sobe sozinho.
2. O Bootstrapper e o Arquiteto não gravam registro de conversa nem de evento. Isso inclui arquivo de estado da seção, respostas do painel, livro-razão, índice de branches, arquivo de log e anotação automática.

## O que mudou

- **Painel:** em 01/12/2026, por volta das 20:20 (Bahia), não havia processo do serviço nem nada escutando na porta 8790. Não há entrada de inicialização que o suba sozinho: pasta Inicializar do usuário e a de todos os usuários, chaves Run e RunOnce do HKCU e do HKLM (inclusive WOW6432Node), tarefas agendadas, atalhos da área de trabalho e do menu Iniciar, serviços do Windows e assinaturas WMI. Os arquivos do painel ficam no repositório só como histórico, marcados como desativados no README. O código não foi apagado. A rotina de webhook do Mestre de obras que avisava o Arquiteto da resposta do painel foi pausada (não apagada); as variáveis de usuário dela continuam, e a rotina não dispara enquanto estiver pausada.
- **Arquiteto:** a §32 (arquivo de estado por seção) foi removida de `arquiteto-regras`. O núcleo agora diz que o Arquiteto não grava registros. O livro-razão e o índice de branches saíram de `arquiteto-operacao-cursor`. A proteção contra lançamento repetido continua, mas sem nada gravado. O ID do agente devolvido no lançamento já fica no próprio histórico da conversa, e o Arquiteto procura nele (`SearchTranscripts`, só leitura) antes de lançar e ao casar a notificação. Ele também confere o `name` do agente (`slug|fase|request_id`) no Cursor, por ID. Em `arquiteto-comunicacao-humana`, a resposta "pelo painel de demandas" repassada por outro bot deixou de valer: o humano responde no chat.
- **Bootstrapper:** os "registre" das skills viraram "informe no relatório ao humano" ou saíram. O passo que apagava o arquivo de estado no encerramento saiu, e o log `scripts/logs/destruir-secao-api.jsonl` não é mais lido nem citado.
- **Scripts:**
  - `destruir-secao-api.py` não grava log em disco: saíram `escrever_log`, `sanitizar_log`, a opção `--log-dir` e o campo `log_path`. Também saiu o passo final que apagava o arquivo de estado (`etapa_final_apagar_arquivo_estado` e o campo `arquivo_estado`). O resultado sai só no JSON do terminal.
  - `criar-secao-feature.py` não grava `scripts/logs/criar-secao-<id>.json` nem `-final.json`. O relatório do companion vai para um arquivo temporário, lido e apagado na hora.
  - Os testes foram ajustados.

## O que NÃO mudou

- A conferência da autorização de encerramento pelo histórico do Arquiteto (trava e do Bootstrapper) continua igual. Ler o histórico não é gravar.
- As travas de destruição continuam iguais: remetente, `ListSections`, dry-run, ponteiro, confirmações exatas, ordem fixa, uma tentativa sem retry e reconciliação por `stage` e `removed` do JSON. Nenhuma delas dependia do log nem do arquivo de estado.
- Os artefatos da própria feature continuam, porque são entregas da feature e não registros de conversa: documento da research com a matriz de objeções e `plan.md`.
- O Supervisor e os outros bots não foram alterados.
- Os dados antigos em `C:\Users\Elienaldo\Projetos\Fabrica-Agentica-estado\` (arquivos de estado e respostas) e os logs antigos em `scripts/logs/`, que ficam fora do Git, ficaram como estavam: nada foi apagado nem movido.
