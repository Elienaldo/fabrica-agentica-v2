<#
  Serviço local do painel de demandas da Fábrica Agêntica V2.
  - Escuta só em http://127.0.0.1:8790/ (loopback). Sem polling de dados: só atende requisições.
  - POST /api/vivo  corpo {aba, estado:'visivel'|'oculta'|'saiu'}  -> 204. Sinal de vida de cada aba do painel.
    Desliga sozinho quando nenhuma aba dá sinal no prazo (ver Test-Desligar), depois da espera inicial.
  - GET /  e  GET /painel-de-demandas.html  -> serve ..\painel-de-demandas.html
  - POST /api/demandas/diff  corpo {hashes:{id:hash}}  -> {changes:[{id,hash,updatedAt,data}], removed:[ids], painelVersao}
  - Fontes: cache de seções do app (sidebar.last-sections, só nomes feat*/fix*) e
    arquivos de estado da regra 32 (<PastaEstado>\<id-da-seção>.jsonl, última linha válida).
  - O hash replica o computeHash do painel (FNV-1a 32 bits sobre o JSON canônico).
  - POST /resposta-cartao  grava a resposta do cartão em <PastaEstado>\respostas\<id-da-seção>\<data-hora>.json
    e tenta avisar o Arquiteto da seção (Send-AvisoArquiteto: ponto único configurável por variável de ambiente).
  Uso: powershell -NoProfile -ExecutionPolicy Bypass -File servico-painel.ps1 [-PastaEstado <pasta>] [-ArquivoSecoes <arquivo>]
#>
param(
  [string]$PastaEstado = (Join-Path $env:USERPROFILE 'Projetos\Fabrica-Agentica-estado'),
  [string]$ArquivoSecoes = '',
  # Desligamento automático: espera inicial após subir, prazo de aba visível (ou que saiu) e de aba oculta.
  [int]$EsperaInicial = 60,
  [int]$Tolerancia = 30,
  [int]$ToleranciaOculta = 90
)

$ErrorActionPreference = 'Stop'
$Prefixo = 'http://127.0.0.1:8790/'
$OrigemPainel = 'http://127.0.0.1:8790'
$ArquivoHtml = Join-Path $PSScriptRoot '..\painel-de-demandas.html'
$PastaCache = Join-Path $env:APPDATA 'Grok Bot\sand-client-persistence'
$Utf8 = New-Object System.Text.UTF8Encoding $false

function Write-Log([string]$msg) {
  Write-Host ('[{0}] {1}' -f (Get-Date -Format 'dd/MM/yyyy HH:mm:ss'), $msg)
}

# ---------- JSON no mesmo formato do JSON.stringify do navegador ----------
function Add-JsonString([System.Text.StringBuilder]$sb, [string]$s) {
  [void]$sb.Append('"')
  $n = $s.Length
  for ($i = 0; $i -lt $n; $i++) {
    $c = $s[$i]
    $k = [int]$c
    if ($k -eq 34) { [void]$sb.Append('\"') }
    elseif ($k -eq 92) { [void]$sb.Append('\\') }
    elseif ($k -eq 8) { [void]$sb.Append('\b') }
    elseif ($k -eq 12) { [void]$sb.Append('\f') }
    elseif ($k -eq 10) { [void]$sb.Append('\n') }
    elseif ($k -eq 13) { [void]$sb.Append('\r') }
    elseif ($k -eq 9) { [void]$sb.Append('\t') }
    elseif ($k -lt 32) { [void]$sb.Append(('\u{0:x4}' -f $k)) }
    elseif ($k -ge 0xD800 -and $k -le 0xDBFF) {
      if (($i + 1) -lt $n -and [int]$s[$i + 1] -ge 0xDC00 -and [int]$s[$i + 1] -le 0xDFFF) {
        [void]$sb.Append($c); [void]$sb.Append($s[$i + 1]); $i++
      } else { [void]$sb.Append(('\u{0:x4}' -f $k)) }
    }
    elseif ($k -ge 0xDC00 -and $k -le 0xDFFF) { [void]$sb.Append(('\u{0:x4}' -f $k)) }
    else { [void]$sb.Append($c) }
  }
  [void]$sb.Append('"')
}

function Add-Json([System.Text.StringBuilder]$sb, $v) {
  if ($null -eq $v) { [void]$sb.Append('null'); return }
  if ($v -is [bool]) { [void]$sb.Append($(if ($v) { 'true' } else { 'false' })); return }
  if ($v -is [string] -or $v -is [char]) { Add-JsonString $sb ([string]$v); return }
  if ($v -is [int] -or $v -is [long] -or $v -is [int16] -or $v -is [byte] -or $v -is [uint32] -or $v -is [uint64]) {
    [void]$sb.Append(([string]$v)); return
  }
  if ($v -is [double] -or $v -is [decimal] -or $v -is [single]) {
    [void]$sb.Append(([double]$v).ToString('R', [Globalization.CultureInfo]::InvariantCulture)); return
  }
  if ($v -is [System.Collections.IDictionary]) {
    [void]$sb.Append('{')
    $first = $true
    foreach ($key in $v.Keys) {
      if (-not $first) { [void]$sb.Append(',') }
      $first = $false
      Add-JsonString $sb ([string]$key)
      [void]$sb.Append(':')
      Add-Json $sb $v[$key]
    }
    [void]$sb.Append('}')
    return
  }
  if ($v -is [System.Collections.IEnumerable]) {
    [void]$sb.Append('[')
    $first = $true
    foreach ($x in $v) {
      if (-not $first) { [void]$sb.Append(',') }
      $first = $false
      Add-Json $sb $x
    }
    [void]$sb.Append(']')
    return
  }
  if ($v -is [psobject]) {
    [void]$sb.Append('{')
    $first = $true
    foreach ($p in $v.PSObject.Properties) {
      if (-not $first) { [void]$sb.Append(',') }
      $first = $false
      Add-JsonString $sb $p.Name
      [void]$sb.Append(':')
      Add-Json $sb $p.Value
    }
    [void]$sb.Append('}')
    return
  }
  Add-JsonString $sb ([string]$v)
}

function ConvertTo-JsonJs($v) {
  $sb = New-Object System.Text.StringBuilder
  Add-Json $sb $v
  return $sb.ToString()
}

# ---------- computeHash do painel (mesmos campos, mesma ordem, FNV-1a 32 bits) ----------
function Get-HashPainel($d) {
  $deps = $d.dependsOn
  if ($null -eq $deps) { $deps = @() }
  $cart = $d.cartoes
  if ($null -eq $cart) { $cart = @() }
  $canon = [ordered]@{
    id = $d.id
    sys = $(if ($d.sys) { $d.sys } else { '' })
    t = $d.t; p = $d.p; st = $d.st; stage = $d.stage; phase = $d.phase
    name = $d.name; sub = $d.sub; when = $d.when; waitMin = $d.waitMin; sum = $d.sum
    msgs = $d.msgs
    dec = $(if ($d.dec) { $d.dec } else { $null })
    hold = [bool]$d.hold
    choice = $(if ($d.choice) { $d.choice } else { '' })
    dependsOn = $deps
    cartoes = $cart
  }
  $s = ConvertTo-JsonJs $canon
  [uint64]$h = 2166136261
  $mod = [uint64]4294967296
  $mul = [uint64]16777619
  foreach ($ch in $s.ToCharArray()) {
    $h = $h -bxor [uint64][int]$ch
    $h = ($h * $mul) % $mod
  }
  return ('{0:x8}' -f $h)
}

# ---------- Fonte (a): cache de seções do app ----------
function ConvertFrom-Base32Nome([string]$nome) {
  $alfa = 'abcdefghijklmnopqrstuvwxyz234567'
  $bits = 0; $val = 0
  $out = New-Object System.Collections.Generic.List[byte]
  foreach ($c in $nome.ToCharArray()) {
    $i = $alfa.IndexOf($c)
    if ($i -lt 0) { return $null }
    $val = ($val -shl 5) -bor $i
    $bits += 5
    if ($bits -ge 8) {
      $bits -= 8
      $out.Add([byte](($val -shr $bits) -band 255))
    }
    $val = $val -band ((1 -shl $bits) - 1)
  }
  return [System.Text.Encoding]::UTF8.GetString($out.ToArray())
}

function Find-ArquivoSecoes {
  if ($ArquivoSecoes) {
    if (Test-Path -LiteralPath $ArquivoSecoes -PathType Leaf) { return $ArquivoSecoes }
    return $null
  }
  if (-not (Test-Path -LiteralPath $PastaCache -PathType Container)) { return $null }
  $achados = @()
  foreach ($f in Get-ChildItem -LiteralPath $PastaCache -File -Filter '*.blob') {
    $chave = ConvertFrom-Base32Nome ([IO.Path]::GetFileNameWithoutExtension($f.Name))
    if ($chave -and $chave.EndsWith('.sidebar.last-sections')) { $achados += $f }
  }
  if (-not $achados.Count) { return $null }
  return ($achados | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
}

function Read-TextoCompartilhado([string]$caminho) {
  $fs = [IO.File]::Open($caminho, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete)
  try {
    $sr = New-Object IO.StreamReader($fs, $Utf8, $true)
    try { return $sr.ReadToEnd() } finally { $sr.Dispose() }
  } finally { $fs.Dispose() }
}

function Get-SecoesFeatFix {
  $arq = Find-ArquivoSecoes
  if (-not $arq) {
    throw (New-Object System.IO.FileNotFoundException('Cache de seções do app não encontrado (sidebar.last-sections em ' + $PastaCache + '). Abra o app Grok Bot no PC para ele gravar o cache.'))
  }
  $json = Read-TextoCompartilhado $arq | ConvertFrom-Json
  $lista = $null
  if ($json.value -and $json.value.sections) { $lista = $json.value.sections }
  elseif ($json.sections) { $lista = $json.sections }
  if ($null -eq $lista) { throw (New-Object System.IO.InvalidDataException('Cache de seções em formato inesperado (sem value.sections): ' + $arq)) }
  $secoes = @()
  foreach ($s in @($lista)) {
    if ($s -and $s.name -and ([string]$s.name) -match '^(feat|fix)') {
      $agentes = @()
      if ($null -ne $s.agentIds) { $agentes = @($s.agentIds | ForEach-Object { [string]$_ }) }
      $secoes += [pscustomobject]@{ secao = [string]$s.id; nome = [string]$s.name; agentes = $agentes }
    }
  }
  return ,$secoes
}

# ---------- Fonte (b): arquivo de estado da regra 32 ----------
function Read-UltimaLinhaValida([string]$caminho) {
  $texto = Read-TextoCompartilhado $caminho
  $linhas = $texto -split "`r?`n"
  for ($i = $linhas.Length - 1; $i -ge 0; $i--) {
    $l = $linhas[$i].Trim()
    if (-not $l) { continue }
    try {
      $o = $l | ConvertFrom-Json
      if ($o -is [psobject] -and -not ($o -is [array]) -and $o.PSObject.Properties['fase']) {
        return [pscustomobject]@{ linha = $o; numero = $i + 1 }
      }
    } catch { }
  }
  return $null
}

# Todas as linhas válidas, na ordem do arquivo (só acrescenta, regra 32).
function Read-LinhasValidas([string]$caminho) {
  $texto = Read-TextoCompartilhado $caminho
  $linhas = $texto -split "`r?`n"
  $r = New-Object System.Collections.Generic.List[object]
  for ($i = 0; $i -lt $linhas.Length; $i++) {
    $l = $linhas[$i].Trim()
    if (-not $l) { continue }
    try {
      $o = $l | ConvertFrom-Json
      if ($o -is [psobject] -and -not ($o -is [array]) -and $o.PSObject.Properties['fase']) {
        $r.Add([pscustomobject]@{ linha = $o; numero = $i + 1 })
      }
    } catch { }
  }
  return ,$r
}

$Fases = [ordered]@{
  pesquisa = @('Pesquisa', 0); planejamento = @('Planejamento', 1); implementacao = @('Implementação', 2)
  revisao = @('Revisão', 3); testes = @('Testes', 4); concluida = @('Concluída', 4)
}
$Eventos = @{
  'fase-mudou' = 'Fase mudou'; 'pergunta-aberta' = 'Pergunta aberta'
  'pergunta-respondida' = 'Pergunta respondida'; 'prioridade-definida' = 'Prioridade definida'
}
$SemEstado = 'sem estado registrado ainda'

# Sistema sem estado: derivado do nome no padrão feat|fix-<sistema>-...; sem padrão, vazio
# (o painel mostra "sistema não identificado").
function Get-SistemaPorNome([string]$nome) {
  if ($nome -match '^(?:feat|fix)-([A-Za-z0-9]+)-.') { return $Matches[1] }
  return ''
}

function Get-TipoPorNome([string]$nome) {
  if ($nome -match '^fix') { return 'fix' }
  return 'feature'
}

function Get-QuandoBahia($em) {
  if ($null -eq $em -or [string]$em -eq '') { return $null }
  try {
    if ($em -is [datetime]) { $dto = [DateTimeOffset]$em }
    else { $dto = [DateTimeOffset]::Parse([string]$em, [Globalization.CultureInfo]::InvariantCulture) }
    $bahia = $dto.ToOffset([TimeSpan]::FromHours(-3))
    return [pscustomobject]@{
      texto = $bahia.ToString('dd/MM/yyyy HH:mm', [Globalization.CultureInfo]::InvariantCulture)
      ms = $dto.ToUnixTimeMilliseconds()
    }
  } catch { return $null }
}

# ---------- Linha do tempo da seção ----------
# Só a conversa, com o que está gravado: a pergunta de cada linha pergunta-aberta vira fala do
# Arquiteto ('a', texto exato) e cada resposta enviada pelo painel (respostas\<seção>\*.json,
# sem TESTE-) vira uma mensagem sua ('u').
# Cada item é [quem, texto, chave]; a chave estável deixa o painel mesclar sem duplicar.
# A linha que abriu o cartão ainda aberto não vira registro: o cartão entra nessa posição (decAt).
function Get-RespostasSecao([string]$secao) {
  $r = New-Object System.Collections.Generic.List[object]
  $pasta = Join-Path (Join-Path $PastaEstado 'respostas') $secao
  if (-not (Test-Path -LiteralPath $pasta -PathType Container)) { return ,$r }
  foreach ($f in @(Get-ChildItem -LiteralPath $pasta -Filter '*.json' -File | Sort-Object Name)) {
    if ($f.Name -like 'TESTE-*') { continue }
    try {
      $o = (Read-TextoCompartilhado $f.FullName) | ConvertFrom-Json
      if ($o.teste -eq $true) { continue }
      $q = Get-QuandoBahia $o.recebidoEm
      $partes = @()
      $k = 0
      foreach ($p in @($o.perguntas)) {
        $k++
        if ($p.pulada -eq $true) { $txt = '(pulada)' }
        else {
          $itens = @(); if ($null -ne $p.opcoes) { $itens = @($p.opcoes | ForEach-Object { [string]$_ }) }
          if ($p.textoLivre) { $itens += 'texto livre: ' + [string]$p.textoLivre }
          $txt = $(if ($itens.Count) { $itens -join '; ' } else { '(sem resposta)' })
        }
        $partes += ([string]$k + ') ' + [string]$p.pergunta + ' → ' + $txt)
      }
      $r.Add([pscustomobject]@{
        ms = $(if ($q) { $q.ms } else { $null })
        texto = 'Resposta enviada pelo painel' + $(if ($q) { ' em ' + $q.texto } else { '' }) + ': ' + ($partes -join ' | ')
        chave = 'resposta:' + $secao + ':' + $f.BaseName
        cartaoId = $(if ($o.cartaoId -is [string]) { [string]$o.cartaoId } else { '' })
        perguntas = @(@($o.perguntas) | ForEach-Object { [string]$_.pergunta })
        resumo = $(if ($o.resumo) { [string]$o.resumo } else { '' })
      })
    } catch { }
  }
  return ,$r
}

function New-DecPergunta([string]$pergunta, $opcoes) {
  $b = 'Responda aqui: a resposta é gravada e o Arquiteto é avisado.'
  $op = @(); if ($null -ne $opcoes) { $op = @($opcoes | ForEach-Object { [string]$_ }) }
  if ($op.Count -eq 2) { return [ordered]@{ kind = 'yesno'; q = $pergunta; b = $b; yes = $op[0]; no = $op[1] } }
  # 0, 1 ou 3+ opções: cartão de etapas (opções marcáveis + campo livre + Concluir e enviar)
  return [ordered]@{ kind = 'multi'; q = $pergunta; b = $b; steps = @([ordered]@{ prompt = $pergunta; options = $op }) }
}

# Cartões da seção, em ordem. Cada linha com aguardando=true e pergunta abre um cartão
# (cartaoId = seção:seq:linha), a menos que já haja um cartão aberto com a mesma pergunta.
# O cartão só fecha com resposta do humano: (1) arquivo em respostas\ ligado pelo cartaoId
# gravado ou, sem ele, pelo texto exato das perguntas; (2) linha pergunta-respondida do estado
# que aponte a pergunta (campo pergunta) ou, sem pergunta, quando só um cartão está aberto.
# Pergunta nova não fecha a anterior; aguardando=false sem pergunta-respondida também não.
function Get-LinhaDoTempo($sec, $linhas) {
  $itens = New-Object System.Collections.Generic.List[object]
  $msAnt = [int64]0
  for ($i = 0; $i -lt $linhas.Count; $i++) {
    $q = Get-QuandoBahia $linhas[$i].linha.em
    if ($q) { $msAnt = [int64]$q.ms }
    $itens.Add([pscustomobject]@{ ms = $msAnt; ord = $i; tipo = 'linha'; e = $linhas[$i].linha; numero = $linhas[$i].numero })
  }
  $j = 0
  foreach ($rp in (Get-RespostasSecao $sec.secao)) {
    $j++
    $itens.Add([pscustomobject]@{ ms = $(if ($null -ne $rp.ms) { [int64]$rp.ms } else { [int64]::MaxValue }); ord = 100000 + $j; tipo = 'resposta'; rp = $rp })
  }
  $ord = @($itens | Sort-Object -Property @{ Expression = { $_.ms } }, @{ Expression = { $_.ord } })
  $msgs = New-Object System.Collections.Generic.List[object]
  $cartoes = New-Object System.Collections.Generic.List[object]
  $respostas = New-Object System.Collections.Generic.List[object]
  $faseDe = @{}
  foreach ($it in $ord) {
    if ($it.tipo -eq 'resposta') {
      $rp = $it.rp
      $respostas.Add([ordered]@{ chave = $rp.chave; cartaoId = $rp.cartaoId; perguntas = $rp.perguntas; resumo = $rp.resumo })
      $msgs.Add([object[]]@('u', $rp.texto, $rp.chave))
      $alvo = $null
      if ($rp.cartaoId) { $alvo = @($cartoes | Where-Object { $_.cartaoId -eq $rp.cartaoId }) | Select-Object -First 1 }
      else {
        $chave = ($rp.perguntas -join "`n")
        $alvo = @($cartoes | Where-Object { -not $_.respondido -and ((@($_.dec.steps | ForEach-Object { [string]$_.prompt }) -join "`n") -eq $chave -or [string]$_.dec.q -eq $chave) }) | Select-Object -First 1
      }
      if ($alvo -and -not $alvo.respondido) { $alvo.respondido = $true; $alvo.resposta = $rp.resumo; $alvo.fonte = 'painel' }
      continue
    }
    $e = $it.e
    $pq = $(if ($null -ne $e.pergunta) { [string]$e.pergunta } else { '' })
    # O fluxo só avança com resposta humana: linha posterior com aguardando=false, evento
    # fase-mudou ou fase diferente da que o cartão tinha fecha os cartões abertos antes dela.
    foreach ($c in @($cartoes | Where-Object { -not $_.respondido })) {
      if ($e.aguardando -ne $true -or [string]$e.evento -eq 'fase-mudou' -or [string]$e.fase -ne $faseDe[$c.cartaoId]) {
        $c.respondido = $true; $c.fonte = 'avanco'
      }
    }
    if ([string]$e.evento -eq 'pergunta-respondida') {
      $abertos = @($cartoes | Where-Object { -not $_.respondido })
      if ($pq) { $abertos = @($abertos | Where-Object { [string]$_.dec.q -eq $pq }) }
      if ($abertos.Count -eq 1) { $abertos[0].respondido = $true; $abertos[0].fonte = 'estado' }
      continue
    }
    if ($e.aguardando -eq $true -and $pq) {
      $ja = @($cartoes | Where-Object { -not $_.respondido -and [string]$_.dec.q -eq $pq }).Count
      if (-not $ja) {
        $cartoes.Add([ordered]@{
          cartaoId = $sec.secao + ':' + [string]$e.seq + ':' + $it.numero
          dec = (New-DecPergunta $pq $e.opcoes); at = $msgs.Count; respondido = $false; resposta = $null; fonte = $null
        })
        $faseDe[$sec.secao + ':' + [string]$e.seq + ':' + $it.numero] = [string]$e.fase
      }
    }
  }
  $aberto = @($cartoes | Where-Object { -not $_.respondido }) | Select-Object -Last 1
  return [pscustomobject]@{
    msgs = $msgs; cartoes = $cartoes; respostas = $respostas
    decAt = $(if ($aberto) { $aberto.at } else { $null })
    cartaoId = $(if ($aberto) { $aberto.cartaoId } else { $null })
    dec = $(if ($aberto) { $aberto.dec } else { $null })
  }
}

function New-DadoSecao($sec, [string]$id) {
  $caminho = Join-Path $PastaEstado ($sec.secao + '.jsonl')
  $tipoNome = Get-TipoPorNome $sec.nome
  $estado = $null
  $motivoSem = ''
  if (Test-Path -LiteralPath $caminho -PathType Leaf) {
    $estado = Read-UltimaLinhaValida $caminho
    if (-not $estado) { $motivoSem = ' (arquivo existe, mas sem linha válida)' }
  }
  if (-not $estado) {
    $tlv = Get-LinhaDoTempo $sec (New-Object System.Collections.Generic.List[object])
    $d = [ordered]@{
      id = $id; sys = (Get-SistemaPorNome $sec.nome); t = $tipoNome; p = $null; st = 'run'; stage = -1
      phase = $SemEstado; name = $sec.nome; sub = $SemEstado + $motivoSem; when = ''
      waitMin = 0; sum = 'Sem estado registrado ainda: o Arquiteto grava o arquivo de estado (regra 32) quando muda a fase ou abre uma pergunta.'
      msgs = $tlv.msgs; respostas = $tlv.respostas; temEstado = (Test-Path -LiteralPath $caminho -PathType Leaf); dec = $null; hold = $false; choice = ''; dependsOn = @(); secao = $sec.secao; feat = $sec.nome
      src = 'Fonte: seção ' + $sec.secao + ' no cache do app; arquivo de estado ausente em ' + $caminho + $motivoSem + '.'
    }
    return [pscustomobject]@{ data = $d; updatedAt = $null }
  }
  $e = $estado.linha
  $tl = Get-LinhaDoTempo $sec (Read-LinhasValidas $caminho)
  $faseChave = [string]$e.fase
  $faseInfo = $Fases[$faseChave]
  if ($faseInfo) { $faseLabel = $faseInfo[0]; $stage = $faseInfo[1] } else { $faseLabel = $faseChave; $stage = -1 }
  # Aguarda enquanto houver cartão sem resposta do humano (ver Get-LinhaDoTempo).
  $aguardando = ($null -ne $tl.dec)
  $pergunta = $(if ($aguardando) { [string]$tl.dec.q } else { '' })
  $p = $null
  if ($e.prioridade -and ([string]$e.prioridade) -match '^P(\d+)$') { $p = [int]$Matches[1] }
  $quando = Get-QuandoBahia $e.em
  $whenTxt = $(if ($quando) { $quando.texto } else { '' })
  $tipo = $(if ($e.tipo) { [string]$e.tipo } else { $tipoNome })
  $st = 'run'
  if ($aguardando) { $st = 'wait' } elseif ($faseChave -eq 'concluida') { $st = 'done' }
  $eventoTxt = $Eventos[[string]$e.evento]
  if (-not $eventoTxt) { $eventoTxt = [string]$e.evento }
  $sub = $(if ($aguardando -and $pergunta) { $pergunta } else { $eventoTxt + ' · ' + $faseLabel })
  $sum = 'Fase ' + $faseLabel + ' · último evento: ' + $eventoTxt + $(if ($whenTxt) { ' em ' + $whenTxt + ' (Bahia)' } else { '' })
  if ($null -ne $p) {
    $sum += ' · prioridade P' + $p
    if ($e.prioridadeDefinidaPor) { $sum += ' (' + [string]$e.prioridadeDefinidaPor + ')' }
    if ($e.prioridadeMotivo) { $sum += ': ' + [string]$e.prioridadeMotivo }
  }
  if ($aguardando) { $sum += ' · aguarda sua resposta' }
  $dec = $tl.dec
  $src = 'Fonte: ' + $caminho + ' (linha ' + $estado.numero + ', seq ' + [string]$e.seq + ') · seção ' + $sec.secao
  if ($e.autor) { $src += ' · autor ' + [string]$e.autor }
  $d = [ordered]@{
    id = $id
    sys = $(if ($e.sistema) { [string]$e.sistema } else { Get-SistemaPorNome $sec.nome })
    t = $tipo; p = $p; st = $st; stage = $stage; phase = $faseLabel
    name = $(if ($e.titulo) { [string]$e.titulo } else { $sec.nome })
    sub = $sub; when = $whenTxt; waitMin = 0; sum = $sum
    msgs = $tl.msgs; dec = $dec; hold = $false; choice = ''; dependsOn = @(); secao = $sec.secao; feat = $sec.nome; aguardando = $aguardando; cartaoId = $tl.cartaoId
    cartoes = $tl.cartoes; respostas = $tl.respostas; temEstado = $true
    src = $src
  }
  if ($dec -and $null -ne $tl.decAt) { $d['decAt'] = $tl.decAt }
  return [pscustomobject]@{ data = $d; updatedAt = $(if ($quando) { $quando.ms } else { $null }) }
}

function Get-Snapshot {
  $secoes = Get-SecoesFeatFix
  $vistos = @{}
  $itens = [ordered]@{}
  foreach ($sec in $secoes) {
    $id = $sec.nome
    if ($vistos.ContainsKey($id)) { $id = $sec.nome + '#' + $sec.secao }
    $vistos[$id] = $true
    try {
      $r = New-DadoSecao $sec $id
    } catch {
      $r = [pscustomobject]@{ updatedAt = $null; data = [ordered]@{
        id = $id; sys = (Get-SistemaPorNome $sec.nome); t = (Get-TipoPorNome $sec.nome); p = $null; st = 'run'; stage = -1
        phase = 'erro ao ler estado'; name = $sec.nome; sub = 'erro ao ler o arquivo de estado'; when = ''
        waitMin = 0; sum = 'Erro ao ler o arquivo de estado: ' + $_.Exception.Message
        msgs = @(); dec = $null; hold = $false; choice = ''; dependsOn = @(); secao = $sec.secao; feat = $sec.nome
        src = 'Fonte: seção ' + $sec.secao } }
    }
    $itens[$id] = [ordered]@{ id = $id; hash = (Get-HashPainel $r.data); updatedAt = $r.updatedAt; data = $r.data }
  }
  return $itens
}

# Versão do painel no disco (linha const PAINEL_VERSAO = '...'); a aba compara com a dela
# e avisa para recarregar quando estiver com o HTML antigo. Sem a linha, vazio.
function Get-VersaoPainel {
  try {
    $t = [IO.File]::ReadAllText($ArquivoHtml, $Utf8)
    $m = [regex]::Match($t, "const PAINEL_VERSAO = '([^']+)'")
    if ($m.Success) { return $m.Groups[1].Value }
  } catch { }
  return ''
}

# ---------- HTTP ----------
function Set-Cors($req, $res) {
  $origem = $req.Headers['Origin']
  if ($origem -eq 'null' -or $origem -eq $OrigemPainel) {
    $res.AddHeader('Access-Control-Allow-Origin', $origem)
    $res.AddHeader('Vary', 'Origin')
    $res.AddHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
    $res.AddHeader('Access-Control-Allow-Headers', 'Content-Type')
    $res.AddHeader('Access-Control-Allow-Private-Network', 'true')
  }
}

function Send-Bytes($res, [int]$status, [string]$tipo, [byte[]]$bytes) {
  $res.StatusCode = $status
  $res.ContentType = $tipo
  $res.AddHeader('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0')
  $res.AddHeader('Pragma', 'no-cache')
  $res.AddHeader('Expires', '0')
  $res.ContentLength64 = $bytes.Length
  $res.OutputStream.Write($bytes, 0, $bytes.Length)
  $res.OutputStream.Close()
}

function Send-Json($res, [int]$status, $obj) {
  Send-Bytes $res $status 'application/json; charset=utf-8' ($Utf8.GetBytes((ConvertTo-JsonJs $obj)))
}

function Invoke-Diff($req, $res) {
  $corpo = ''
  $sr = New-Object IO.StreamReader($req.InputStream, $Utf8)
  try { $corpo = $sr.ReadToEnd() } finally { $sr.Dispose() }
  $hashes = @{}
  try {
    $j = $corpo | ConvertFrom-Json
    if ($null -eq $j -or $j -is [array]) { throw 'corpo' }
    if ($null -ne $j.hashes) {
      foreach ($p in $j.hashes.PSObject.Properties) { $hashes[[string]$p.Name] = [string]$p.Value }
    }
  } catch {
    Send-Json $res 400 ([ordered]@{ erro = 'Corpo inválido: esperado JSON {"hashes":{"<id>":"<hash>"}}.' })
    return
  }
  try {
    $snap = Get-Snapshot
  } catch {
    $msg = $_.Exception.Message
    Write-Log ('ERRO fonte: ' + $msg)
    Send-Json $res 503 ([ordered]@{ erro = $msg })
    return
  }
  $changes = New-Object System.Collections.ArrayList
  foreach ($id in $snap.Keys) {
    $it = $snap[$id]
    if (-not $hashes.ContainsKey($id) -or $hashes[$id] -ne $it.hash) { [void]$changes.Add($it) }
  }
  $removed = New-Object System.Collections.ArrayList
  foreach ($id in $hashes.Keys) {
    if (-not $snap.Contains($id)) { [void]$removed.Add($id) }
  }
  Write-Log ('diff: {0} seções, {1} mudaram, {2} removidas' -f $snap.Count, $changes.Count, $removed.Count)
  Send-Json $res 200 ([ordered]@{ changes = $changes; removed = $removed; painelVersao = (Get-VersaoPainel) })
}

# ---------- Resposta do cartão: gravar e avisar o Arquiteto ----------
$UrlWebhookPadrao = '^https://api2\.cursor\.sh/automations/webhook/[A-Za-z0-9_-]+$'

function Get-VariavelAmbiente([string]$nome) {
  $v = [Environment]::GetEnvironmentVariable($nome, 'Process')
  if (-not $v) { $v = [Environment]::GetEnvironmentVariable($nome, 'User') }
  return $v
}

# Ponto único do aviso ao Arquiteto: webhook da rotina do Mestre de obras, que repassa por mensagem
# entre agentes só ao arquitetoId do corpo. Configuração: FABRICA_V2_ARQUITETO_<8 primeiros do id>_WEBHOOK_URL
# e _WEBHOOK_KEY (segredo de assinatura), nas variáveis de usuário ou do processo.
# Assinatura estilo Stripe: X-Painel-Signature: t=<unix s>,v1=<hex HMAC-SHA256("<t>.<corpo exato>", segredo)>.
# Uma tentativa, timeout 8 s, sem retry e sem redirecionamento. 2xx = aceito pelo webhook,
# o que não prova que o Arquiteto leu.
function Send-AvisoArquiteto($registro) {
  $aviso = [ordered]@{ status = 'not_configured'; http_status = $null; delivery_confirmed = $false; attempt_count = 0; variaveis = $null; erro = $null }
  $arq = [string]$registro.arquitetoId
  if (-not $arq) { $aviso.status = 'arquiteto_nao_identificado'; return $aviso }
  $pref = 'FABRICA_V2_ARQUITETO_' + $arq.Substring(0, [Math]::Min(8, $arq.Length)).ToUpperInvariant()
  $nomeUrl = $pref + '_WEBHOOK_URL'; $nomeKey = $pref + '_WEBHOOK_KEY'
  $aviso.variaveis = $nomeUrl + ' / ' + $nomeKey
  $url = Get-VariavelAmbiente $nomeUrl
  $key = Get-VariavelAmbiente $nomeKey
  if (-not $url -or -not $key) { return $aviso }
  if ($url -notmatch $UrlWebhookPadrao -or $key -match "[`r`n]") { $aviso.status = 'invalid_configuration'; return $aviso }
  $payload = [ordered]@{
    secao = [ordered]@{ id = $registro.secao; nome = $registro.demanda }
    arquitetoId = $arq; demanda = $registro.demanda; perguntas = $registro.perguntas
    resumo = $registro.resumo; timestamp = $registro.timestamp; arquivo = $registro.arquivo; teste = $registro.teste
  }
  $aviso.attempt_count = 1
  try {
    $corpo = ConvertTo-JsonJs $payload
    $t = [string][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $hmac = New-Object System.Security.Cryptography.HMACSHA256 -ArgumentList (,[byte[]]$Utf8.GetBytes($key))
    try { $mac = $hmac.ComputeHash($Utf8.GetBytes($t + '.' + $corpo)) } finally { $hmac.Dispose() }
    $assinatura = 't=' + $t + ',v1=' + (($mac | ForEach-Object { $_.ToString('x2') }) -join '')
    $req = [Net.HttpWebRequest]::Create($url)
    $req.Method = 'POST'; $req.ContentType = 'application/json'; $req.AllowAutoRedirect = $false
    $req.Timeout = 8000; $req.ReadWriteTimeout = 8000
    $req.Headers['X-Painel-Signature'] = $assinatura
    $bytes = $Utf8.GetBytes($corpo)
    $req.ContentLength = $bytes.Length
    $st = $req.GetRequestStream(); try { $st.Write($bytes, 0, $bytes.Length) } finally { $st.Dispose() }
    try {
      $r = $req.GetResponse(); $code = [int]$r.StatusCode; $r.Close()
    } catch [Net.WebException] {
      if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode; $_.Exception.Response.Close() } else { throw }
    }
    $aviso.http_status = $code
    $aviso.status = $(if ($code -ge 200 -and $code -lt 300) { 'webhook_aceito' } else { 'http_rejected' })
  } catch {
    $aviso.status = 'send_failed'
    $aviso.erro = ($_.Exception.Message).Replace($url, '[redigido]').Replace($key, '[redigido]')
  }
  return $aviso
}

function Test-Texto($v, [int]$max) { return ($v -is [string]) -and $v.Length -le $max }

function Invoke-RespostaCartao($req, $res) {
  if ($req.ContentLength64 -gt 262144) { Send-Json $res 413 ([ordered]@{ ok = $false; erro = 'Corpo grande demais (máx. 256 KB).' }); return }
  $sr = New-Object IO.StreamReader($req.InputStream, $Utf8)
  try { $corpo = $sr.ReadToEnd() } finally { $sr.Dispose() }
  $j = $null
  try { $j = $corpo | ConvertFrom-Json } catch { }
  if ($null -eq $j -or $j -is [array] -or -not (@($j.PSObject.Properties).Count)) {
    Send-Json $res 400 ([ordered]@{ ok = $false; erro = 'Corpo inválido: esperado JSON {secao, demanda, perguntas, resumo, timestamp}.' }); return
  }
  $erros = New-Object System.Collections.ArrayList
  $demanda = $(if ($j.demanda) { $j.demanda } else { $j.id })
  $secaoPedida = $j.secao
  if (-not $demanda -and -not $secaoPedida) { [void]$erros.Add('informe secao ou demanda (id)') }
  if ($null -ne $demanda -and -not (Test-Texto $demanda 200)) { [void]$erros.Add('demanda deve ser texto (até 200)') }
  if ($null -ne $secaoPedida -and $secaoPedida -ne '' -and -not (($secaoPedida -is [string]) -and $secaoPedida -match '^[A-Za-z0-9_-]{1,100}$')) { [void]$erros.Add('secao inválida') }
  if (-not (Test-Texto $j.resumo 20000) -or -not $j.resumo.Trim()) { [void]$erros.Add('resumo obrigatório (texto)') }
  $ts = $null
  if (-not ($j.timestamp -is [string])) { [void]$erros.Add('timestamp obrigatório (ISO 8601)') }
  else { try { $ts = [DateTimeOffset]::Parse($j.timestamp, [Globalization.CultureInfo]::InvariantCulture) } catch { [void]$erros.Add('timestamp inválido') } }
  if ($null -ne $j.teste -and -not ($j.teste -is [bool])) { [void]$erros.Add('teste deve ser true ou false') }
  $cartaoId = $null
  if ($null -ne $j.cartaoId -and $j.cartaoId -ne '') {
    if (($j.cartaoId -is [string]) -and $j.cartaoId -match '^[A-Za-z0-9_:.-]{1,200}$') { $cartaoId = $j.cartaoId } else { [void]$erros.Add('cartaoId inválido') }
  }
  $perguntas = New-Object System.Collections.ArrayList
  if (-not ($j.perguntas -is [array]) -or $j.perguntas.Count -lt 1 -or $j.perguntas.Count -gt 50) { [void]$erros.Add('perguntas: lista com 1 a 50 itens') }
  else {
    $n = 0
    foreach ($p in $j.perguntas) {
      $n++
      if ($null -eq $p -or $p -is [array] -or -not ($p -is [psobject])) { [void]$erros.Add("perguntas[$n] inválida"); continue }
      if (-not (Test-Texto $p.pergunta 5000) -or -not $p.pergunta.Trim()) { [void]$erros.Add("perguntas[$n].pergunta obrigatória"); continue }
      $ops = @()
      if ($null -ne $p.opcoes) {
        if (-not ($p.opcoes -is [array])) { [void]$erros.Add("perguntas[$n].opcoes deve ser lista"); continue }
        $ruim = @($p.opcoes | Where-Object { -not (Test-Texto $_ 2000) }).Count
        if ($ruim) { [void]$erros.Add("perguntas[$n].opcoes só aceita textos"); continue }
        $ops = @($p.opcoes | ForEach-Object { [string]$_ })
      }
      $livre = ''
      if ($null -ne $p.textoLivre) { if (-not (Test-Texto $p.textoLivre 10000)) { [void]$erros.Add("perguntas[$n].textoLivre deve ser texto"); continue }; $livre = $p.textoLivre }
      $pulada = $false
      if ($null -ne $p.pulada) { if (-not ($p.pulada -is [bool])) { [void]$erros.Add("perguntas[$n].pulada deve ser true ou false"); continue }; $pulada = $p.pulada }
      [void]$perguntas.Add([ordered]@{ pergunta = $p.pergunta; opcoes = $ops; textoLivre = $livre; pulada = $pulada })
    }
  }
  if ($erros.Count) { Send-Json $res 400 ([ordered]@{ ok = $false; erro = 'Resposta inválida: ' + ($erros -join '; ') }); return }
  try { $secoes = Get-SecoesFeatFix } catch {
    Send-Json $res 503 ([ordered]@{ ok = $false; erro = $_.Exception.Message }); return
  }
  $sec = $null
  if ($secaoPedida) { $sec = @($secoes | Where-Object { $_.secao -eq $secaoPedida }) | Select-Object -First 1 }
  elseif ($demanda) { $sec = @($secoes | Where-Object { $_.nome -eq $demanda }) | Select-Object -First 1 }
  if (-not $sec) {
    Send-Json $res 404 ([ordered]@{ ok = $false; erro = 'Seção feat/fix não encontrada no cache do app: ' + $(if ($secaoPedida) { $secaoPedida } else { $demanda }) }); return
  }
  if ($sec.secao -notmatch '^[A-Za-z0-9_-]{1,100}$') { Send-Json $res 500 ([ordered]@{ ok = $false; erro = 'Id de seção com caracteres inesperados.' }); return }
  $arquiteto = $(if (@($sec.agentes).Count -eq 1) { $sec.agentes[0] } else { $null })
  $agora = [DateTimeOffset]::Now.ToOffset([TimeSpan]::FromHours(-3))
  $teste = ($j.teste -eq $true)
  $pasta = Join-Path (Join-Path $PastaEstado 'respostas') $sec.secao
  $nomeArq = $(if ($teste) { 'TESTE-' } else { '' }) + $agora.ToString('yyyyMMdd-HHmmss-fff', [Globalization.CultureInfo]::InvariantCulture) + '.json'
  $arquivo = Join-Path $pasta $nomeArq
  $registro = [ordered]@{
    v = 1; teste = $teste; secao = $sec.secao; demanda = $sec.nome; arquitetoId = $arquiteto
    agentesDaSecao = @($sec.agentes); timestamp = $j.timestamp
    recebidoEm = $agora.ToString("yyyy-MM-dd'T'HH:mm:ss.fffzzz", [Globalization.CultureInfo]::InvariantCulture)
    resumo = $j.resumo; cartaoId = $cartaoId; perguntas = $perguntas; arquivo = $arquivo; aviso = $null
  }
  try {
    if (-not (Test-Path -LiteralPath $pasta)) { New-Item -ItemType Directory -Force -Path $pasta | Out-Null }
    if (Test-Path -LiteralPath $arquivo) { throw 'arquivo já existe: ' + $arquivo }
    [IO.File]::WriteAllText($arquivo, (ConvertTo-JsonJs $registro), $Utf8)
  } catch {
    Send-Json $res 500 ([ordered]@{ ok = $false; erro = 'Falha ao gravar a resposta: ' + $_.Exception.Message }); return
  }
  $aviso = Send-AvisoArquiteto $registro
  $registro.aviso = $aviso
  try { [IO.File]::WriteAllText($arquivo, (ConvertTo-JsonJs $registro), $Utf8) } catch { Write-Log ('ERRO ao anotar o aviso no arquivo: ' + $_.Exception.Message) }
  $avisado = ($aviso.status -eq 'webhook_aceito')
  Write-Log ('resposta-cartao: ' + $sec.nome + ' -> ' + $arquivo + ' (aviso ' + $aviso.status + ')')
  Send-Json $res 200 ([ordered]@{ ok = $true; arquivo = $arquivo; avisado = $avisado; aviso = $aviso; arquitetoId = $arquiteto })
}

# ---------- Sinal de vida das abas e desligamento automático ----------
# Cada aba manda POST /api/vivo a cada 10 s (e na troca de visibilidade) e, ao sair (pagehide),
# um sendBeacon com estado 'saiu'. O prazo de cada aba conta do último sinal: 30 s se visível ou
# se saiu (uma recarga manda sinal novo antes disso), 90 s se oculta, porque o navegador pode
# segurar timers de aba em segundo plano em ~1 por minuto. Sem nenhuma aba no prazo, depois da
# espera inicial, e sem pedido nos últimos 30 s, o serviço encerra. Os pedidos são atendidos um
# por vez neste laço, então nunca desliga no meio de um POST /resposta-cartao.
$Abas = @{}
$Inicio = Get-Date
$UltimoPedido = Get-Date

function Invoke-Vivo($req, $res) {
  $corpo = ''
  $sr = New-Object IO.StreamReader($req.InputStream, $Utf8)
  try { $corpo = $sr.ReadToEnd() } finally { $sr.Dispose() }
  $o = $null
  try { $o = $corpo | ConvertFrom-Json } catch { }
  $aba = $(if ($o -and $o.aba) { [string]$o.aba } else { '' })
  $estado = $(if ($o -and $o.estado) { [string]$o.estado } else { 'visivel' })
  if ($aba -notmatch '^[A-Za-z0-9-]{1,64}$' -or $estado -notin @('visivel', 'oculta', 'saiu')) {
    Send-Json $res 400 ([ordered]@{ ok = $false; erro = 'Corpo esperado: {aba, estado: visivel|oculta|saiu}.' })
    return
  }
  $Abas[$aba] = [pscustomobject]@{ visto = (Get-Date); estado = $estado }
  $res.StatusCode = 204
  $res.OutputStream.Close()
}

function Test-Desligar {
  $agora = Get-Date
  if (($agora - $Inicio).TotalSeconds -lt $EsperaInicial) { return $false }
  if (($agora - $UltimoPedido).TotalSeconds -lt $Tolerancia) { return $false }
  foreach ($k in @($Abas.Keys)) {
    $a = $Abas[$k]
    $prazo = $(if ($a.estado -eq 'oculta') { $ToleranciaOculta } else { $Tolerancia })
    if (($agora - $a.visto).TotalSeconds -lt $prazo) { return $false }
    $Abas.Remove($k)
  }
  return $true
}

function Invoke-Requisicao($ctx) {
  $req = $ctx.Request
  $res = $ctx.Response
  $caminho = $req.Url.AbsolutePath
  if ($caminho -ne '/api/vivo') { Write-Log ($req.HttpMethod + ' ' + $caminho) }
  Set-Cors $req $res
  if ($req.HttpMethod -eq 'OPTIONS') {
    $res.StatusCode = 204
    $res.OutputStream.Close()
    return
  }
  if ($req.HttpMethod -eq 'GET' -and ($caminho -eq '/' -or $caminho -eq '/painel-de-demandas.html')) {
    if (-not (Test-Path -LiteralPath $ArquivoHtml -PathType Leaf)) {
      Send-Bytes $res 500 'text/plain; charset=utf-8' ($Utf8.GetBytes('Painel não encontrado: ' + $ArquivoHtml))
      return
    }
    Send-Bytes $res 200 'text/html; charset=utf-8' ([IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $ArquivoHtml).Path))
    return
  }
  if ($caminho -eq '/resposta-cartao') {
    if ($req.HttpMethod -ne 'POST') {
      $res.AddHeader('Allow', 'POST, OPTIONS')
      Send-Json $res 405 ([ordered]@{ ok = $false; erro = 'Use POST.' })
      return
    }
    Invoke-RespostaCartao $req $res
    return
  }
  if ($caminho -eq '/api/vivo') {
    if ($req.HttpMethod -ne 'POST') {
      $res.AddHeader('Allow', 'POST, OPTIONS')
      Send-Json $res 405 ([ordered]@{ erro = 'Use POST.' })
      return
    }
    Invoke-Vivo $req $res
    return
  }
  if ($caminho -eq '/api/demandas/diff') {
    if ($req.HttpMethod -ne 'POST') {
      $res.AddHeader('Allow', 'POST, OPTIONS')
      Send-Json $res 405 ([ordered]@{ erro = 'Use POST.' })
      return
    }
    Invoke-Diff $req $res
    return
  }
  Send-Json $res 404 ([ordered]@{ erro = 'Rota não encontrada: ' + $caminho })
}

# ---------- Início ----------
$ocupada = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() |
  Where-Object { $_.Port -eq 8790 }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($Prefixo)
try {
  $listener.Start()
} catch {
  if ($ocupada) {
    Write-Host 'ERRO: a porta 8790 já está em uso (talvez o serviço do painel já esteja rodando). Feche o outro processo e tente de novo.' -ForegroundColor Red
  } else {
    Write-Host ('ERRO: não consegui abrir ' + $Prefixo + ': ' + $_.Exception.Message) -ForegroundColor Red
  }
  exit 1
}
Write-Log ('Serviço do painel no ar em ' + $Prefixo + ' (Ctrl+C para parar)')
Write-Log ('Pasta de estado: ' + $PastaEstado)
Write-Log ('Desliga sozinho: espera inicial {0} s; sem sinal de aba há {1} s ({2} s se oculta)' -f $EsperaInicial, $Tolerancia, $ToleranciaOculta)
$Inicio = Get-Date
$UltimoPedido = Get-Date
try {
  $desligar = $false
  while ($listener.IsListening -and -not $desligar) {
    $tarefa = $listener.GetContextAsync()
    # Espera com prazo: entre um pedido e outro confere se ainda há aba viva.
    while (-not $tarefa.AsyncWaitHandle.WaitOne(1000)) {
      if (Test-Desligar) { $desligar = $true; break }
    }
    if ($desligar) { Write-Log 'Nenhuma aba do painel aberta: desligando sozinho.'; break }
    if (-not $listener.IsListening) { break }
    try {
      $ctx = $tarefa.GetAwaiter().GetResult()
    } catch {
      Write-Log ('ERRO ao aceitar conexão: ' + $_.Exception.Message)
      continue
    }
    try {
      Invoke-Requisicao $ctx
      $UltimoPedido = Get-Date
    } catch {
      Write-Log ('ERRO na requisição: ' + $_.Exception.Message)
      try { Send-Json $ctx.Response 500 ([ordered]@{ erro = $_.Exception.Message }) } catch { try { $ctx.Response.Abort() } catch { } }
    }
  }
} finally {
  try { $listener.Stop(); $listener.Close() } catch { }
  Write-Log 'Serviço parado.'
}
