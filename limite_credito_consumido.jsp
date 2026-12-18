<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%
  // CODUSU do usuário logado (mesma técnica do gestaofrota.jsp)
  String codUsuLogado = "0";
  Object usuarioLogado = session.getAttribute("usuarioLogado");
  if (usuarioLogado != null) {
    try {
      java.lang.reflect.Method getUserIdMethod = usuarioLogado.getClass().getMethod("getUserID");
      Object userId = getUserIdMethod.invoke(usuarioLogado);
      if (userId != null) codUsuLogado = String.valueOf(userId);
    } catch (Exception e) { codUsuLogado = "0"; }
  }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<title>Limite de crédito consumido</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<snk:load/>
<style>
  :root{
    --verde:#0a9a6b; --verde-esc:#067a55; --borda:#e1e6ea; --fundo:#f4f6f8;
    --txt:#1f2d3a; --cinza:#6b7a88; --vermelho:#c0392b; --ambar:#d98e04; --azul:#2563a8;
  }
  *{box-sizing:border-box}
  body{margin:0;font-family:Segoe UI,Arial,sans-serif;font-size:13px;color:var(--txt);background:var(--fundo)}
  .wrap{padding:14px 18px}
  h1{font-size:18px;margin:0 0 2px}
  .sub{color:var(--cinza);margin-bottom:12px}
  .card{background:#fff;border:1px solid var(--borda);border-radius:8px;padding:12px 14px;margin-bottom:12px}
  .filtros{display:flex;flex-wrap:wrap;gap:12px;align-items:flex-end}
  .filtros label{display:block;font-size:11px;color:var(--cinza);margin-bottom:3px}
  input,select,textarea{font:inherit;padding:6px 8px;border:1px solid var(--borda);border-radius:5px;background:#fff;color:var(--txt)}
  input[readonly],textarea[readonly],select:disabled{background:#f1f3f5}
  button{font:inherit;cursor:pointer;border:0;border-radius:5px;padding:7px 14px}
  .btn{background:var(--verde);color:#fff}
  .btn:hover{background:var(--verde-esc)}
  .btn.sec{background:#e9edf0;color:var(--txt)}
  .btn.mini{padding:4px 10px;font-size:12px}
  .btn:disabled{opacity:.5;cursor:not-allowed}
  .btn.aguarda{opacity:.5;cursor:not-allowed}
  .btn.dir{background:var(--azul)}.btn.dir:hover{background:#1c4d85}
  .btn.lib{background:#b45309}.btn.lib:hover{background:#92400e}
  .btnclip{background:#eef6f3;color:var(--verde-esc);border:1px solid #cfe6dd;padding:5px 9px}
  .btnclip:hover{background:var(--verde);color:#fff}
  .kpis{display:flex;gap:12px;flex-wrap:wrap}
  .kpi{flex:1;min-width:170px;background:#fff;border:1px solid var(--borda);border-left:4px solid var(--verde);border-radius:8px;padding:10px 14px}
  .kpi small{display:block;color:var(--cinza);text-transform:uppercase;font-size:10px;letter-spacing:.5px}
  .kpi b{font-size:20px}
  table{width:100%;border-collapse:collapse}
  th{background:#eef2f4;text-align:left;padding:8px;font-size:11px;text-transform:uppercase;color:var(--cinza);position:sticky;top:0}
  td{padding:8px;border-top:1px solid var(--borda);vertical-align:middle}
  tr:hover td{background:#fafcfb}
  tr.clk{cursor:pointer}
  .num{text-align:right;white-space:nowrap}
  .tag{display:inline-block;padding:2px 8px;border-radius:10px;font-size:11px;background:#e8f6f0;color:var(--verde-esc);white-space:nowrap}
  .tag.warn{background:#fdf1dc;color:var(--ambar)}
  .tag.dir{background:#e6eefb;color:var(--azul)}
  .tag.ok{background:#e0f5ec;color:#067a55}.tag.no{background:#fde8e8;color:var(--vermelho)}.tag.inf{background:#e6eefb;color:var(--azul)}
  .vazio{padding:28px;text-align:center;color:var(--cinza)}
  .scroll{max-height:62vh;overflow:auto}
  .aviso{background:#fdf1dc;border:1px solid #f1d9a6;color:#8a5a00;border-radius:8px;padding:8px 12px;margin-bottom:12px;display:none}
  a.lnk{color:var(--azul);font-weight:600;text-decoration:underline;cursor:pointer}
  .peq{font-size:11px;color:var(--cinza)}
  /* abas principais */
  .tabs{display:flex;gap:4px;border-bottom:2px solid var(--borda);margin-bottom:14px}
  .tabbtn{background:none;border:0;border-radius:6px 6px 0 0;padding:10px 18px;font-weight:600;color:var(--cinza);border-bottom:3px solid transparent;margin-bottom:-2px}
  .tabbtn:hover{color:var(--txt)}
  .tabbtn.act{color:var(--verde-esc);border-bottom-color:var(--verde);background:#fff}
  .tab{display:none}.tab.act{display:block}
  /* modal */
  .ov{position:fixed;inset:0;background:rgba(15,25,35,.5);display:none;align-items:flex-start;justify-content:center;overflow:auto;padding:24px;z-index:50}
  .modal{background:#fff;border-radius:10px;width:min(1180px,100%);box-shadow:0 10px 40px rgba(0,0,0,.3)}
  .mh{padding:14px 18px;border-bottom:1px solid var(--borda);display:flex;justify-content:space-between;align-items:center;gap:10px}
  .mh h2{margin:0;font-size:16px}
  .mb{padding:16px 18px}
  .mf{padding:12px 18px;border-top:1px solid var(--borda);display:flex;gap:10px;justify-content:flex-end;align-items:center}
  .resumo{display:flex;flex-wrap:wrap;gap:8px 22px;background:#f4f9f7;border:1px solid #d3ebe2;border-radius:8px;padding:10px 14px;margin-bottom:14px}
  .resumo div small{display:block;color:var(--cinza);font-size:10px;text-transform:uppercase}
  .sec{font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--verde-esc);margin:14px 0 8px;padding-bottom:4px;border-bottom:1px solid var(--borda)}
  .sec:first-child{margin-top:0}
  .grid{display:grid;grid-template-columns:repeat(12,1fr);gap:10px 12px}
  .grid .c2{grid-column:span 2}.grid .c3{grid-column:span 3}.grid .c4{grid-column:span 4}.grid .c5{grid-column:span 5}.grid .c6{grid-column:span 6}.grid .c8{grid-column:span 8}.grid .c12{grid-column:span 12}
  .grid label{display:block;font-size:11px;color:var(--cinza);margin-bottom:3px}
  .grid input,.grid select,.grid textarea{width:100%}
  .nomeaux{font-size:11px;color:var(--verde-esc);margin-top:2px;min-height:14px}
  .msg{font-size:12px;margin-right:auto}
  /* conversa da solicitacao (AD_CADANALISEMSG) */
  .conv{background:#f7f9fa;border:1px solid var(--borda);border-radius:8px;padding:10px;max-height:320px;overflow:auto;display:flex;flex-direction:column;gap:8px}
  .bal{max-width:86%;padding:8px 12px;border-radius:12px;border:1px solid var(--borda);background:#fff}
  .bal.v{align-self:flex-start;border-top-left-radius:2px}
  .bal.f{align-self:flex-end;background:#e8f6f0;border-color:#cdeadf;border-top-right-radius:2px}
  .bal-h{font-size:11px;color:var(--cinza);margin-bottom:3px;display:flex;gap:8px;flex-wrap:wrap;align-items:center}
  .bal-h b{color:var(--txt)}
  .bal-t{white-space:pre-wrap;word-break:break-word}
  .conv-vazio{color:var(--cinza);font-size:12px;text-align:center;padding:6px}
  .msg.ok{color:var(--verde-esc)}.msg.err{color:var(--vermelho)}
  .toast{position:fixed;right:18px;bottom:18px;background:#1f2d3a;color:#fff;padding:10px 16px;border-radius:6px;display:none;z-index:300;max-width:460px}
  /* abas do modal + anexos */
  .abas{display:flex;gap:2px;border-bottom:1px solid var(--borda);margin:0 0 14px}
  .aba{background:none;border:0;border-bottom:3px solid transparent;border-radius:0;padding:8px 16px;color:var(--cinza);font-weight:600}
  .aba:hover{color:var(--txt)}
  .aba.act{color:var(--verde-esc);border-bottom-color:var(--verde)}
  .aba .cnt{display:inline-block;min-width:18px;padding:0 6px;margin-left:5px;border-radius:9px;background:#e9edf0;color:var(--cinza);font-size:11px;text-align:center}
  .pane{display:none}.pane.act{display:block}
  /* aba Pagamentos */
  .pg-bar{display:flex;flex-wrap:wrap;gap:10px;align-items:flex-end;margin-bottom:10px}
  .pg-bar label{display:block;font-size:11px;color:var(--cinza);margin-bottom:3px}
  .pg-kpis{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:8px;margin-bottom:10px}
  .pg-kpi{background:#fff;border:1px solid var(--borda);border-left:4px solid var(--verde);border-radius:6px;padding:7px 10px}
  .pg-kpi small{display:block;color:var(--cinza);text-transform:uppercase;font-size:10px;letter-spacing:.4px}
  .pg-kpi b{font-size:16px}
  .pg-kpi.ruim{border-left-color:#c0392b}.pg-kpi.med{border-left-color:#e6a100}
  .pg-wrap{border:1px solid var(--borda);border-radius:6px;max-height:320px;overflow:auto}
  .pg-wrap table{width:100%;border-collapse:collapse;font-size:12px}
  .pg-wrap th{position:sticky;top:0;background:#f1f4f6;text-align:left;padding:6px 8px;font-size:11px;color:var(--cinza);white-space:nowrap}
  .pg-wrap td{padding:5px 8px;border-top:1px solid var(--borda);white-space:nowrap}
  .pg-wrap td.n,.pg-wrap th.n{text-align:right}
  .pg-tag{display:inline-block;padding:1px 8px;border-radius:9px;font-size:11px;font-weight:600}
  .pg-ok{background:#e0f4ea;color:#1b7a4b}.pg-dia{background:#e3eefb;color:#1f5fa8}.pg-atr{background:#fde8e6;color:#b03a2e}.pg-ab{background:#fff1d6;color:#9a6700}.pg-fut{background:#eceff1;color:#546e7a}
  .anx-up{display:flex;flex-wrap:wrap;gap:10px;align-items:flex-end;background:#f4f9f7;border:1px solid #d3ebe2;border-radius:8px;padding:10px 14px;margin-bottom:12px}
  .anx-up label{display:block;font-size:11px;color:var(--cinza);margin-bottom:3px}
  .anx-lista{border:1px solid var(--borda);border-radius:6px;max-height:300px;overflow:auto}
  .anx-row{display:flex;align-items:center;gap:10px;padding:9px 12px;border-bottom:1px solid var(--borda)}
  .anx-row:last-child{border-bottom:0}
  .anx-row .nm{font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
  .anx-row .mt{color:var(--cinza);font-size:11px;margin-top:2px}
  .gal{display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:12px}
  .thumb{border:1px solid var(--borda);border-radius:8px;overflow:hidden;background:#fff;display:flex;flex-direction:column}
  .thumb .im{height:140px;background:#f1f3f5;display:flex;align-items:center;justify-content:center;cursor:zoom-in;color:var(--cinza);font-size:12px;text-align:center;padding:6px}
  .thumb .im img{max-width:100%;max-height:100%;object-fit:contain}
  .thumb .im.doc{cursor:pointer;font-size:38px}
  .thumb .cap{padding:7px 9px;font-size:11px;border-top:1px solid var(--borda)}
  .thumb .cap b{display:block;font-size:12px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
  .lb{position:fixed;inset:0;background:rgba(0,0,0,.85);display:none;flex-direction:column;align-items:center;justify-content:center;z-index:120;padding:20px}
  .lb img{max-width:96vw;max-height:84vh;object-fit:contain;background:#fff;border-radius:4px}
  .lb .lbbar{margin-top:12px;display:flex;gap:10px;align-items:center;color:#fff}
  .sug{position:absolute;left:0;right:0;top:100%;z-index:60;background:#fff;border:1px solid var(--borda);border-radius:6px;box-shadow:0 8px 24px rgba(0,0,0,.18);display:none;max-height:300px;overflow:auto}
  .sug-i{padding:8px 12px;cursor:pointer;border-bottom:1px solid var(--borda)}
  .sug-i:last-child{border-bottom:0}
  .sug-i:hover{background:#eef6f3}
  .sug-i small{color:var(--cinza);margin-left:8px}
  .anx-in{display:flex;flex-wrap:wrap;align-items:center;gap:6px 10px;padding:6px 8px;margin-top:6px;border:1px dashed var(--borda);border-radius:6px;font-size:12px}
  .aviso-hist{background:#fdf1dc;border:1px solid #f1d9a6;color:#8a5a00;border-radius:6px;padding:6px 10px;margin:4px 0 6px;font-size:12px}
  .anx-tt{font-size:14px;font-weight:700;overflow:hidden;text-overflow:ellipsis}
  details.anx-det{margin-top:8px}
  details.anx-det>summary{cursor:pointer;font-weight:600;color:var(--azul);padding:4px 0}
  .grp{padding:6px 12px;background:#eef2f4;font-size:11px;font-weight:700;text-transform:uppercase;color:var(--cinza)}
  .grp-g{grid-column:1/-1;font-size:11px;font-weight:700;text-transform:uppercase;color:var(--cinza);border-bottom:1px solid var(--borda);padding-bottom:3px;margin-top:6px}
  .seg{background:#e9edf0;color:var(--txt);border-radius:18px;padding:7px 16px;font-weight:600;margin-right:6px}
  .seg.act{background:var(--verde);color:#fff}
  .seg .cnt{display:inline-block;min-width:18px;padding:0 6px;margin-left:6px;border-radius:9px;background:rgba(255,255,255,.7);color:var(--txt);font-size:11px;text-align:center}
  /* confirmação */
  .cf{position:fixed;inset:0;background:rgba(15,25,35,.55);display:none;align-items:center;justify-content:center;z-index:200;padding:20px}
  .cfbox{background:#fff;border-radius:12px;width:min(460px,100%);box-shadow:0 14px 48px rgba(0,0,0,.35);overflow:hidden;animation:cfin .15s ease-out}
  @keyframes cfin{from{transform:translateY(8px);opacity:0}to{transform:none;opacity:1}}
  .cfh{display:flex;align-items:center;gap:12px;padding:18px 20px 6px}
  .cfic{width:38px;height:38px;border-radius:50%;background:#e6eefb;color:var(--azul);display:flex;align-items:center;justify-content:center;font-size:20px;flex:none}
  .cft{font-size:16px;font-weight:700}
  .cfb{padding:6px 20px 18px 70px;color:var(--cinza);line-height:1.5}
  .cfb b{color:var(--txt)}
  .cfb label{display:block;font-size:11px;color:var(--cinza);margin:10px 0 3px}
  .cfb input,.cfb textarea{width:100%;color:var(--txt)}
  .cfb .linfo{display:flex;flex-wrap:wrap;gap:4px 18px;margin-bottom:4px}
  .cff{display:flex;justify-content:flex-end;gap:10px;padding:12px 20px;background:#f7f9fa;border-top:1px solid var(--borda)}
  /* linha do tempo / ficha */
  .tl{display:flex;flex-direction:column;gap:10px}
  .tl-item{border:1px solid var(--borda);border-left:4px solid var(--verde);border-radius:8px;padding:10px 12px;background:#fff}
  .tl-item.x{border-left-color:var(--azul);padding:8px 12px}
  .tl-item.hl{box-shadow:0 0 0 2px #f59e0b}
  .tl-head{display:flex;flex-wrap:wrap;gap:6px 10px;align-items:center}
  .tl-info{display:flex;flex-wrap:wrap;gap:4px 18px;margin-top:6px;font-size:12px;color:var(--cinza)}
  .tl-info b{color:var(--txt)}
  .tl-seta{text-align:center;color:var(--verde-esc);font-weight:700;font-size:16px;line-height:1;margin:-4px 0}
  .tl-seta small{font-size:10px;font-weight:400;color:var(--cinza);margin-left:6px}
  .tl-sep{text-align:center;color:var(--cinza);font-size:11px;border-top:1px dashed var(--borda);padding-top:4px;margin:2px 0}
  .tl-item.sol{border-left-color:#7c3aed}
  .tl-item.msg-v{border-left-color:var(--azul)}
  .tl-par{margin-top:6px;white-space:pre-wrap;background:#f7f9fa;border-radius:6px;padding:8px 10px;font-size:12px}
  .ficha{display:grid;grid-template-columns:minmax(280px,1fr) 1.7fr;gap:16px}
  .dl{display:grid;grid-template-columns:120px 1fr;gap:6px 10px;font-size:12px}
  .dl dt{color:var(--cinza)}.dl dd{margin:0;word-break:break-word}
  .res-busca{margin-top:10px;max-height:260px;overflow:auto;border:1px solid var(--borda);border-radius:6px}
  @media(max-width:900px){.ficha{grid-template-columns:1fr}}
  @media(max-width:700px){.grid .c2,.grid .c3,.grid .c4,.grid .c5,.grid .c6,.grid .c8{grid-column:span 12}}
  @media print{
    body *{visibility:hidden}
    #ovDet,#ovDet *{visibility:visible}
    #ovDet{position:absolute;inset:0;background:#fff;padding:0;overflow:visible}
    #ovDet .modal{box-shadow:none;width:100%}
    .noprint{display:none !important}
  }
</style>
</head>
<body>
<div class="wrap">
  <h1>Limite de crédito consumido</h1>
  <div class="sub">PJs que mais compram nos últimos 2 meses: limite, valor utilizado (financeiro em aberto + pedidos), saldo e periodicidade. Abra a análise de qualquer parceiro e, se preciso, envie para a diretoria.</div>

  <div class="tabs">
    <button class="tabbtn act" id="tbLim" onclick="irAba('Lim')">Limite consumido</button>
    <button class="tabbtn" id="tbPend" style="display:none" onclick="irAba('Pend')">Análises pendentes</button>
    <button class="tabbtn" id="tbNova" onclick="irAba('Nova')">Nova análise</button>   <!-- so o financeiro ve a aba (a diretoria a oculta na init) -->
    <button class="tabbtn" id="tbFs" onclick="irAba('Fs')">Solicitações do financeiro (pendentes)</button>
    <button class="tabbtn" id="tbHist" onclick="irAba('Hist')">Histórico de análise</button>
  </div>

  <!-- ===================== LIMITE CONSUMIDO ===================== -->
  <div class="tab act" id="tLim">
    <div class="card">
      <div class="filtros">
        <div><label>Situação</label><select id="limFiltro"><option value="p50">Consumido a partir de 50%</option><option value="crit">Críticos (a partir de 80%)</option><option value="est">Estourados (100% ou mais)</option><option value="sem">Sem limite</option><option value="">Todos</option></select></div>
        <div><label>Ordenar por</label><select id="limOrd"><option value="pct">% consumido</option><option value="usado">Valor utilizado</option><option value="compra">Compras (2 meses)</option><option value="saldo">Saldo disponível (menor primeiro)</option></select></div>
        <div style="flex:1;min-width:200px"><label>Busca (parceiro, grupo, CNPJ)</label><input type="text" id="limBusca" style="width:100%" placeholder="Digite para filtrar"></div>
        <div><button class="btn" id="btnLimAtualizar">Atualizar</button></div>
      </div>
    </div>
    <div class="aviso" id="avisoLim"></div>
    <div class="kpis" style="margin-bottom:12px">
      <div class="kpi"><small>Parceiros / grupos analisados</small><b id="lkQtd">-</b></div>
      <div class="kpi" style="border-left-color:#d98e04"><small>Críticos (80% ou mais)</small><b id="lkCrit">-</b></div>
      <div class="kpi" style="border-left-color:#c0392b"><small>Estourados (100% ou mais)</small><b id="lkEst">-</b></div>
      <div class="kpi" style="border-left-color:#2563a8"><small>Sem limite com compras</small><b id="lkSem">-</b></div>
    </div>
    <div class="peq" style="margin-bottom:6px" id="limNota">Carregando...</div>
    <div class="card" style="padding:0">
      <div class="scroll">
        <table>
          <thead><tr>
            <th>Parceiro / Grupo</th><th>Grupo de empresa</th><th>Bloqueado</th><th class="num">Limite de crédito</th><th class="num">Valor utilizado</th><th style="min-width:150px">% consumido</th><th class="num">Saldo disponível</th>
            <th class="num">Compras (2 meses)</th><th>Periodicidade</th><th>Última análise</th><th></th>
          </tr></thead>
          <tbody id="limBody"><tr><td colspan="11" class="vazio">Carregando...</td></tr></tbody>
        </table>
      </div>
    </div>
  </div>

  <!-- ===================== SOLICITAÇÕES DO FINANCEIRO (PENDENTES) ===================== -->
  <div class="tab" id="tFs">
    <div class="aviso" id="avisoFs" style="display:block;background:#e6eefb;border-color:#c9d9f3;color:#1c4d85">Por esta tela só é possível <b>abrir</b> a solicitação. Ela deve ser continuada pela <b>Lista de Tarefas</b> do Flow.
      <button class="btn dir mini" style="margin-left:10px" onclick="limAbrirFlow()">Ir para a Lista de Tarefas</button></div>
    <div class="kpis" style="margin-bottom:12px">
      <div class="kpi" style="border-left-color:#2563a8"><small>Abertas no Flow</small><b id="lfAb">-</b></div>
      <div class="kpi" style="border-left-color:#d98e04"><small>Análises salvas que faltam enviar à diretoria</small><b id="lfPend">-</b></div>
    </div>
    <div class="card" style="padding:0">
      <div class="scroll">
        <table>
          <thead><tr>
            <th>Situação</th><th>Nro. solicitação (Flow)</th><th>Data</th><th>Solicitante</th><th>Parceiro</th><th>Observação</th><th class="num">Limite atual</th><th></th>
          </tr></thead>
          <tbody id="lfBody"><tr><td colspan="8" class="vazio">Carregando...</td></tr></tbody>
        </table>
      </div>
    </div>
    <div class="peq" style="margin-top:6px">Análises salvas na aba Nova análise (ou pelo botão Analisar) sem enviar à diretoria ficam aqui como pendência por 30 dias, até serem enviadas.</div>
  </div>

  <!-- ===================== ANÁLISES PENDENTES ===================== -->
  <div class="tab" id="tPend">
    <div style="margin-bottom:10px">
      <button class="seg act" id="sgEv" onclick="irVisao('EV')">Eventos<span class="cnt" id="cntEv">0</span></button>
      <button class="seg" id="sgSol" onclick="irVisao('SOL')">Solicitações dos vendedores<span class="cnt" id="cntSol">0</span></button>
      <button class="seg" id="sgFin" onclick="irVisao('FIN')">Solicitações do financeiro<span class="cnt" id="cntFin">0</span></button>
    </div>
    <div class="card">
      <div class="filtros">
        <div id="fDtWrap" style="display:flex;gap:12px">
          <div><label>Solicitação - data inicial</label><input type="date" id="dtIni"></div>
          <div><label>Solicitação - data final</label><input type="date" id="dtFim"></div>
        </div>
        <div id="fEventoWrap"><label>Evento</label><select id="fEvento"><option value="">Todos</option></select></div>
        <div id="fStatusWrap"><label>Status</label><select id="fStatus"><option value="">Todos</option><option value="ana">Pendente análise</option><option value="dir">Pendente diretoria</option></select></div>
        <div id="fTipoWrap" style="display:none"><label>Tipo de serviço</label><select id="fTipo"><option value="">Todos</option><option value="1">Cadastro</option><option value="2">Análise de crédito</option><option value="3">Cadastro e análise de crédito</option><option value="4">Inclusão ao grupo de parceiro</option><option value="5">Reanálise de cadastro</option></select></div>
        <div style="flex:1;min-width:200px"><label>Busca (parceiro, vendedor/solicitante, nro. nota)</label><input type="text" id="fBusca" style="width:100%" placeholder="Digite para filtrar"></div>
        <div><button class="btn" id="btnAtualizar">Atualizar</button></div>
      </div>
    </div>

    <div id="pvEv">
      <div class="aviso" id="avisoHist"></div>
      <div class="kpis" style="margin-bottom:12px">
        <div class="kpi"><small>Solicitações pendentes</small><b id="kQtd">-</b></div>
        <div class="kpi"><small>Parceiros distintos</small><b id="kParc">-</b></div>
        <div class="kpi"><small>Valor solicitado total</small><b id="kVlr">-</b></div>
      </div>
      <div class="card" style="padding:0">
        <div class="scroll">
          <table>
            <thead><tr>
              <th>Status</th><th>Nro. solicitação</th><th>Solicitação</th><th>Evento</th><th>Nro. Único Nota</th><th>Parceiro</th><th>Vendedor</th>
              <th class="num">Valor solicitado</th><th class="num">Limite atual</th><th>Última análise</th><th></th>
            </tr></thead>
            <tbody id="tbody"><tr><td colspan="11" class="vazio">Carregando...</td></tr></tbody>
          </table>
        </div>
      </div>
    </div>

    <div id="pvSol" style="display:none">
      <div class="aviso" id="avisoSol"></div>
      <div class="kpis" style="margin-bottom:12px">
        <div class="kpi"><small>Solicitações em aberto</small><b id="sQtd">-</b></div>
        <div class="kpi"><small>Cadastros novos (sem parceiro)</small><b id="sNovos">-</b></div>
        <div class="kpi"><small>Com status Pendente</small><b id="sPend">-</b></div>
        <div class="kpi" style="border-left-color:#2563a8"><small>Respondidas pelo vendedor</small><b id="sResp">-</b></div>
      </div>
      <div class="peq" style="margin-bottom:6px">As solicitações abertas aparecem independentemente do período. Ao finalizar, saem desta lista (continuam no histórico do vendedor).</div>
      <div class="card" style="padding:0">
        <div class="scroll">
          <table>
            <thead><tr>
              <th>Tipo</th><th>Status</th><th>Nro. solicitação</th><th>Solicitação</th><th>Solicitante</th><th>Parceiro</th><th id="thObsSol">Observação do vendedor</th><th class="num">Limite atual</th><th></th>
            </tr></thead>
            <tbody id="sBody"><tr><td colspan="9" class="vazio">Carregando...</td></tr></tbody>
          </table>
        </div>
      </div>
    </div>
  </div>

  <!-- ===================== NOVA ANÁLISE ===================== -->
  <div class="tab" id="tNova">
    <div class="card">
      <div class="filtros">
        <div style="flex:1;min-width:260px;position:relative"><label>Parceiro - código, nome ou CNPJ/CPF</label><input type="text" id="nBusca" style="width:100%" placeholder="Comece a digitar o código, nome ou CNPJ/CPF" autocomplete="off"><div class="sug" id="nSug"></div></div>
        <div><button class="btn" id="btnNBuscar">Buscar parceiro</button></div>
      </div>
      <div id="nResultados"></div>
    </div>
    <div id="nAnalise" style="display:none">
      <div class="card">
        <div class="resumo" id="nResumo"></div>
        <div id="nForm"></div>
        <div style="display:flex;gap:10px;justify-content:flex-end;align-items:center;margin-top:14px">
          <span class="msg" id="nMsg"></span>
          <button class="btn" id="btnNSalvar">Salvar análise</button>
          <button class="btn dir" id="btnNSalvarEnv">Salvar e enviar diretoria</button>
        </div>
      </div>
      <div class="card"><div class="sec">Anexos</div><div id="nUp"></div><div class="anx-lista" id="axL_n"></div><div class="gal" id="axG_n" style="margin-top:12px"></div></div>
      <div class="card"><div class="sec">Análises anteriores deste parceiro</div><div id="nTL"></div></div>
    </div>
  </div>

  <!-- ===================== HISTÓRICO ===================== -->
  <div class="tab" id="tHist">
    <div class="card">
      <div class="filtros">
        <div style="flex:1;min-width:240px;position:relative"><label>Parceiro - código, nome ou CNPJ/CPF</label><input type="text" id="hBusca" style="width:100%" placeholder="Comece a digitar o código, nome ou CNPJ/CPF" autocomplete="off"><div class="sug" id="hSug"></div></div>
        <div><label>Data inicial</label><input type="date" id="hIni"></div>
        <div><label>Data final</label><input type="date" id="hFim"></div>
        <div><label>Etapa</label><select id="hEtapa"><option value="">Todas</option><option value="1">Financeiro</option><option value="2">Diretoria</option><option value="3">Liberação</option></select></div>
        <div><label>Ação</label><select id="hAcao"><option value="">Todas</option><option value="1">Salvou cadastro</option><option value="2">Enviou à diretoria</option><option value="3">Devolveu ao financeiro</option><option value="4">Liberou evento</option></select></div>
        <div><label>Decisão</label><select id="hDec"><option value="">Todas</option><option value="1">Aprovado</option><option value="2">Reprovado</option><option value="3">Encaminhado</option></select></div>
        <div><button class="btn" id="btnHBuscar">Buscar</button></div>
      </div>
    </div>
    <div class="kpis" style="margin-bottom:12px">
      <div class="kpi"><small>Registros encontrados (análises e solicitações)</small><b id="hQtd">-</b></div>
      <div class="kpi"><small>Parceiros distintos</small><b id="hParc">-</b></div>
    </div>
    <div class="card" style="padding:0">
      <div class="scroll">
        <table>
          <thead><tr>
            <th>Nº</th><th>Data</th><th>Parceiro</th><th>CNPJ / CPF</th><th>Etapa / Ação</th><th>Decisão</th><th>Usuário</th>
            <th>Evento / Nota</th><th class="num">Limite anterior</th><th class="num">Limite novo</th><th>Parecer</th><th class="num">Anexos</th>
          </tr></thead>
          <tbody id="hBody"><tr><td colspan="12" class="vazio">Use os filtros e clique em Buscar.</td></tr></tbody>
        </table>
      </div>
    </div>
    <div class="peq" style="margin-top:6px">Clique em uma linha para abrir a ficha completa do parceiro (cadastro atual, todas as análises e anexos).</div>
  </div>
</div>

<!-- ===================== MODAL: ANALISAR PARCEIRO ===================== -->
<div class="ov" id="ov">
  <div class="modal">
    <div class="mh"><h2 id="mTitulo">Analisar parceiro</h2><button class="btn sec" id="btnFechar">Fechar</button></div>
    <div class="mb">
      <div class="resumo" id="mResumo"></div>
      <div class="abas">
        <button class="aba act" id="abaCad" onclick="mAba('Cad')">Cadastro e análise</button>
        <button class="aba" id="abaAnx" onclick="mAba('Anx')">Anexos<span class="cnt" id="cntAnx">0</span></button>
        <button class="aba" id="abaImg" onclick="mAba('Img')">Imagens<span class="cnt" id="cntImg">0</span></button>
        <button class="aba" id="abaPag" onclick="mAba('Pag')">Pagamentos<span class="cnt" id="cntPag">0</span></button>
        <button class="aba" id="abaHis" onclick="mAba('His')">Histórico<span class="cnt" id="cntHis">0</span></button>
      </div>
      <div class="pane act" id="pCad"><div id="mForm"></div>
        <div id="mGrupoBox" style="display:none"><div class="sec">Inclusão ao grupo de parceiro</div><div class="grid"><div class="c4"><label>Grupo de empresa (AD_GRUPOEMP)</label><input id="mGRUPO" maxlength="40"></div><div class="c8 peq" id="mGrupoAviso" style="align-self:end">Informe o grupo de empresa em que o parceiro será incluído.</div></div></div>
        <div id="mReqObsBox" style="display:none"><div class="sec" style="margin-top:12px">Conversa com o vendedor</div><div class="conv" id="mConv"></div></div>
        <div id="mRetBox" style="display:none"><div class="grid" style="margin-top:10px">
          <div class="c3"><label>Status da solicitação</label><select id="mRetStatus"><option value="1">Aberto</option><option value="4">Em andamento</option><option value="2">Pendente</option><option value="3">Finalizado</option></select></div>
          <div class="c12"><label>Nova mensagem ao vendedor (ele visualiza; no status Pendente ele pode responder)</label><textarea id="mRetObs" rows="3"></textarea></div>
          <div class="c12" style="text-align:right"><button class="btn" id="mRetEnviar" onclick="enviarMsgPopout()">Enviar mensagem ao vendedor</button></div></div></div>
      </div>
      <div class="pane" id="pAnx"><div id="mUp"></div><div class="anx-lista" id="axL_m"></div>
        <div class="peq" style="margin-top:8px">Anexos novos ficam gravados na análise (AD_ANALISECRED). Só é possível excluir anexos feitos hoje; os anteriores ficam preservados no histórico.</div></div>
      <div class="pane" id="pImg"><div class="gal" id="axG_m"></div></div>
      <div class="pane" id="pPag">
        <div class="pg-bar">
          <div><label>Período (data da venda)</label><select id="pagPer"><option value="6">Últimos 6 meses</option><option value="12" selected>Últimos 12 meses</option><option value="24">Últimos 24 meses</option><option value="0">Todo o histórico</option></select></div>
          <div><label>Mostrar</label><select id="pagFil"><option value="T">Todos os títulos</option><option value="A">Pagos com atraso</option><option value="V">Em aberto vencidos</option><option value="P">Pagos</option></select></div>
          <button id="pagAtu" type="button">Atualizar</button>
        </div>
        <div class="pg-kpis" id="pagKpis"></div>
        <div class="pg-wrap" id="pagLista"><div style="padding:14px;color:var(--cinza)">Abra a aba para carregar.</div></div>
        <div style="font-size:11px;color:var(--cinza);margin-top:6px">Vendas (TIPMOV V) do parceiro, financeiro de receita sem provisão. Atraso = data da baixa − vencimento; sem baixa, hoje − vencimento. Negativo = pagou antes.</div>
      </div>
      <div class="pane" id="pHis"><div id="mTL"></div></div>
    </div>
    <div class="mf" id="mFoot">
      <span class="msg" id="mMsg"></span>
      <button class="btn sec" id="btnCancelar">Cancelar</button>
      <button class="btn dir" id="btnEnviar" style="display:none">Enviar pro Financeiro</button>
      <button class="btn" id="btnSalvar">Salvar análise</button>
      <button class="btn dir" id="btnSalvarEnv">Salvar e enviar diretoria</button>
    </div>
  </div>
</div>

<!-- ===================== MODAL: SOLICITAÇÃO SEM PARCEIRO (CADASTRO NOVO) ===================== -->
<div class="ov" id="ovFlowAviso" style="z-index:80;align-items:center">
  <div class="modal" style="width:min(460px,100%)">
    <div class="mh"><h2 id="flowAvisoTit">Tarefa do Flow não atribuída</h2></div>
    <div class="mb"><div id="flowAvisoTxt" style="line-height:1.5"></div></div>
    <div class="mb" style="text-align:right;padding-top:0"><button class="btn" onclick="gid('ovFlowAviso').style.display='none'">Entendi</button></div>
  </div>
</div>
<div class="ov" id="ovReq">
  <div class="modal" style="width:min(900px,100%)">
    <div class="mh"><h2 id="rTitulo">Solicitação</h2><button class="btn sec" onclick="fecharReq()">Fechar</button></div>
    <div class="mb">
      <div class="resumo" id="rResumo"></div>
      <div class="sec">Anexos do vendedor (ficha do cadastro)</div>
      <div class="anx-lista" id="axL_s"></div>
      <div id="rConvBox"><div class="sec" style="margin-top:12px">Conversa com o vendedor</div><div class="conv" id="rConv"></div></div>
      <div id="rRet">
        <div class="sec" style="margin-top:12px">Retorno do financeiro</div>
        <div class="grid">
          <div class="c4"><label>Cód. do parceiro cadastrado (opcional)</label><input id="rCod" inputmode="numeric"></div>
          <div class="c3"><label>Status</label><select id="rStatus"><option value="1">Aberto</option><option value="4">Em andamento</option><option value="2">Pendente</option><option value="3">Finalizado</option></select></div>
          <div class="c12"><label>Nova mensagem ao vendedor (pendências, orientações...) - ele visualiza; no status Pendente ele pode responder</label><textarea id="rObsFin" rows="4"></textarea></div>
        </div>
      </div>
    </div>
    <div class="mf">
      <span class="msg" id="rMsg"></span>
      <button class="btn sec" onclick="abrirParceiro()">Abrir tela de Parceiros</button>
      <button class="btn dir" id="rBtnAn" style="display:none" onclick="reqAnalisar()">Analisar parceiro</button>
      <button class="btn" id="rBtnSalvar" onclick="salvarReq()">Enviar retorno</button>
    </div>
  </div>
</div>

<!-- ===================== MODAL: FICHA DO PARCEIRO ===================== -->
<div class="ov" id="ovDet">
  <div class="modal">
    <div class="mh"><h2 id="fTitulo">Ficha do parceiro</h2>
      <div class="noprint" style="display:flex;gap:8px"><button class="btn sec" onclick="window.print()">Imprimir</button><button class="btn sec" id="btnFFechar">Fechar</button></div></div>
    <div class="mb">
      <div class="ficha">
        <div><div class="sec">Cadastro atual</div><dl class="dl" id="fCad"></dl></div>
        <div>
          <div class="sec">Linha do tempo (análises e anexos)</div>
          <div class="noprint" id="fUp"></div>
          <div id="fTL"></div>
        </div>
      </div>
      <div class="sec">Imagens anexadas</div>
      <div class="gal" id="axG_f"></div>
      <div id="axL_f" style="display:none"></div>
    </div>
  </div>
</div>

<div class="lb" id="lb">
  <img id="lbImg" alt="">
  <div class="lbbar"><span id="lbNome"></span><button class="btn mini" id="lbBaixar">&#x2B07; Baixar</button><button class="btn sec mini" onclick="fecharLb()">Fechar</button></div>
</div>
<div class="cf" id="cf">
  <div class="cfbox">
    <div class="cfh"><div class="cfic">&#x2753;</div><div class="cft" id="cfT"></div></div>
    <div class="cfb" id="cfM"></div>
    <div class="cff"><button class="btn sec" id="cfN">Cancelar</button><button class="btn dir" id="cfS">Confirmar</button></div>
  </div>
</div>
<div class="ov" id="ovLimAviso" style="z-index:90;align-items:center">
  <div class="modal" style="width:min(480px,100%)">
    <div class="mh"><h2 id="limAvTit"></h2></div>
    <div class="mb"><div id="limAvTxt" style="line-height:1.5"></div></div>
    <div class="mb" style="display:flex;gap:10px;justify-content:flex-end;padding-top:0"><button class="btn sec" onclick="limAvFechar()">Entendi</button><button class="btn dir" id="limAvIr">Ir para a Lista de Tarefas</button></div>
  </div>
</div>
<div class="toast" id="toast"></div>

<script>
/* ===================== CONFIG ===================== */
var PERFIL = 'FIN';                    // FIN = financeiro | DIR = diretoria
var ETAPA_ATUAL = (PERFIL === 'DIR') ? '2' : '1';
var CODUSU_LOGADO = parseInt('<%= codUsuLogado %>',10) || 0;
// Códigos de evento considerados "avaliação de crédito" (vazio = todos os pendentes)
var EVENTOS_CREDITO = [3, 9, 15, 71, 1002, 1006, 1008];   // 3 Limite de Crédito | 9 Tempo Inativo | 15 Limite Créd. Mensal | 71 Liberação de Limite de Venda por Parceiro | 1002 Limite de Grupo de Empresas Ultrapassado | 1006 Liberação link de pagamento | 1008 Liberação parceiro sem limite de crédito
var ENTIDADE_PARCEIRO = 'Parceiro';          // TGFPAR
var ENTIDADE_ANALISE  = 'AD_ANALISECRED';    // histórico de análises
var ENTIDADE_ANEXO    = 'Parceiro';          // anexos antigos (clipe do parceiro, só consulta)
var CAMPOS_EDIT = ['NOMEPARC','CGC_CPF','TIPPESSOA','IDENTINSCESTAD','CEP','CODEND',
                   'COMPLEMENTO','CODBAI','CODCID','TELEFONE','EMAIL','LIMCRED'];
var CAMPOS_NUMERICOS = {CODEND:1, CODBAI:1, CODCID:1, LIMCRED:1};
var OBS_MAX = 3800;     // limite de leitura das observações antigas do cadastro (TGFPAR)
var DEBUG_ANEXO = true;
// Lista de eventos de cliente que a tela nativa envia junto ao liberar (capturada no navegador)
var EVENTOS_CLIENTE = [
  'br.com.sankhya.comercial.recalcula.pis.cofins',
  'br.com.sankhya.actionbutton.clientconfirm',
  'br.com.sankhya.recebimento.com.cartao.antes.aprovacao.sefaz',
  'br.com.sankhya.aprovar.nota.apos.recebimento.cartao',
  'br.com.sankhya.aprovar.nota.apos.baixa',
  'br.com.sankhya.exibir.variacao.valor.item',
  'br.com.sankhya.mgecom.compra.SolicitacaoComprador',
  'br.com.sankhya.mgecom.valida.ChaveNFeCompraTerceiros',
  'br.com.sankhya.mgecom.expedicao.SolicitarUsuarioConferente',
  'br.com.sankhya.mgecom.nota.adicional.SolicitarUsuarioGerente',
  'br.com.sankhya.mgecomercial.event.cadastrarDistancia',
  'br.com.sankhya.mgecomercial.event.baixaPortal',
  'br.com.sankhya.mgecomercial.event.faturamento.confirmacao',
  'br.com.sankhya.mgecomercial.event.compensacao.credito.debito',
  'br.com.utiliza.dtneg.servidor',
  'br.com.sankhya.mgefin.solicitacao.liberacao.orcamento',
  'br.com.sankhya.exibe.msg.variacao.preco',
  'br.com.sankhya.importacaoxml.cfi.para.produto',
  'br.com.sankhya.mgecom.parcelas.financeiro',
  'br.com.sankhya.mgecom.cancelamento.notas.remessa',
  'comercial.status.nfcom.situacao.diferente',
  'br.com.sankhya.comercial.solicitaContingencia',
  'comercial.status.nfe.aceita.naoSomarItem',
  'br.com.sankhya.modelcore.comercial.centrais.alteracao.pedido.venda.mais',
  'br.com.sankhya.modelcore.comercial.centrais.alteracao.pedido.venda.mais.sem.limite',
  'central.save.grade.itens.mostrar.popup.serie',
  'central.save.grade.itens.mostrar.popup.info.lote',
  'br.com.sankhya.mgecom.central.itens.VendaCasada',
  'br.com.sankhya.exclusao.gradeProduto',
  'br.com.sankhya.mgecomercial.event.estoque.componentes',
  'br.com.sankhya.mgecom.verifica.existe.op.criada.para.item.nota',
  'br.com.sankhya.mgecomercial.event.estoque.insuficiente.produto',
  'br.com.sankhya.mgecom.central.itens.KitRevenda',
  'br.com.sankhya.mgecom.central.itens.KitRevenda.msgValidaFormula',
  'br.com.sankhya.mgecom.imobilizado',
  'br.com.sankhya.mgecom.item.multiplos.componentes.servico',
  'br.com.sankhya.mgecom.coleta.entrega.recalculado',
  'br.com.sankhya.central.alteracao.moeda.cabecalho',
  'br.com.sankhya.mgecom.event.troca.item.por.produto.substituto',
  'br.com.sankhya.mgecom.event.troca.item.por.produto.alternativo',
  'br.com.sankhya.modelcore.comercial.centrais.alteracao.pedido.venda.mais.item',
  'br.com.sankhya.modelcore.comercial.centrais.alteracao.pedido.venda.mais.item.sem.limite',
  'br.com.sankhya.mgeprod.producao.terceiro.inclusao.item.nota'
];
var ENT_SOL = 'AD_CADANALISE';                       // solicitações dos vendedores
var APP_PARCEIROS = 'br.com.sankhya.core.cad.parceiros';
var TIPOS = {'1':'Cadastro','2':'Análise de crédito','3':'Cadastro e análise de crédito','4':'Inclusão ao grupo de parceiro','5':'Reanálise de cadastro','6':'Análise do financeiro'};
var STATUS_SOL = {'1':'Aberto','2':'Pendente','3':'Finalizado','4':'Em andamento'};
var ETAPAS   = {'1':'Financeiro','2':'Diretoria','3':'Liberação'};
var ACOES    = {'1':'Salvou cadastro','2':'Enviou à diretoria','3':'Devolveu ao financeiro','4':'Liberou evento','5':'Pendência descartada'};
var DECISOES = {'1':'Aprovado','2':'Reprovado','3':'Encaminhado'};

/* ===================== INFRA ===================== */
// Consulta via DbExplorerSP (fallback; nome diferente p/ não colidir com o executeQuery global)
var EQ_GLOBAL = (typeof executeQuery === 'function') ? executeQuery : null;
// Leitura via executeQuery global do snk (não exige acesso ao DBExplorer); cai p/ DbExplorerSP só se o global não existir
function execSQL(sql, ok, err){
  if(!EQ_GLOBAL){ return execSQLDbx(sql, ok, err); }
  var falha = err || function(m){ if(typeof toastErro==='function') toastErro(m); else toast('Erro: '+m); };
  try{
    EQ_GLOBAL(sql, [], function(value){
      try{
        try{ console.log('[execSQL] bruto:', typeof value, String(typeof value==='string'?value:JSON.stringify(value)).substring(0,300)); }catch(el){}
        var rows = value;
        // aceita string JSON (ate duplamente codificada), objeto unico, ou objeto com lista dentro
        for(var k=0; k<3 && typeof rows === 'string'; k++){
          var t = rows.trim();
          if(t === ''){ rows = []; break; }
          try{ rows = JSON.parse(t); }catch(e1){ rows = JSON.parse(t.replace(/[\u0000-\u001F]/g,' ')); }
        }
        if(rows == null){ rows = []; }
        // envelope do snk: {c:{b:"[...]"}}  (ou {b:"..."}); desembrulha ate achar a lista
        for(var d=0; d<4 && rows && !Array.isArray(rows) && typeof rows === 'object'; d++){
          var inner = (rows.c !== undefined) ? rows.c : ((rows.b !== undefined) ? rows.b : undefined);
          if(inner === undefined) break;
          rows = inner;
          for(var k2=0; k2<3 && typeof rows === 'string'; k2++){
            var t2 = rows.trim(); if(t2 === ''){ rows = []; break; }
            try{ rows = JSON.parse(t2); }catch(e2){ rows = JSON.parse(t2.replace(/[\u0000-\u001F]/g,' ')); }
          }
          if(rows == null){ rows = []; }
        }
        if(!Array.isArray(rows) && typeof rows === 'object'){
          var lista = null;
          ['rows','data','result','list','items'].forEach(function(n){ if(!lista && Array.isArray(rows[n])) lista = rows[n]; });
          rows = lista || [rows];
        }
        if(!Array.isArray(rows)){ console.log('[execSQL] retorno inesperado:', typeof value, value); throw new Error('Retorno inválido da consulta'); }
        // o executeQuery devolve 1 linha com tudo vazio quando nao ha resultado: descarta
        rows = rows.filter(function(r){
          if(r == null || typeof r !== 'object') return true;
          return Object.keys(r).some(function(c){ return r[c] !== '' && r[c] != null; });
        });
        ok(rows);
      }catch(e){ console.log('[execSQL] erro:', e, sql); falha(e.message||String(e)); }
    }, function(e){ console.log('[execSQL] erro:', e, sql); falha(String(e&&e.message?e.message:e)); });
  }catch(e){ console.log('[execSQL] erro:', e, sql); falha(e.message||String(e)); }
}
function execSQLDbx(sql, ok, err){
  fetch('/mge/service.sbr?serviceName=DbExplorerSP.executeQuery&outputType=json', {
    method:'POST', credentials:'same-origin',
    headers:{'Content-Type':'application/json'},
    body: JSON.stringify({serviceName:'DbExplorerSP.executeQuery', requestBody:{sql:sql, outputType:'json'}})
  }).then(function(r){return r.arrayBuffer();}).then(function(buf){
    // o servidor pode devolver ISO-8859-1; tenta UTF-8 estrito e cai para windows-1252
    var t; try{ t = new TextDecoder('utf-8',{fatal:true}).decode(buf); }catch(e){ t = new TextDecoder('windows-1252').decode(buf); }
    var j; try{ j = JSON.parse(t); }catch(e){ console.log('[execSQL] retorno cru:', t); throw new Error('Retorno inválido do servidor'); }
    if(String(j.status) !== '1'){ throw new Error(msgServidor(j) || 'Erro na consulta'); }
    var meta = (j.responseBody.fieldsMetadata||[]).map(function(f){return f.name;});
    var linhas = (j.responseBody.rows||[]).map(function(row){
      var o={}; for(var i=0;i<meta.length;i++){ o[meta[i]] = row[i]; } return o;
    });
    ok(linhas);
  }).catch(function(e){ console.log('[execSQL] erro:', e, sql); (err||toastErro)(e.message||String(e)); });
}
function msgServidor(j){
  var m = j && j.statusMessage; if(!m) return '';
  try{ return decodeURIComponent(escape(atob(m))); }catch(e){ return m; }
}
// Texto livre sem quebra de JSON (CR/LF/TAB viram espaço)
function TXT(col, tam){
  return "REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR("+col+",1,"+(tam||4000)+")),CHR(13),' '),CHR(10),' '),CHR(9),' ')";
}
// Texto com quebras de linha preservadas (LF vira o marcador ~NL~; use nl() para restaurar)
function TXTNL(col, tam){
  return "REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR("+col+",1,"+(tam||OBS_MAX)+")),CHR(13),''),CHR(10),'~NL~'),CHR(9),' ')";
}
function nl(s){ return String(s==null?'':s).replace(/~NL~/g,'\n'); }
// CLOB (PARECER) em 4 pedaços de 1000 caracteres (limite de VARCHAR2 no SQL)
function CHUNK(col, ini){
  return "REPLACE(REPLACE(REPLACE(DBMS_LOB.SUBSTR("+col+",1000,"+ini+"),CHR(13),''),CHR(10),'~NL~'),CHR(9),' ')";
}
function PARECER_SQL(col){
  return CHUNK(col,1)+" AS PAR1, "+CHUNK(col,1001)+" AS PAR2, "+CHUNK(col,2001)+" AS PAR3, "+CHUNK(col,3001)+" AS PAR4";
}
function parecerDe(r){ return nl((r.PAR1||'')+(r.PAR2||'')+(r.PAR3||'')+(r.PAR4||'')); }
function norm(v){ return String(v==null?'':v).replace(/\s+/g,' ').trim(); }
function q(v){ return "'" + String(v).replace(/'/g,"''") + "'"; }
function esc(s){ return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];}); }
function gid(id){ return document.getElementById(id); }
function brl(n){ n = Number(n); if(isNaN(n)) n=0; return n.toLocaleString('pt-BR',{style:'currency',currency:'BRL'}); }
function brlN(n){ return (n==null || n==='' || isNaN(Number(n))) ? '-' : brl(n); }
function toast(m){ var t=gid('toast'); t.textContent=m; t.style.display='block'; clearTimeout(toast._t); toast._t=setTimeout(function(){t.style.display='none';},6000); }
function toastErro(m){ toast('Erro: '+m); }
function pad(n){ return String(n).padStart(2,'0'); }
function iso(d){ return d.getFullYear()+'-'+pad(d.getMonth()+1)+'-'+pad(d.getDate()); }
function dmy(s){ var p=s.split('-'); return p[2]+'/'+p[1]+'/'+p[0]; }
function agoraBR(){ var d=new Date(); return pad(d.getDate())+'/'+pad(d.getMonth()+1)+'/'+d.getFullYear()+' '+pad(d.getHours())+':'+pad(d.getMinutes())+':'+pad(d.getSeconds()); }
function fmtCnpj(v){
  var s = String(v==null?'':v).replace(/\D/g,'');
  if(s.length===14) return s.replace(/(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})/,'$1.$2.$3/$4-$5');
  if(s.length===11) return s.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/,'$1.$2.$3-$4');
  return String(v==null?'':v);
}
function numBR(v){ v = String(v==null?'':v).trim(); if(v.indexOf(',')>=0) v = v.replace(/\./g,'').replace(',','.'); return Number(v); }
function fmtNumBR(n){ return Number(n).toLocaleString('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2}); }
function tagDec(d){
  if(d==null || d==='') return '';
  var c = {'1':'ok','2':'no','3':'inf'}[String(d)] || '';
  return '<span class="tag '+c+'">'+esc(DECISOES[String(d)]||d)+'</span>';
}

/* Grava registro via DatasetSP.save (índice 0 de "fields" = PK sem valor; values a partir de 1).
   Com pkObj = UPDATE; sem pkObj = INSERT (a PK é gerada pelo Sankhya). */
function dsSave(entidade, pkNome, pkObj, dados, ignorarVazios, ok, err){
  var nomes = Object.keys(dados).filter(function(k){ return !ignorarVazios || (dados[k]!=='' && dados[k]!=null); });
  var values = {}; nomes.forEach(function(k,i){ values[String(i+1)] = dados[k]; });
  var rec = {values:values}; if(pkObj) rec.pk = pkObj;
  var body = {serviceName:'DatasetSP.save', requestBody:{entityName:entidade, standAlone:false, fields:[pkNome].concat(nomes), records:[rec]}};
  fetch('/mge/service.sbr?serviceName=DatasetSP.save&outputType=json', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  }).then(function(r){return r.text();}).then(function(t){
    var j; try{ j=JSON.parse(t); }catch(e){ console.log('[dsSave] retorno cru:', t); throw new Error('Retorno inválido do servidor'); }
    if(String(j.status)!=='1') throw new Error(msgServidor(j)||'O Sankhya recusou a gravação');
    ok(j);
  }).catch(function(e){ console.log('[dsSave] erro:', entidade, e); (err||toastErro)(e.message||String(e)); });
}
function gravarParceiro(cod, dados, ok, err){ dsSave(ENTIDADE_PARCEIRO, 'CODPARC', {CODPARC:cod}, dados, false, ok, err); }

/* Registra uma movimentação no histórico (AD_ANALISECRED) */
function registrarAnalise(d, ok, err){
  var dados = {
    CODPARC:d.CODPARC, DHREG:agoraBR(), CODUSU:CODUSU_LOGADO||'', ETAPA:(d.ETAPA||ETAPA_ATUAL), ACAO:d.ACAO, DECISAO:d.DECISAO||'',
    NUNOTA:d.NUNOTA||'', EVENTO:d.EVENTO||'', VLRSOLICIT:d.VLRSOLICIT, VLRLIB:d.VLRLIB,
    LIMANT:d.LIMANT, LIMNOVO:d.LIMNOVO, PARECER:d.PARECER||''
  };
  Object.keys(dados).forEach(function(k){ if(typeof dados[k]==='number' && isNaN(dados[k])) dados[k]=''; });
  dsSave(ENTIDADE_ANALISE, 'NUANALISE', null, dados, true, ok||function(){}, err||function(m){ toast('A ação foi feita, mas o histórico não foi gravado: '+m); });
}

/* Diálogo de confirmação (no lugar do pop-up do navegador) */
function confirmar(titulo, html, textoOk, cb, validar){
  gid('cfT').textContent = titulo;
  gid('cfM').innerHTML = html;
  gid('cfS').textContent = textoOk || 'Confirmar';
  var cf = gid('cf');
  function fecharCf(){ cf.style.display='none'; document.removeEventListener('keydown', tecla); }
  function tecla(e){ if(e.key==='Escape') fecharCf(); }
  gid('cfN').onclick = fecharCf;
  gid('cfS').onclick = function(){
    if(validar){ var m = validar(); if(m){ toast(m); return; } }
    fecharCf(); cb();
  };
  cf.onclick = function(e){ if(e.target===cf) fecharCf(); };
  document.addEventListener('keydown', tecla);
  cf.style.display = 'flex';
  gid('cfS').focus();
}

/* Nro. único da nota -> Central de Vendas */
function abrirTela(app, params){
  var fn = null;
  try{ if(typeof openApp === 'function') fn = openApp; }catch(e){}
  try{ if(!fn && window.parent && typeof window.parent.openApp === 'function') fn = window.parent.openApp; }catch(e){}
  try{ if(!fn && window.top && typeof window.top.openApp === 'function') fn = window.top.openApp; }catch(e){}
  if(!fn){ toast('openApp não encontrado nesta tela.'); return; }
  fn(app, params || {});
}
function abrirNota(nunota){ abrirTela('br.com.sankhya.com.mov.CentralNotas', { NUNOTA: nunota }); }
function abrirParceiro(cod){ abrirTela(APP_PARCEIROS, cod ? { CODPARC: parseInt(cod,10) } : {}); }
function linkParc(cod, nome){
  return '<a class="lnk" title="Abrir no cadastro de Parceiros" onclick="event.stopPropagation();abrirParceiro('+parseInt(cod,10)+')">'+esc(nome)+'</a>';
}
function linkNota(n){
  var v = parseInt(n,10);
  return v ? '<a class="lnk" title="Abrir na Central de Vendas" onclick="event.stopPropagation();abrirNota('+v+')">'+v+'</a>' : esc(n==null?'':n);
}

/* ===================== ESTADO ===================== */
var ST = {m:{}, n:{}, f:{}};          // estado por formulário: m = modal Analisar, n = Nova análise, f = ficha
var AX = {m:{itens:[]}, n:{itens:[]}, f:{itens:[]}};   // anexos por formulário
var LINHAS = [];
var HIST_CARREGADO = false, ANX_ALTEROU = false, HIST_COD = null;

/* ===================== ABAS PRINCIPAIS ===================== */
function irAba(a){
  ['Lim','Pend','Nova','Fs','Hist'].forEach(function(k){
    gid('t'+k).className = 'tab'+(k===a?' act':'');
    gid('tb'+k).className = 'tabbtn'+(k===a?' act':'');
  });
  if(a==='Fs') limFinCarregar();
}

/* ===================== ANÁLISES PENDENTES ===================== */
function statusDe(r){ return String(r.AVADIR)==='1' ? 'dir' : 'ana'; }   // AD_AVADIRETORIA: 1 = Sim, 2 = Não

function qtdAnxSQL(c, comAd){
  var s = "(X.NOMEINSTANCIA = 'Parceiro' AND X.PKREGISTRO IN (TO_CHAR("+c+")||'_Parceiro', TO_CHAR("+c+")))";
  if(comAd) s += " OR (X.NOMEINSTANCIA = '"+ENTIDADE_ANALISE+"' AND (X.PKREGISTRO IN (SELECT TO_CHAR(Z.NUANALISE)||'_"+ENTIDADE_ANALISE+"' FROM "+ENTIDADE_ANALISE+" Z WHERE Z.CODPARC = "+c+")"
    +" OR X.PKREGISTRO IN (SELECT TO_CHAR(Z.NUANALISE) FROM "+ENTIDADE_ANALISE+" Z WHERE Z.CODPARC = "+c+")))";
  return "(SELECT COUNT(*) FROM TSIANX X WHERE "+s+")";
}
var FLOWLIB_OK = true;   // vira false se a tabela AD_FLOWLIB nao existir (a tela segue sem o Flow nos eventos)
function flowCols(){
  var w = " WHERE F.NUCHAVE = L.NUCHAVE AND F.EVENTO = L.EVENTO";
  return "(SELECT MAX(F.NUFLOW) FROM AD_FLOWLIB F"+w+") AS NUFLOW,"
    +" (SELECT CASE WHEN COUNT(*) = 0 THEN 'NOVO' WHEN MAX(F.NUFLOW) IS NOT NULL THEN 'OK' WHEN MAX(F.DHREG) > SYSDATE - 10/1440 THEN 'EM' ELSE 'RE' END FROM AD_FLOWLIB F"+w+") AS FLOWST";
}
function sqlPendentes(comHist){
  var ini = gid('dtIni').value, fim = gid('dtFim').value;
  if(!/^\d{4}-\d{2}-\d{2}$/.test(ini) || !/^\d{4}-\d{2}-\d{2}$/.test(fim)) return null;
  var ev = '';
  if(EVENTOS_CREDITO.length){
    ev = ' AND L.EVENTO IN ('+EVENTOS_CREDITO.map(function(x){return parseInt(x,10)||0;}).join(',')+')';
  }
  var soDir = (PERFIL==='DIR') ? " AND P.AD_AVADIRETORIA = '1'" : '';
  var hist = comHist
    ? ", (SELECT COUNT(*) FROM AD_ANALISECRED C WHERE C.CODPARC = L.CODPARC) AS QTDANA,"
      +" TO_CHAR(A.DHREG,'DD/MM/YYYY HH24:MI') AS ULTDH, A.DECISAO AS ULTDEC, A.LIMNOVO AS ULTLIM, A.ETAPA AS ULTETAPA"
    : '';
  var joinHist = comHist
    ? " LEFT JOIN AD_ANALISECRED A ON A.NUANALISE = (SELECT MAX(C2.NUANALISE) FROM AD_ANALISECRED C2 WHERE C2.CODPARC = L.CODPARC)"
    : '';
  return "SELECT * FROM ("
   + " SELECT L.NUCHAVE, L.NUNOTA, L.EVENTO, "+TXT('E.DESCRICAO',200)+" AS DESCEVENTO,"
   + "  TO_CHAR(L.DHSOLICIT,'DD/MM/YYYY HH24:MI') AS DHSOLICIT, L.VLRATUAL,"
   + "  L.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED, P.AD_AVADIRETORIA AS AVADIR,"
   + "  L.CODVEND, "+TXT('V.APELIDO',60)+" AS APELIDO,"
   + "  "+qtdAnxSQL('L.CODPARC', comHist)+" AS QTDANX"
   + (FLOWLIB_OK ? ", "+flowCols() : '')
   + hist
   + " FROM VSILIB L"
   + " LEFT JOIN VGFLIBEVE E ON E.EVENTO = L.EVENTO"
   + " LEFT JOIN TGFPAR P ON P.CODPARC = L.CODPARC"
   + " LEFT JOIN TGFVEN V ON V.CODVEND = L.CODVEND"
   + joinHist
   + " WHERE L.DHLIB IS NULL"
   + "  AND L.DHSOLICIT >= TO_DATE("+q(dmy(ini))+",'DD/MM/YYYY')"
   + "  AND L.DHSOLICIT <  TO_DATE("+q(dmy(fim))+",'DD/MM/YYYY') + 1"
   + ev + soDir
   + " ORDER BY L.DHSOLICIT DESC"
   + ") WHERE ROWNUM <= 2000";
}

/* ===================== SOLICITAÇÕES DOS VENDEDORES (AD_CADANALISE) ===================== */
var SOLS = [], REQ = null;
var VISAO_SOL = 'V';   // V = solicitacoes dos vendedores (TIPO <> 6) | F = solicitacoes do financeiro (TIPO = 6, abertas na aba Nova analise)
function irVisao(v){
  var ev = (v==='EV');
  VISAO_SOL = (v==='FIN') ? 'F' : 'V';
  gid('pvEv').style.display = ev ? '' : 'none'; gid('pvSol').style.display = ev ? 'none' : '';
  gid('sgEv').className = 'seg'+(ev?' act':''); gid('sgSol').className = 'seg'+(v==='SOL'?' act':''); gid('sgFin').className = 'seg'+(v==='FIN'?' act':'');
  gid('thObsSol').textContent = (v==='FIN') ? 'Observação do financeiro' : 'Observação do vendedor';
  if(!ev && typeof SOLS!=='undefined' && SOLS.length) renderSol();
  gid('fDtWrap').style.display = ev ? 'flex' : 'none';
  gid('fEventoWrap').style.display = ev ? '' : 'none';
  gid('fStatusWrap').style.display = (ev && PERFIL==='FIN') ? '' : 'none';
  gid('fTipoWrap').style.display = (ev || v==='FIN') ? 'none' : '';
}
var CONTATO_SQL = true;   // false = campos EMAIL/CELULAR ainda nao existem em AD_CADANALISE (fallback automatico)
function sqlSol(){
  var soDir = (PERFIL==='DIR') ? " AND P.AD_AVADIRETORIA = '1'" : '';
  return "SELECT * FROM (SELECT S.NUREG, S.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, S.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED,"
    +" P.AD_AVADIRETORIA AS AVADIR, S.NUFLOW,"+(CONTATO_SQL ? " S.EMAIL AS EMAILCONT, S.CELULAR AS CELCONT," : "")+" TO_CHAR(S.DTSOLICIT,'DD/MM/YYYY HH24:MI') AS DTSOLICIT, S.TIPO, S.STATUS,"
    +" "+TXTNL('S.OBSERVACAO',OBS_MAX)+" AS OBSERVACAO, "+TXTNL('S.OBSERVACAOFIN',OBS_MAX)+" AS OBSERVACAOFIN,"
    +" (SELECT COUNT(*) FROM TSIANX X WHERE X.NOMEINSTANCIA = '"+ENT_SOL+"' AND X.PKREGISTRO IN (TO_CHAR(S.NUREG)||'_"+ENT_SOL+"', TO_CHAR(S.NUREG))) AS QTDANX,"
    +" (SELECT MAX(M.ORIGEM) KEEP (DENSE_RANK LAST ORDER BY M.NUMSG) FROM "+ENT_MSG+" M WHERE M.NUREG = S.NUREG) AS ULTORIGEM"
    +" FROM "+ENT_SOL+" S LEFT JOIN TSIUSU U ON U.CODUSU = S.CODUSU LEFT JOIN TGFPAR P ON P.CODPARC = S.CODPARC"
    +" WHERE (S.STATUS IS NULL OR S.STATUS IN ('1','2','4'))"+soDir+" ORDER BY S.DTSOLICIT DESC) WHERE ROWNUM <= 1000";
}
function carregarSol(){
  gid('sBody').innerHTML = '<tr><td colspan="9" class="vazio">Carregando...</td></tr>';
  var av = gid('avisoSol'); av.style.display = 'none';
  execSQL(sqlSol(), function(rows){ SOLS = rows; renderSol(); }, function(m){
    if(CONTATO_SQL && /EMAIL|CELULAR|ORA-00904|invalid identifier/i.test(String(m))){ CONTATO_SQL = false; console.log('[contato] campos EMAIL/CELULAR nao existem em '+ENT_SOL+'; carregando sem eles'); carregarSol(); return; }
    SOLS = []; renderSol();
    av.textContent = 'Solicitações indisponíveis (tabela '+ENT_SOL+'): '+m; av.style.display = 'block';
  });
}
function filtradasSol(){
  var tp = gid('fTipo').value, b = gid('fBusca').value.trim().toLowerCase();
  return SOLS.map(function(r,i){ r._i = i; return r; }).filter(function(r){
    if(VISAO_SOL==='F' ? String(r.TIPO)!=='6' : String(r.TIPO)==='6') return false;
    if(tp && String(r.TIPO)!==tp) return false;
    if(b){
      var alvo = ((r.CODPARC||'')+' '+(r.NOMEPARC||'')+' '+(r.NOMEUSU||'')+' '+(r.CGC_CPF||'')+' '+(r.OBSERVACAO||'')+' '+(r.NUFLOW||'')+' '+(TIPOS[String(r.TIPO)]||'')).toLowerCase();
      if(alvo.indexOf(b)<0) return false;
    }
    return true;
  });
}
function renderSol(){
  var rows = filtradasSol(), html = [], novos = 0, pend = 0, resp = 0;
  rows.forEach(function(r){
    var temP = !!r.CODPARC, sd = String(r.AVADIR)==='1';
    if(!temP) novos++;
    if(String(r.STATUS)==='2') pend++;
    var respondida = String(r.STATUS||'1')==='1' && (r.ULTORIGEM!=null && r.ULTORIGEM!=='' ? String(r.ULTORIGEM)==='1' : String(r.OBSERVACAO||'').indexOf('Resposta do vendedor (')>=0);
    if(respondida) resp++;
    var obs = nl(r.OBSERVACAO||'').replace(/\s+/g,' ');
    var bl = semFlowSol(r), blc = bl ? ' aguarda' : '';
    var botoes = '<button class="btnclip" onclick="abrirReq('+r._i+',\'Anx\')" title="Anexos da solicitação">&#x1F4CE; '+(Number(r.QTDANX)||0)+'</button> '
      + '<button class="btn'+blc+'" '+ocFlow(bl,'abrirReq('+r._i+')')+'>'+(temP ? 'Analisar' : 'Abrir solicitação')+'</button> ';
    if(FLOW_BOTAO_CRIAR && PERFIL==='FIN' && !r.NUFLOW){
      botoes += '<button class="btn dir" onclick="criarTarefaReq('+r._i+')" title="Esta solicitação ainda não tem tarefa no Flow (o vendedor não tinha o Flow aberto)">Criar tarefa no Flow</button> ';
    }
    if(PERFIL==='FIN' && temP){
      botoes += '<button class="btn dir'+blc+'" '+(sd?'disabled ':'')+ocFlow(bl,'avaliarDiretoriaSol('+r._i+')')+' title="Marca o parceiro para a diretoria avaliar">Avaliar diretoria</button>';
    } else if(PERFIL==='DIR' && temP){
      botoes += '<button class="btn dir'+blc+'" '+ocFlow(bl,'enviarFinanceiroCod('+parseInt(r.CODPARC,10)+', null)')+' title="Devolve o parceiro ao financeiro">Enviar pro Financeiro</button>';
    }
    html.push('<tr><td><span class="tag dir">'+esc(TIPOS[String(r.TIPO)]||r.TIPO||'')+'</span></td>'
      +'<td>'+tagStatusSol(r.STATUS)+(respondida?' <span class="tag inf" title="O vendedor respondeu ao seu retorno">&#x1F4AC; Respondido pelo vendedor</span>':'')+(sd?' <span class="tag dir">Diretoria</span>':'')+'</td>'
      +'<td>'+(r.NUFLOW ? '<b>'+esc(r.NUFLOW)+'</b>' : (FLOW_EXIGE_NU ? '<span class="peq">aguardando Flow...</span>' : '-'))+'</td>'
      +'<td>'+esc(r.DTSOLICIT||'')+'</td><td>'+esc(r.NOMEUSU||'')+'</td>'
      +'<td>'+(temP ? '<b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC||'')+'<div class="peq">'+esc(fmtCnpj(r.CGC_CPF))+'</div>' : '<span class="tag warn">Novo cadastro</span>')+'</td>'
      +'<td title="'+esc(obs)+'">'+esc(obs.length>110 ? obs.substr(0,110)+'...' : obs)+'</td>'
      +'<td class="num">'+(temP ? brl(r.LIMCRED) : '-')+'</td><td class="num">'+botoes+'</td></tr>');
  });
  gid('sBody').innerHTML = html.length ? html.join('') : '<tr><td colspan="9" class="vazio">'+(VISAO_SOL==='F' ? 'Nenhuma solicitação do financeiro em aberto.' : 'Nenhuma solicitação de vendedor em aberto.')+'</td></tr>';
  gid('sQtd').textContent = rows.length; gid('sNovos').textContent = novos; gid('sPend').textContent = pend; gid('sResp').textContent = resp;
  gid('cntSol').textContent = SOLS.filter(function(x){ return String(x.TIPO)!=='6'; }).length;
  gid('cntFin').textContent = SOLS.filter(function(x){ return String(x.TIPO)==='6'; }).length;
}
function avaliarDiretoriaSol(i){
  var r = SOLS[i]; if(!r || !r.CODPARC) return;
  if(semFlowSol(r)){ flowAvisoAguarde(); return; }
  var cod = parseInt(r.CODPARC,10);
  confirmar('Enviar para a diretoria',
    'O parceiro <b>'+esc(r.CODPARC)+' - '+esc(r.NOMEPARC||'')+'</b> será marcado para avaliação da diretoria.',
    'Avaliar diretoria', function(){
      gravarParceiro(cod, {AD_AVADIRETORIA:'1'}, function(){
        var lim = (r.LIMCRED==null || r.LIMCRED==='') ? '' : Number(r.LIMCRED);
        registrarAnalise({CODPARC:cod, ACAO:'2', DECISAO:'3', LIMANT:lim, LIMNOVO:lim, PARECER:'Enviado para avaliação da diretoria (solicitação #'+r.NUREG+').'});
        toast('Parceiro '+cod+' enviado para a diretoria.');
        HIST_CARREGADO = false; carregar();
      });
    });
}
// Solicitação de cadastro novo (ainda sem código de parceiro)
function abrirReqSemParceiro(r){
  REQ = r; AX.s = {cod:null, nureg:r.NUREG, itens:[]};
  gid('rTitulo').textContent = 'Solicitação #'+r.NUREG+' - '+(TIPOS[String(r.TIPO)]||'');
  gid('rResumo').innerHTML = resumoReq(r);
  gid('rCod').value = ''; gid('rStatus').value = String(r.STATUS||'1'); gid('rObsFin').value = '';
  convCarregar(r, 'rConv');
  gid('rMsg').textContent = ''; gid('rMsg').className = 'msg'; gid('rBtnAn').style.display = 'none';
  var fin = (PERFIL==='FIN');
  gid('rRet').style.display = fin ? '' : 'none'; gid('rBtnSalvar').style.display = fin ? '' : 'none';
  gid('axL_s').innerHTML = ''; gid('ovReq').style.display = 'flex';
  axCarregar('s', null);
}
function fecharReq(){ gid('ovReq').style.display = 'none'; }
function reqAnalisar(){ if(!REQ || !REQ.CODPARC) return; var r = REQ; fecharReq(); abrirReqObj(r); }
function salvarReq(){
  var r = REQ; if(!r) return;
  var msg = gid('rMsg'), btn = gid('rBtnSalvar');
  function erro(t){ msg.textContent = t; msg.className = 'msg err'; }
  var obs = gid('rObsFin').value.trim(), stt = gid('rStatus').value, cod = gid('rCod').value.trim();
  if(stt==='3' && !obs && !cod) return erro('Para finalizar, informe o código do parceiro cadastrado ou escreva a mensagem ao vendedor.');
  if(cod && !/^\d+$/.test(cod)) return erro('Código do parceiro inválido.');
  function gravar(){
    btn.disabled = true; msg.textContent = 'Enviando...'; msg.className = 'msg';
    enviarMsgFin(r, obs, stt, cod, function(){
      gid('rObsFin').value = ''; gid('rCod').value = ''; gid('rStatus').value = String(r.STATUS||'1');
      gid('rResumo').innerHTML = resumoReq(r);
      convCarregar(r, 'rConv');
      msg.textContent = 'Retorno enviado. O vendedor já visualiza.'; msg.className = 'msg ok';
      toast('Solicitação #'+r.NUREG+' atualizada.');
      btn.disabled = false;
      if(r.CODPARC) gid('rBtnAn').style.display = '';
      carregarSol();
      if(String(r.STATUS)==='3') fecharReq();
    }, function(m){ erro(m); btn.disabled = false; });
  }
  if(cod){
    execSQL("SELECT CODPARC FROM TGFPAR WHERE CODPARC = "+cod, function(rows){
      if(!rows.length) return erro('Parceiro '+cod+' não encontrado.');
      gravar();
    });
  } else gravar();
}

function carregar(){
  carregarLimite();
  limFinCarregar();
}
function carregarEv(){
  var sql = sqlPendentes(true);
  if(!sql){ toast('Informe as datas do período.'); return; }
  gid('tbody').innerHTML = '<tr><td colspan="11" class="vazio">Carregando...</td></tr>';
  var aviso = gid('avisoHist'); aviso.style.display='none';
  execSQL(sql, function(rows){
    LINHAS = rows; popularEventos(); render(); flowEventos();
  }, function(m){
    if(FLOWLIB_OK){ FLOWLIB_OK = false; console.log('[flow] AD_FLOWLIB indisponivel, eventos sem Flow:', m); carregarEv(); return; }
    // Se a tabela de histórico ainda não existe no banco, a lista continua funcionando sem a coluna "Última análise"
    execSQL(sqlPendentes(false), function(rows){
      LINHAS = rows; popularEventos(); render();
      aviso.textContent = 'Histórico indisponível (tabela AD_ANALISECRED): '+m;
      aviso.style.display = 'block';
    }, function(m2){
      gid('tbody').innerHTML = '<tr><td colspan="11" class="vazio">Erro ao ler dados: '+esc(m2)+'</td></tr>';
    });
  });
}

function popularEventos(){
  var sel = gid('fEvento'), atual = sel.value, vistos = {}, ops = ['<option value="">Todos</option>'];
  LINHAS.forEach(function(r){
    if(!vistos[r.EVENTO]){ vistos[r.EVENTO]=1; ops.push('<option value="'+esc(r.EVENTO)+'">'+esc(r.EVENTO)+' - '+esc(r.DESCEVENTO)+'</option>'); }
  });
  sel.innerHTML = ops.join(''); sel.value = atual;
}

function filtradas(){
  var ev = gid('fEvento').value, st = gid('fStatus').value, b = gid('fBusca').value.trim().toLowerCase();
  return LINHAS.map(function(r,i){ r._i=i; return r; }).filter(function(r){
    if(ev && String(r.EVENTO)!==ev) return false;
    if(PERFIL==='FIN' && st && statusDe(r)!==st) return false;
    if(b){
      var alvo = (r.CODPARC+' '+r.NOMEPARC+' '+r.APELIDO+' '+r.NUNOTA+' '+(r.NUFLOW||'')+' '+r.DESCEVENTO+' '+(r.CGC_CPF||'')).toLowerCase();
      if(alvo.indexOf(b)<0) return false;
    }
    return true;
  });
}

function celulaUltima(r){
  if(r.QTDANA===undefined) return '<span class="peq">-</span>';
  if(!Number(r.QTDANA)) return '<span class="peq">Sem análises</span>';
  return '<div>'+esc(r.ULTDH||'')+' '+tagDec(r.ULTDEC)+'</div>'
    +'<div class="peq">'+(r.ULTLIM!=null?'Limite '+brl(r.ULTLIM)+' · ':'')+r.QTDANA+' análise(s)</div>';
}

function render(){
  var rows = filtradas(), parc = {}, total = 0, html = [];
  rows.forEach(function(r){
    if(r.CODPARC) parc[r.CODPARC]=1;
    total += Number(r.VLRATUAL)||0;
    var sd = statusDe(r) === 'dir';
    var bl = semFlowEv(r), blc = bl ? ' aguarda' : '';
    var botoes = '<button class="btnclip" '+(r.CODPARC?'':'disabled ')+'onclick="abrir('+r._i+',\'Anx\')" title="Anexos e imagens do parceiro">&#x1F4CE; '+(Number(r.QTDANX)||0)+'</button> '
      +'<button class="btn'+blc+'" '+(r.CODPARC?'':'disabled ')+ocFlow(bl,'abrir('+r._i+')')+'>Analisar</button> ';
    if(PERFIL==='FIN'){
      botoes += '<button class="btn dir'+blc+'" '+((r.CODPARC && !sd)?'':'disabled ')+ocFlow(bl,'avaliarDiretoria('+r._i+')')+' title="Marca o parceiro para a diretoria avaliar">Avaliar diretoria</button> '
        +'<button class="btn lib'+blc+'" '+(sd?'disabled ':'')+ocFlow(bl,'liberarEvento('+r._i+')')+' title="'+(sd?'Aguardando a diretoria':'Libera o evento (igual ao Liberar da tela Liberação de Limites)')+'">Liberar</button>';
    } else {
      botoes += '<button class="btn dir'+blc+'" '+(r.CODPARC?'':'disabled ')+ocFlow(bl,'enviarFinanceiro('+r._i+')')+' title="Devolve o parceiro ao financeiro">Enviar pro Financeiro</button>';
    }
    html.push('<tr>'
      +'<td><span class="tag '+(sd?'dir':'warn')+'">'+(sd?'Pendente diretoria':'Pendente análise')+'</span></td>'
      +'<td>'+(r.NUFLOW ? '<b>'+esc(r.NUFLOW)+'</b>' : ((FLOW_EXIGE_NU && (r.FLOWST==='EM' || r.FLOWST==='RE')) ? '<span class="peq">aguardando Flow...</span>' : (r.FLOWST==='EM' ? '<span class="peq">abrindo...</span>' : '-')))+'</td>'
      +'<td>'+esc(r.DHSOLICIT)+'</td>'
      +'<td><span class="tag">'+esc(r.EVENTO)+'</span> '+esc(r.DESCEVENTO)+'</td>'
      +'<td>'+linkNota(r.NUNOTA)+'</td>'
      +'<td>'+(r.CODPARC?('<b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC)+'<div class="peq">'+esc(fmtCnpj(r.CGC_CPF))+'</div>'):'<span class="tag warn">sem parceiro</span>')+'</td>'
      +'<td>'+esc(r.APELIDO||'')+'</td>'
      +'<td class="num">'+brl(r.VLRATUAL)+'</td>'
      +'<td class="num">'+brl(r.LIMCRED)+'</td>'
      +'<td>'+celulaUltima(r)+'</td>'
      +'<td class="num">'+botoes+'</td>'
      +'</tr>');
  });
  gid('tbody').innerHTML = html.length ? html.join('') : '<tr><td colspan="11" class="vazio">Nenhuma liberação pendente no período.</td></tr>';
  gid('cntEv').textContent = rows.length;
  gid('kQtd').textContent = rows.length;
  gid('kParc').textContent = Object.keys(parc).length;
  gid('kVlr').textContent = brl(total);
}

/* ===================== FORMULÁRIO (cadastro + análise) ===================== */
// pre = 'm' (modal Analisar) ou 'n' (Nova análise): os ids dos campos levam o prefixo
function formHTML(pre){
  function inp(id, rot, cls, extra){ return '<div class="'+cls+'"><label>'+rot+'</label><input id="'+pre+id+'" '+(extra||'')+'></div>'; }
  function aux(id){ return '<div class="nomeaux" id="'+pre+'n'+id+'"></div>'; }
  return '<div class="sec">Cadastro do parceiro</div><div class="grid">'
    + inp('CODPARC','Cód. Parceiro','c3','readonly')
    + inp('NOMEPARC','Nome do parceiro','c6','maxlength="100"')
    + '<div class="c3"><label>Tipo de pessoa</label><select id="'+pre+'TIPPESSOA"><option value="F">Física</option><option value="J">Jurídica</option></select></div>'
    + inp('CGC_CPF','CNPJ / CPF','c4','maxlength="20"')
    + inp('IDENTINSCESTAD','Insc. Estadual / Identidade','c4','maxlength="20"')
    + inp('CEP','CEP','c4','maxlength="10"')
    + '<div class="c4"><label>Cód. Endereço</label><input id="'+pre+'CODEND" inputmode="numeric">'+aux('END')+'</div>'
    + '<div class="c4"><label>Cód. Bairro</label><input id="'+pre+'CODBAI" inputmode="numeric">'+aux('BAI')+'</div>'
    + '<div class="c4"><label>Cód. Cidade</label><input id="'+pre+'CODCID" inputmode="numeric">'+aux('CID')+'</div>'
    + inp('COMPLEMENTO','Complemento','c5','maxlength="60"')
    + inp('TELEFONE','Telefone','c3','maxlength="20"')
    + inp('EMAIL','E-mail','c4','maxlength="80"')
    + '</div>'
    + '<div class="sec">Análise de crédito <span class="peq" style="text-transform:none;letter-spacing:0">(o limite é gravado no cadastro e no histórico; as observações ficam somente no histórico)</span></div><div class="grid">'
    + inp('LIMANT','Limite anterior (R$)','c3','readonly')
    + inp('LIMCRED','Limite de crédito (R$)','c3','inputmode="decimal"')
    + '<div class="c3"><label>Decisão</label><select id="'+pre+'DECISAO"><option value="">-</option><option value="1">Aprovado</option><option value="2">Reprovado</option><option value="3">Encaminhado</option></select></div>'
    + inp('VLRSOLICIT','Valor solicitado (R$)','c3','readonly')
    + '<div class="c12" id="'+pre+'UltObsBox" style="display:none"><label id="'+pre+'UltObsLbl">Última observação</label><textarea id="'+pre+'UltObs" rows="3" readonly></textarea></div>'
    + '<div class="c12"><label>Observações da análise</label><textarea id="'+pre+'OBSERVACOES" rows="5"></textarea></div>'
    + '<div class="c12" id="'+pre+'ObsAntBox" style="display:none"><div class="aviso-hist">Cliente com histórico antigo, anterior à tela de análise de crédito. Observações que já estavam no cadastro do parceiro (somente leitura):</div><textarea id="'+pre+'OBSANT" rows="4" readonly></textarea></div>'
    + '</div>';
}

function initForm(pre){
  gid(pre==='m'?'mForm':'nForm').innerHTML = formHTML(pre);
  ['CODEND','CODBAI','CODCID'].forEach(function(c){ gid(pre+c).onblur = function(){ nomesEndereco(pre); }; });
}

function limparForm(pre){
  ['CODPARC','LIMANT','DECISAO','VLRSOLICIT','OBSERVACOES','OBSANT'].concat(CAMPOS_EDIT).forEach(function(c){ var e=gid(pre+c); if(e) e.value=''; });
  ['END','BAI','CID'].forEach(function(k){ gid(pre+'n'+k).textContent=''; });
  gid(pre+'ObsAntBox').style.display='none';
  gid(pre+'UltObsBox').style.display='none';
  if(ST[pre]) ST[pre].obsAnt='';
}

// Diretoria: só limite, observações e decisão são editáveis
function aplicarPerfilForm(pre){
  CAMPOS_EDIT.forEach(function(c){
    var liv = (PERFIL==='FIN') || c==='LIMCRED' || c==='OBSERVACOES', e = gid(pre+c);
    if(e.tagName==='SELECT') e.disabled = !liv; else e.readOnly = !liv;
  });
}

function carregarUltObs(pre, cod){
  var box = gid(pre+'UltObsBox'); if(!box) return;
  var sql = "SELECT * FROM (SELECT TO_CHAR(A.DHREG,'DD/MM/YYYY HH24:MI') AS DHREG, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, A.ETAPA, "+PARECER_SQL('A.PARECER')
    +" FROM AD_ANALISECRED A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU WHERE A.CODPARC = "+cod+" AND A.ACAO = '1' AND A.PARECER IS NOT NULL ORDER BY A.NUANALISE DESC) WHERE ROWNUM = 1";
  execSQL(sql, function(rows){
    if(!ST[pre] || ST[pre].cod !== cod) return;
    var r = rows[0], txt = r ? parecerDe(r).trim() : '';
    if(!txt){ box.style.display = 'none'; return; }
    gid(pre+'UltObsLbl').textContent = 'Última observação - '+(ETAPAS[String(r.ETAPA)]||'')+' ('+(r.NOMEUSU||'')+', '+r.DHREG+')';
    gid(pre+'UltObs').value = txt; box.style.display = 'block';
  }, function(){ box.style.display = 'none'; });
}

function carregarCadastro(pre, cod, cb){
  ST[pre].cod = cod;
  var sql = "SELECT CODPARC, "+TXT('NOMEPARC',100)+" AS NOMEPARC, "+TXT('CGC_CPF',20)+" AS CGC_CPF,"
    +" TIPPESSOA, "+TXT('IDENTINSCESTAD',20)+" AS IDENTINSCESTAD, "+TXT('CEP',10)+" AS CEP,"
    +" CODEND, "+TXT('COMPLEMENTO',60)+" AS COMPLEMENTO, CODBAI, CODCID,"
    +" "+TXT('TELEFONE',20)+" AS TELEFONE, "+TXT('EMAIL',80)+" AS EMAIL, LIMCRED,"
    +" "+TXTNL('OBSERVACOES',OBS_MAX)+" AS OBSERVACOES, LENGTH(OBSERVACOES) AS OBSLEN"
    +" FROM TGFPAR WHERE CODPARC = "+cod;
  execSQL(sql, function(rows){
    var msg = gid(pre==='m'?'mMsg':'nMsg');
    if(!rows.length){ msg.textContent='Parceiro não encontrado.'; msg.className='msg err'; return; }
    preencherForm(pre, rows[0]); nomesEndereco(pre); carregarUltObs(pre, cod);
    if(cb) cb(rows[0]);
  });
}

function preencherForm(pre, d){
  ['CODPARC'].concat(CAMPOS_EDIT).forEach(function(c){
    var v = d[c]; if(v==null) v='';
    if(c==='LIMCRED' && v!=='') v = fmtNumBR(v);
    gid(pre+c).value = v;
  });
  var lim = (d.LIMCRED==null || d.LIMCRED==='') ? null : Number(d.LIMCRED);
  ST[pre].limAnt = lim;
  gid(pre+'LIMANT').value = (lim==null) ? '' : fmtNumBR(lim);
  gid(pre+'DECISAO').value = '';
  gid(pre+'VLRSOLICIT').value = (ST[pre].sol && ST[pre].sol.VLRATUAL!=null) ? fmtNumBR(ST[pre].sol.VLRATUAL) : '';
  gid(pre+'OBSERVACOES').value = '';
  var ant = nl(d.OBSERVACOES||'').trim();
  if(ant && Number(d.OBSLEN) > OBS_MAX) ant += '\n[...] texto completo no cadastro do parceiro.';
  ST[pre].obsAnt = ant;
  gid(pre+'OBSANT').value = ant;
  gid(pre+'ObsAntBox').style.display = ant ? 'block' : 'none';
  aplicarPerfilForm(pre);
  renderTimeline(pre);
}

function nomeAux(tab, colCod, colNome, cod, alvo){
  var n = parseInt(cod,10);
  if(!n){ gid(alvo).textContent=''; return; }
  execSQL("SELECT "+TXT(colNome,100)+" AS NOME FROM "+tab+" WHERE "+colCod+" = "+n,
    function(rows){ gid(alvo).textContent = rows.length ? rows[0].NOME : '(código não encontrado)'; },
    function(){ gid(alvo).textContent=''; });
}
function nomesEndereco(pre){
  nomeAux('TSIEND','CODEND','NOMEEND',gid(pre+'CODEND').value,pre+'nEND');
  nomeAux('TSIBAI','CODBAI','NOMEBAI',gid(pre+'CODBAI').value,pre+'nBAI');
  nomeAux('TSICID','CODCID','NOMECID',gid(pre+'CODCID').value,pre+'nCID');
}

function valorCampo(pre, c){
  var v = gid(pre+c).value.trim();
  if(CAMPOS_NUMERICOS[c]){
    if(v==='') return '';
    if(c==='LIMCRED') v = v.replace(/\./g,'').replace(',','.');
    if(isNaN(Number(v))) throw new Error('Valor numérico inválido em '+c);
    return String(Number(v));
  }
  return v;
}

/* Salva o cadastro (TGFPAR) e registra a análise no histórico (AD_ANALISECRED).
   LIMNOVO = LIMCRED gravado no parceiro. PARECER = observações da análise (NÃO altera TGFPAR.OBSERVACOES, que fica como histórico antigo). */
function salvarAnalise(pre, opts){
  opts = opts || {};
  if(typeof FIN_OK !== 'undefined' && !FIN_OK){ toast(FIN_MSG); return; }
  var st = ST[pre]; if(!st || !st.cod) return;
  var msg = gid(pre==='m'?'mMsg':'nMsg'), btn = gid(pre==='m'?'btnSalvar':'btnNSalvar'), btn2 = gid(pre==='m'?'btnSalvarEnv':'btnNSalvarEnv');
  if(btn.disabled) return;   // evita gravar duas vezes no historico com clique duplo
  function erro(t){ msg.textContent=t; msg.className='msg err'; }
  var cod = st.cod, dados = {};
  try{
    if(PERFIL==='FIN'){
      CAMPOS_EDIT.forEach(function(c){ dados[c] = valorCampo(pre,c); });
      if(st.req && String(st.req.TIPO)==='4' && st.grupoAnt!=null){
        var gv = gid('mGRUPO').value.trim(); if(gv !== st.grupoAnt) dados.AD_GRUPOEMP = gv;
      }
      if(!gid(pre+'NOMEPARC').value.trim()) return erro('Informe o nome do parceiro.');
    } else {
      dados.LIMCRED = valorCampo(pre,'LIMCRED');
    }
  }catch(e){ return erro(e.message); }
  var dec = gid(pre+'DECISAO').value;
  if(PERFIL==='DIR' && !dec) return erro('Informe a decisão (Aprovado, Reprovado ou Encaminhado).');
  var limNovo = dados.LIMCRED;
  var parecer = gid(pre+'OBSERVACOES').value.trim();
  if(PERFIL==='DIR' && !parecer) return erro('Escreva a observação da análise da diretoria.');
  var fila = lerFila(pre), descBase = (gid('axD_'+pre) ? gid('axD_'+pre).value : '') || '';
  btn.disabled = true; if(btn2) btn2.disabled = true; msg.textContent = 'Salvando...'; msg.className = 'msg';
  function concluir(aviso){
    msg.textContent = 'Análise salva no cadastro e no histórico.'+(aviso?' '+aviso:''); msg.className = 'msg '+(aviso?'err':'ok');
    toast('Parceiro '+cod+' atualizado e análise registrada.');
    st.limAnt = (limNovo==='' ? null : Number(limNovo));
    gid(pre+'LIMANT').value = (st.limAnt==null ? '' : fmtNumBR(st.limAnt));
    nomesEndereco(pre);
    carregarUltObs(pre, cod);
    gid(pre+'OBSERVACOES').value = '';
    limparFila(pre);
    axCarregar(pre, cod); carregarTimeline(pre, cod); HIST_CARREGADO = false; carregar();
    btn.disabled = false; if(btn2) btn2.disabled = false;
    if(pre==='m' && !aviso) fechar();   // popout fecha apos salvar (com aviso/erro de anexo, fica aberto para o usuario ler)
  }
  var concluirBase = concluir;
  concluir = function(aviso){
    salvarRetornoReq(st, function(av){
      posEnvio(function(avE){ concluirBase([aviso, av, avE].filter(Boolean).join(' ')); });
    });
  };
  // "Salvar e enviar": depois de gravar a analise, financeiro marca o parceiro para a diretoria (AD_AVADIRETORIA = 1)
  // e a diretoria devolve ao financeiro (AD_AVADIRETORIA = 2), sem pedir confirmacao.
  function posEnvio(cb){
    if(opts.enviar==='DIR' && PERFIL==='FIN'){
      msg.textContent = 'Enviando para a diretoria...'; msg.className = 'msg';
      var lim = (limNovo==='' || limNovo==null) ? '' : Number(limNovo);
      gravarParceiro(cod, {AD_AVADIRETORIA:'1'}, function(){
        registrarAnalise({CODPARC:cod, ACAO:'2', DECISAO:'3', NUNOTA: st.sol ? st.sol.NUNOTA : '', EVENTO: st.sol ? st.sol.EVENTO : '',
          VLRSOLICIT: st.sol ? Number(st.sol.VLRATUAL) : '', LIMANT:lim, LIMNOVO:lim, PARECER:'Enviado para avaliação da diretoria.'});
        toast('Parceiro '+cod+' enviado para a diretoria.');
        if(pre==='n' || st.criaSolFin){ criarSolFinanceiro(cod, parecer, cb); } else { cb(''); }   // aba Nova analise: abre tambem a solicitacao (Flow vai direto para a diretoria)
      }, function(m){ cb('Análise salva, mas NÃO foi possível enviar para a diretoria: '+m); });
    } else if(opts.enviar==='FIN' && PERFIL==='DIR'){
      msg.textContent = 'Enviando para o financeiro...'; msg.className = 'msg';
      enviarFinanceiroCod(cod, st.sol, true, function(av){ cb(av); });
    } else { cb(''); }
  }
  gravarParceiro(cod, dados, function(){
    registrarAnalise({
      CODPARC:cod, ACAO:'1', DECISAO:dec,
      NUNOTA: st.sol ? st.sol.NUNOTA : '', EVENTO: st.sol ? st.sol.EVENTO : '',
      VLRSOLICIT: st.sol ? Number(st.sol.VLRATUAL) : '',
      LIMANT: (st.limAnt==null ? '' : st.limAnt), LIMNOVO: limNovo, PARECER: parecer
    }, function(){
      if(!fila.length){ concluir(''); return; }
      msg.textContent = 'Enviando anexos...';
      // descobre o NUANALISE recém-criado para vincular os anexos a ele
      execSQL("SELECT MAX(NUANALISE) AS NU FROM "+ENTIDADE_ANALISE+" WHERE CODPARC = "+cod+(CODUSU_LOGADO ? " AND CODUSU = "+CODUSU_LOGADO : ""), function(rows){
        var nu = rows[0] && rows[0].NU;
        if(!nu){ concluir('Atenção: não localizei a análise para anexar os arquivos. Use "Anexar nesta análise" no Histórico.'); return; }
        enviarLote(nu, fila, function(a){ return descBase || a.name; }).then(function(r){
          concluir(r.falhas.length ? 'Falha ao anexar: '+r.falhas.join(' | ') : '');
        });
      }, function(m){ concluir('Atenção: anexos não enviados ('+m+').'); });
    }, function(m){
      msg.textContent = 'Cadastro salvo, mas o histórico NÃO foi gravado: '+m; msg.className = 'msg err';
      btn.disabled = false; if(btn2) btn2.disabled = false;
    });
  }, function(m){ erro(m); btn.disabled = false; if(btn2) btn2.disabled = false; });
}

/* Solicitacao do financeiro (AD_CADANALISE.TIPO = 6): criada ao enviar uma analise da aba Nova analise para a diretoria.
   O script do Flow reserva a solicitacao (NUFLOW) e a tarefa nasce direto em "Analisa e decide". Nao duplica se ja houver uma aberta do parceiro. */
function criarSolFinanceiro(cod, obs, cb){
  execSQL("SELECT COUNT(*) AS N FROM "+ENT_SOL+" WHERE TIPO = 6 AND CODPARC = "+cod+" AND (STATUS IS NULL OR STATUS IN ('1','2','4'))", function(rs){
    if(rs[0] && Number(rs[0].N) > 0){ cb(''); return; }
    var texto = String(obs||'').trim() || 'Análise aberta pelo financeiro.';
    dsSave(ENT_SOL, 'NUREG', null, {CODUSU:CODUSU_LOGADO, DTSOLICIT:agoraBR(), TIPO:6, STATUS:'1', CODPARC:cod, OBSERVACAO:texto.substr(0,3000)}, true,
      function(){ toast('Solicitação do financeiro criada. A tarefa no Flow aparece em alguns minutos.'); if(TELA_LIMITE) limAvisoAberta(); cb(''); },
      function(m){ cb('Enviado à diretoria, mas a solicitação do financeiro NÃO foi criada (sem tarefa no Flow): '+m); });
  }, function(m){ cb('Enviado à diretoria, mas não consegui conferir/criar a solicitação do financeiro: '+m); });
}

// Retorno ao vendedor (AD_CADANALISE) gravado junto com a análise, quando o popout veio de uma solicitação
function salvarRetornoReq(st, cb){
  var box = gid('mRetBox');
  if(!st.req || PERFIL!=='FIN' || !box || box.style.display==='none'){ cb(''); return; }
  var txt = gid('mRetObs').value.trim(), stt = gid('mRetStatus').value;
  if(!txt && stt === String(st.req.STATUS||'1')){ cb(''); return; }
  enviarMsgFin(st.req, txt, stt, '', function(){
    gid('mRetObs').value = ''; gid('mRetStatus').value = String(st.req.STATUS||'1');
    gid('mResumo').innerHTML = resumoReq(st.req);
    convCarregar(st.req, 'mConv'); carregarSol(); cb('');
  }, function(m){ cb('Mensagem ao vendedor NÃO gravada: '+m); });
}
// Envia so a mensagem ao vendedor, sem salvar a analise do parceiro
function enviarMsgPopout(){
  var req = ST.m && ST.m.req; if(!req || PERFIL!=='FIN') return;
  var msg = gid('mMsg'), btn = gid('mRetEnviar');
  btn.disabled = true; msg.textContent = 'Enviando...'; msg.className = 'msg';
  enviarMsgFin(req, gid('mRetObs').value, gid('mRetStatus').value, '', function(){
    gid('mRetObs').value = ''; gid('mRetStatus').value = String(req.STATUS||'1');
    gid('mResumo').innerHTML = resumoReq(req);
    convCarregar(req, 'mConv'); carregarSol();
    msg.textContent = 'Mensagem enviada ao vendedor.'; msg.className = 'msg ok'; btn.disabled = false;
    if(String(req.STATUS)==='3'){ toast('Solicitação #'+req.NUREG+' finalizada.'); fechar(); }
  }, function(m){ msg.textContent = m; msg.className = 'msg err'; btn.disabled = false; });
}

/* ===================== CONVERSA DA SOLICITACAO (AD_CADANALISEMSG) ===================== */
var ENT_MSG = 'AD_CADANALISEMSG';
var MSG_MAX = 3900;
var STATUS_AUTO = {'1':'Solicitação reaberta.','3':'Solicitação finalizada.','4':'Solicitação em andamento.'};
function chunkMsg(col, ini){
  return "REPLACE(REPLACE(REPLACE(DBMS_LOB.SUBSTR("+col+",1000,"+ini+"),CHR(13),''),CHR(10),'~NL~'),CHR(9),' ')";
}
function convSQL(nureg){
  return "SELECT M.NUMSG, TO_CHAR(M.DHMSG,'DD/MM/YYYY HH24:MI') AS DH, M.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, M.ORIGEM, M.STATUSNOVO,"
    +" "+chunkMsg('M.MENSAGEM',1)+" AS M1, "+chunkMsg('M.MENSAGEM',1001)+" AS M2, "+chunkMsg('M.MENSAGEM',2001)+" AS M3, "+chunkMsg('M.MENSAGEM',3001)+" AS M4"
    +" FROM "+ENT_MSG+" M LEFT JOIN TSIUSU U ON U.CODUSU = M.CODUSU WHERE M.NUREG = "+parseInt(nureg,10)+" ORDER BY M.NUMSG";
}
// Itens vindos do modelo antigo (texto emendado em OBSERVACAO / OBSERVACAOFIN), para nao perder o que ja existe
function convLegado(req, temMsgFin){
  var itens = [], obs = nl(req.OBSERVACAO||'').trim();
  var partes = obs.split(/\n*--- Resposta do vendedor \(([^)]*)\) ---\n/);
  if(partes[0]) itens.push({origem:'1', nome:req.NOMEUSU||'', dh:req.DTSOLICIT||'', txt:partes[0]});
  if(!temMsgFin && req.OBSERVACAOFIN) itens.push({origem:'2', nome:'Financeiro', dh:'', txt:nl(req.OBSERVACAOFIN)});
  for(var i=1;i<partes.length;i+=2){
    var h = String(partes[i]||''), k = h.lastIndexOf(', ');
    itens.push({origem:'1', nome:(k>=0 ? h.substr(0,k) : h), dh:(k>=0 ? h.substr(k+2) : ''), txt:String(partes[i+1]||'')});
  }
  return itens;
}
function convBalao(it){
  var v = String(it.origem)==='1';
  var sn = it.statusnovo ? ' <span class="tag '+(String(it.statusnovo)==='3'?'ok':(String(it.statusnovo)==='2'?'warn':'inf'))+'">Status: '+esc(STATUS_SOL[String(it.statusnovo)]||it.statusnovo)+'</span>' : '';
  return '<div class="bal '+(v?'v':'f')+'"><div class="bal-h"><b>'+esc(it.nome||(v?'Vendedor':'Financeiro'))+'</b><span>'+(v?'Vendedor':'Financeiro')+'</span>'
    +(it.dh ? '<span>'+esc(it.dh)+'</span>' : '')+sn+'</div><div class="bal-t">'+esc(it.txt||'')+'</div></div>';
}
function convRender(box, req, rows){
  var msgs = (rows||[]).map(function(m){
    return {origem:String(m.ORIGEM||'1'), nome:m.NOMEUSU||'', dh:m.DH||'', statusnovo:m.STATUSNOVO, txt:nl((m.M1||'')+(m.M2||'')+(m.M3||'')+(m.M4||''))};
  });
  var temFin = msgs.some(function(m){ return m.origem==='2'; });
  var itens = convLegado(req, temFin).concat(msgs);
  var html = itens.map(convBalao).join('');
  if(!msgs.length && String(req.STATUS||'1')==='1' && !temFin && !req.OBSERVACAOFIN) html += '<div class="conv-vazio">Aguardando o retorno do financeiro.</div>';
  box.innerHTML = html || '<div class="conv-vazio">Sem mensagens.</div>';
  box.scrollTop = box.scrollHeight;
}
function convCarregar(req, boxId, cb){
  var box = gid(boxId); if(!box || !req) return;
  box.innerHTML = '<div class="conv-vazio">Carregando conversa...</div>';
  execSQL(convSQL(req.NUREG), function(rows){ convRender(box, req, rows); if(cb) cb(rows); }, function(m){
    convRender(box, req, []);
    box.insertAdjacentHTML('beforeend', '<div class="conv-vazio">Mensagens indisponíveis (tabela '+ENT_MSG+'): '+esc(m)+'</div>');
  });
}
// Grava a mensagem em AD_CADANALISEMSG e atualiza o STATUS da solicitação (financeiro tambem mantem OBSERVACAOFIN com a ultima mensagem)
function convEnviar(req, origem, txt, novoStatus, extra, ok, err){
  var nureg = parseInt(req.NUREG,10);
  var dados = {NUREG:nureg, DHMSG:agoraBR(), CODUSU:CODUSU_LOGADO, ORIGEM:parseInt(origem,10), MENSAGEM:txt, STATUSNOVO:parseInt(novoStatus,10)};
  dsSave(ENT_MSG, 'NUMSG', null, dados, false, function(){
    var upd = {STATUS:String(novoStatus)};
    if(String(origem)==='2'){ upd.OBSERVACAOFIN = txt; }
    if(extra) Object.keys(extra).forEach(function(k){ upd[k] = extra[k]; });
    dsSave(ENT_SOL, 'NUREG', {NUREG:nureg}, upd, false, function(){
      req.STATUS = String(novoStatus);
      if(upd.OBSERVACAOFIN!=null) req.OBSERVACAOFIN = upd.OBSERVACAOFIN;
      if(extra && extra.CODPARC) req.CODPARC = extra.CODPARC;
      ok();
    }, function(m){ err('A mensagem foi gravada, mas o status não foi atualizado: '+m); });
  }, function(m){ err('Não foi possível gravar a mensagem: '+m); });
}
// Mensagem do financeiro: regras de texto/status
function enviarMsgFin(req, txt, stt, cod, ok, err){
  txt = String(txt||'').trim(); stt = String(stt||'1');
  if(TELA_LIMITE && stt==='3'){ limAvisoFinalizar(req); return err('Não é possível finalizar por esta tela. Finalize na Lista de Tarefas.'); }
  var atual = String(req.STATUS||'1'), mudou = (stt !== atual);
  if(!txt && !cod && !mudou) return err('Escreva a mensagem ao vendedor.');
  if(stt==='2' && !txt) return err('Para deixar a solicitação Pendente, escreva o que o vendedor precisa enviar.');
  if(cod && txt.indexOf(String(cod))<0) txt = 'Parceiro cadastrado - código '+cod+'.'+(txt ? '\n'+txt : '');
  if(!txt) txt = STATUS_AUTO[stt] || 'Status alterado.';
  if(txt.length > MSG_MAX) return err('Mensagem muito longa (máximo '+MSG_MAX+' caracteres).');
  convEnviar(req, '2', txt, stt, cod ? {CODPARC:cod} : null, ok, err);
}

/* ===================== MODAL ANALISAR ===================== */
function mAba(a){
  ['Cad','Anx','Img','Pag','His'].forEach(function(k){
    gid('p'+k).className = 'pane'+(k===a?' act':'');
    gid('aba'+k).className = 'aba'+(k===a?' act':'');
  });
  gid('mFoot').style.display = (a==='Cad' || a==='Anx') ? '' : 'none';
  if(a==='Img') axRenderGaleria('m');
  if(a==='Pag') pagCarregar(false);
}

function abrir(i, aba){ abrirEv(i, aba); }
function abrirEvOrig(i, aba){
  var r = LINHAS[i]; if(!r || !r.CODPARC) return;
  abrirModal({cod:parseInt(r.CODPARC,10), nome:r.NOMEPARC, sol:r, req:null, aba:aba, ult:r.ULTDEC,
    resumo:'<div><small>Evento</small>'+esc(r.EVENTO)+' - '+esc(r.DESCEVENTO)+'</div>'
      +(r.NUFLOW ? '<div><small>Nro. Solicitação (Flow)</small><b>'+esc(r.NUFLOW)+'</b></div>' : '')
      +'<div><small>Solicitação</small>'+esc(r.DHSOLICIT)+'</div>'
      +'<div><small>Nro. Único Nota</small>'+linkNota(r.NUNOTA)+'</div>'
      +'<div><small>Vendedor</small>'+esc(r.APELIDO||'-')+'</div>'
      +'<div><small>Valor solicitado</small><b>'+brl(r.VLRATUAL)+'</b></div>'});
}
/* ===== Trava: so analisa a solicitacao quem ja assumiu a tarefa dela no Sankhya Flow =====
   Consulta ListaTarefaSP.getTasks com o filtro "myTasks" (Minhas tarefas, modulo /workflow).
   Libera se o NUFLOW da solicitacao estiver entre as tarefas atribuidas ao usuario; senao bloqueia.
   Se a consulta falhar, NAO bloqueia (fail-open). Desligar: FLOW_TRAVA = false. Vale para financeiro e diretoria. */
var FLOW_TRAVA = true;
var FLOW_EXIGE_NU = true;       // true: sem numero de solicitacao (tarefa ainda nao criada no Flow) bloqueia analisar/abrir/avaliar diretoria/liberar
var FLOW_BOTAO_CRIAR = false;   // desligado: a tarefa nasce pelo inicio Temporal (script 08); religue so se voltar a abrir pela tela
function flowTarefaMinha(nuflow, cb){
  var body = {serviceName:'ListaTarefaSP.getTasks', requestBody:{
    clientEventList:{clientEvent:[{$:'br.com.sankhya.workflow.listatarefa.necessita.variavel.inicializacao'}]},
    param:{filters:[{type:'myTasks', qtdDaysTaskFinished:0, configurations:{order:'DhCriacaoAsc'}}]}
  }};
  fetch('/workflow/service.sbr?serviceName=ListaTarefaSP.getTasks&application=ListaTarefa&outputType=json&preventTransform=false&resourceID=br.com.sankhya.workflow.listatarefa&vss=1', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  }).then(function(r){return r.text();}).then(function(t){
    var j; try{ j = JSON.parse(t); }catch(e){ console.log('[flow] retorno cru:', t); throw new Error('retorno invalido'); }
    if(String(j.status)!=='1') throw new Error(msgServidor(j)||('status '+j.status));
    var lista = (j.responseBody && j.responseBody.list) || [], minhas = [], achou = false;
    lista.forEach(function(g){ (g.tasks||[]).forEach(function(tk){
      minhas.push(String(tk.processInstanceId));
      if(String(tk.processInstanceId)===String(nuflow)) achou = true;
    }); });
    console.log('[flow] minhas tarefas (instancias):', minhas.join(', ')||'nenhuma', '| NUFLOW', nuflow, '| atribuida a mim:', achou);
    cb(achou);
  }).catch(function(e){ console.log('[flow] trava nao verificada:', e, e && e.message); cb(true); });
}
/* Sem nro de solicitacao = a tarefa ainda nao nasceu no Flow (o inicio Temporal cria a cada poucos minutos). */
function semFlowSol(r){ return FLOW_EXIGE_NU && !r.NUFLOW; }
/* Evento: bloqueia so quando ja esta registrado na AD_FLOWLIB e aguardando a tarefa (FLOWST EM/RE).
   FLOWST NOVO = evento antigo, nunca registrado (anterior a trigger): nao ficaria pronto nunca, entao nao trava. */
function semFlowEv(r){ return FLOW_EXIGE_NU && !r.NUFLOW && (r.FLOWST==='EM' || r.FLOWST==='RE'); }
function ocFlow(bl, call){ return 'onclick="'+(bl ? 'flowAvisoAguarde()' : call)+'"'; }
function flowAvisoAguarde(){
  gid('flowAvisoTit').textContent = 'Tarefa do Flow ainda não aberta';
  gid('flowAvisoTxt').innerHTML = 'Ainda não foi aberta a tarefa no Flow para esta solicitação.<br><br>Espere alguns minutos (a tarefa é criada automaticamente) e clique em <b>Atualizar</b>.';
  gid('ovFlowAviso').style.display = 'flex';
}
function flowAvisoNaoAtribuida(nuflow){
  gid('flowAvisoTit').textContent = 'Tarefa do Flow não atribuída';
  gid('flowAvisoTxt').innerHTML = 'Esta solicitação é a tarefa nº <b>'+esc(nuflow)+'</b> do Sankhya Flow e ela não está atribuída a você.<br><br>Na Lista de Tarefas, selecione a tarefa nº <b>'+esc(nuflow)+'</b> e atribua-a a você antes de analisar.';
  gid('ovFlowAviso').style.display = 'flex';
}
/* Fallback: solicitação sem tarefa no Flow (vendedor sem sessão do Flow). Cria agora, com a sessão do financeiro. */
function criarTarefaReq(i){
  var r = SOLS[i]; if(!r || r.NUFLOW) return;
  toast('Abrindo a tarefa no Flow...');
  flowStart(function(id){
    dsSaveEnt(ENT_SOL, ['NUREG','NUFLOW'], {NUREG:String(r.NUREG)}, {NUFLOW:String(id)}, function(){
      toast('Tarefa aberta no Flow: nº '+id+'. Atribua-a a você para analisar.'); carregarSol();
    }, function(m){ toast('A tarefa abriu (nº '+id+') mas não consegui gravar o número: '+m); });
  }, function(){ toast('Não foi possível abrir a tarefa. Abra a Lista de Tarefas do Flow e tente de novo.'); });
}

function abrirReq(i, aba){
  var r = SOLS[i]; if(!r) return;
  if(!aba && semFlowSol(r)){ flowAvisoAguarde(); return; }
  if(aba || !FLOW_TRAVA || !r.NUFLOW){ abrirReqObj(r, aba); return; }
  flowTarefaMinha(r.NUFLOW, function(minha){
    if(!minha){ flowAvisoNaoAtribuida(r.NUFLOW); return; }
    abrirReqObj(r);
  });
}

/* ===== Abertura automatica das tarefas dos eventos no Sankhya Flow (so perfil financeiro) =====
   Ao carregar a lista, cada evento (NUCHAVE + EVENTO) sem tarefa ganha uma. A linha em AD_FLOWLIB e gravada ANTES
   (chave primaria impede duplicidade se duas pessoas abrirem a tela); depois chama o startProcess e grava o NUFLOW.
   Tudo em sequencia (uma chamada por vez). Falha de um evento nao trava a tela: ele e tentado de novo apos 10 minutos.
   Desligado por padrao (FLOW_EVENTOS = false): o certo e criar a tarefa no momento do evento, sem depender de tela aberta. */
var FLOW_EVENTOS = false, FLOW_EV_LIMITE = 20, FLOW_EV_BUSY = false, FLOW_CODPRN = 6;
function dsSaveEnt(ent, campos, pkObj, dados, ok, err){
  var values = {}; campos.forEach(function(c,i){ if(dados[c]!==undefined) values[String(i)] = dados[c]; });
  var rec = {values:values}; if(pkObj) rec.pk = pkObj;
  var body = {serviceName:'DatasetSP.save', requestBody:{entityName:ent, standAlone:false, fields:campos, records:[rec]}};
  fetch('/mge/service.sbr?serviceName=DatasetSP.save&outputType=json', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  }).then(function(r){return r.text();}).then(function(t){
    var j; try{ j = JSON.parse(t); }catch(e){ throw new Error('Retorno inválido do servidor'); }
    if(String(j.status)!=='1') throw new Error(msgServidor(j)||'O Sankhya recusou a gravação');
    ok(j);
  }).catch(function(e){ err(e.message||String(e)); });
}
function flowStart(cb, falha){
  var body = {serviceName:'ListaTarefaSP.startProcess', requestBody:{
    param:{codPrn:FLOW_CODPRN},
    clientEventList:{clientEvent:[{$:'br.com.sankhya.workflow.listatarefa.necessita.variavel.inicializacao'}]}
  }};
  fetch('/workflow/service.sbr?serviceName=ListaTarefaSP.startProcess&application=ListaTarefa&outputType=json&preventTransform=false&resourceID=br.com.sankhya.workflow.listatarefa&vss=1', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  }).then(function(r){return r.text();}).then(function(t){
    var j; try{ j = JSON.parse(t); }catch(e){ throw new Error('retorno invalido'); }
    if(String(j.status)!=='1') throw new Error(msgServidor(j)||'recusado');
    var id = j.responseBody && j.responseBody.IDINSTPRN;
    if(!id) throw new Error('sem IDINSTPRN');
    cb(parseInt(id,10));
  }).catch(function(e){ console.log('[flow] nao abriu a tarefa:', e); falha(); });
}
function flowEventos(){
  if(!FLOW_EVENTOS || !FLOWLIB_OK || PERFIL!=='FIN' || FLOW_EV_BUSY) return;
  var vistos = {}, fila = [];
  LINHAS.forEach(function(r){
    var nu = parseInt(r.NUCHAVE,10), ev = parseInt(r.EVENTO,10);
    if(!nu || !ev || (r.FLOWST!=='NOVO' && r.FLOWST!=='RE')) return;
    var k = nu+'|'+ev; if(vistos[k]) return; vistos[k] = 1;
    if(fila.length < FLOW_EV_LIMITE) fila.push({nu:nu, ev:ev, novo:(r.FLOWST==='NOVO')});
  });
  if(!fila.length) return;
  FLOW_EV_BUSY = true;
  var criadas = 0;
  function fim(){
    FLOW_EV_BUSY = false;
    if(criadas){ toast(criadas+' tarefa(s) aberta(s) no Sankhya Flow.'); carregarEv(); }
  }
  function proximo(){
    var it = fila.shift(); if(!it){ fim(); return; }
    execSQL("SELECT MAX(TABELA) AS TAB FROM TSILIB WHERE NUCHAVE = "+it.nu+" AND EVENTO = "+it.ev, function(rows){
      var tab = (rows[0] && rows[0].TAB) || 'TGFCAB', pk = {NUCHAVE:it.nu, TABELA:tab, EVENTO:it.ev};
      function abrirTarefa(){
        flowStart(function(id){
          dsSaveEnt('AD_FLOWLIB', ['NUCHAVE','TABELA','EVENTO','NUFLOW'], pk, {NUFLOW:id}, function(){ criadas++; proximo(); },
            function(m){ console.log('[flow] tarefa '+id+' aberta, NUFLOW nao gravado:', m); proximo(); });
        }, proximo);
      }
      if(!it.novo){ abrirTarefa(); return; }
      dsSaveEnt('AD_FLOWLIB', ['NUCHAVE','TABELA','EVENTO'], null, {NUCHAVE:it.nu, TABELA:tab, EVENTO:it.ev}, abrirTarefa,
        function(m){ console.log('[flow] evento '+it.nu+'/'+it.ev+' ja reservado por outra sessao ou erro:', m); proximo(); });
    }, function(){ proximo(); });
  }
  proximo();
}
function abrirEv(i, aba){
  var r = LINHAS[i]; if(!r || !r.CODPARC) return;
  if(!aba && semFlowEv(r)){ flowAvisoAguarde(); return; }
  if(aba || !FLOW_TRAVA || !r.NUFLOW){ abrirEvOrig(i, aba); return; }
  flowTarefaMinha(r.NUFLOW, function(minha){
    if(!minha){ flowAvisoNaoAtribuida(r.NUFLOW); return; }
    abrirEvOrig(i);
  });
}
function abrirReqObj(r, aba){
  if(!r.CODPARC){ abrirReqSemParceiro(r); return; }
  abrirModal({cod:parseInt(r.CODPARC,10), nome:r.NOMEPARC, sol:null, req:r, aba:aba, resumo:resumoReq(r)});
}
function tagStatusSol(s){
  s = String(s||'1');
  return '<span class="tag '+(s==='3'?'ok':(s==='2'?'warn':'inf'))+'">'+esc(STATUS_SOL[s]||s)+'</span>';
}
function fmtCel(v){ var d=String(v==null?'':v).replace(/\D/g,''); if(d.length===11) return '('+d.substr(0,2)+') '+d.substr(2,5)+'-'+d.substr(7); if(d.length===10) return '('+d.substr(0,2)+') '+d.substr(2,4)+'-'+d.substr(6); return String(v==null?'':v); }
function resumoReq(r){
  return '<div><small>Tipo</small><b>'+esc(TIPOS[String(r.TIPO)]||r.TIPO||'')+'</b></div>'
    +'<div><small>Solicitante</small>'+esc(r.NOMEUSU||('usuário '+(r.CODUSU||'')))+'</div>'
    +'<div><small>Solicitação</small>'+esc(r.DTSOLICIT||'')+'</div>'
    +'<div><small>Status</small>'+tagStatusSol(r.STATUS)+'</div>'
    +(r.NUFLOW ? '<div><small>Nro. Solicitação (Flow)</small><b>'+esc(r.NUFLOW)+'</b></div>' : '')
    +((r.EMAILCONT||r.CELCONT) ? '<div><small>E-mail</small>'+esc(r.EMAILCONT||'-')+'</div><div><small>Celular</small>'+esc(fmtCel(r.CELCONT)||'-')+'</div>' : '')
    +'<div style="flex-basis:100%"><small>Observação do vendedor</small><div style="white-space:pre-wrap">'+esc(nl(r.OBSERVACAO||'')||'-')+'</div></div>';
}
function prepararRetorno(req){
  var box = gid('mRetBox'), gb = gid('mGrupoBox');
  box.style.display = (req && PERFIL==='FIN') ? 'block' : 'none';
  gid('mReqObsBox').style.display = req ? 'block' : 'none';
  if(req) convCarregar(req, 'mConv');
  gb.style.display = (req && PERFIL==='FIN' && String(req.TIPO)==='4') ? 'block' : 'none';
  if(req){ gid('mRetObs').value = ''; gid('mRetStatus').value = String(req.STATUS||'1'); }
  if(gb.style.display === 'block'){
    gid('mGRUPO').value = ''; ST.m.grupoAnt = null; gid('mGrupoAviso').textContent = 'Informe o grupo de empresa em que o parceiro será incluído.';
    execSQL("SELECT TO_CHAR(AD_GRUPOEMP) AS G FROM TGFPAR WHERE CODPARC = "+ST.m.cod, function(rows){
      var g = (rows[0] && rows[0].G!=null) ? String(rows[0].G) : '';
      gid('mGRUPO').value = g; ST.m.grupoAnt = g;
    }, function(m){ gid('mGrupoAviso').textContent = 'Não consegui ler o campo AD_GRUPOEMP: '+m; });
  }
}
function abrirModal(o){
  var cod = o.cod;
  ST.m = {cod:cod, sol:o.sol, req:o.req, limAnt:null, tlBox:'mTL', criaSolFin:!!o.criaSolFin};
  AX.m = {cod:cod, nureg:(o.req ? o.req.NUREG : null), itens:[]};
  gid('mTitulo').innerHTML = 'Analisar parceiro '+linkParc(cod, cod+(o.nome ? ' - '+o.nome : ''));
  gid('mResumo').innerHTML = o.resumo;
  gid('mMsg').textContent=''; gid('mMsg').className='msg';
  ['cntAnx','cntImg','cntHis'].forEach(function(id){ gid(id).textContent='0'; });
  pagReset();
  gid('axL_m').innerHTML=''; gid('axG_m').innerHTML=''; gid('mTL').innerHTML='';
  limparForm('m');
  gid('btnEnviar').style.display = 'none';   // removido do modal (diretoria usa Salvar análise / Salvar e enviar financeiro)
  mAba(o.aba||'Cad');
  gid('ov').style.display='flex';
  gid('mUp').innerHTML = uploadHTML('m');
  prepararRetorno(o.req);
  carregarCadastro('m', cod, function(d){
    gid('mTitulo').innerHTML = 'Analisar parceiro '+linkParc(cod, cod+' - '+(d.NOMEPARC||''));
    if(PERFIL==='FIN' && o.ult!=null && o.ult!==''){ gid('mDECISAO').value = String(o.ult); }
    // solicitacao do vendedor: se a ultima movimentacao do parceiro foi a devolucao da diretoria, traz a decisao dela (Aprovado/Reprovado/Encaminhado)
    if(PERFIL==='FIN' && (o.ult==null || o.ult==='') && o.req){
      execSQL("SELECT * FROM (SELECT A.ACAO, A.DECISAO FROM AD_ANALISECRED A WHERE A.CODPARC = "+cod+" ORDER BY A.NUANALISE DESC) WHERE ROWNUM = 1", function(rs){
        var u = rs[0];
        if(u && String(u.ACAO)==='3' && u.DECISAO!=null && String(u.DECISAO)!=='' && ST.m && ST.m.cod===cod && !gid('mDECISAO').value){ gid('mDECISAO').value = String(u.DECISAO); }
      }, function(){});
    }
  });
  axCarregar('m', cod);
  carregarTimeline('m', cod);
}

function fechar(){
  gid('ov').style.display='none';
  if(ANX_ALTEROU){ ANX_ALTEROU=false; carregar(); }   // atualiza o contador de anexos da lista
}

/* ===================== PAGAMENTOS (TGFFIN das vendas do parceiro) ===================== */
var PAG = {cod:null, rows:null, carregando:false, semTit:false};
function pagReset(){
  PAG.cod = null; PAG.rows = null; PAG.carregando = false;
  gid('cntPag').textContent = '0';
  gid('pagKpis').innerHTML = '';
  gid('pagLista').innerHTML = '<div style="padding:14px;color:var(--cinza)">Abra a aba para carregar.</div>';
}
function pagSQL(cod, meses, comTit){
  var per = meses>0 ? " AND F.DTNEG >= ADD_MONTHS(TRUNC(SYSDATE), -"+meses+")" : "";
  return "SELECT * FROM (SELECT F.NUFIN, F.NUNOTA, F.NUMNOTA, F.DESDOBRAMENTO, "
    +"TO_CHAR(F.DTNEG,'YYYY-MM-DD') AS DTNEG, TO_CHAR(F.DTVENC,'YYYY-MM-DD') AS DTVENC, TO_CHAR(F.DHBAIXA,'YYYY-MM-DD') AS DHBAIXA, "
    +"F.VLRDESDOB, NVL(F.VLRBAIXA,0) AS VLRBAIXA, F.CODTIPTIT, "
    +(comTit ? TXT('T.DESCRTIPTIT',40) : "NULL")+" AS DESCTIT, "
    +"TRUNC(F.DHBAIXA) - TRUNC(F.DTVENC) AS DIASBX, TRUNC(SYSDATE) - TRUNC(F.DTVENC) AS DIASAB "
    +"FROM TGFFIN F JOIN TGFCAB C ON C.NUNOTA = F.NUNOTA "
    +(comTit ? "LEFT JOIN TGFTIT T ON T.CODTIPTIT = F.CODTIPTIT " : "")
    +"WHERE F.CODPARC = "+cod+" AND C.TIPMOV = 'V' AND F.RECDESP = 1 AND NVL(F.PROVISAO,'N') = 'N'"+per
    +" ORDER BY F.DTVENC DESC, F.NUFIN DESC) WHERE ROWNUM <= 2000";
}
// situação: B(baixado) -> ANT / DIA / ATR ; sem baixa -> VEN (vencido em aberto) / FUT (a vencer)
function pagClass(r){
  if(r.DHBAIXA){ var d = Number(r.DIASBX)||0; r._d = d; r._s = d<0 ? 'ANT' : (d===0 ? 'DIA' : 'ATR'); }
  else { var a = Number(r.DIASAB)||0; r._d = a; r._s = a>0 ? 'VEN' : 'FUT'; }
  return r;
}
function pagCarregar(force){
  if(!ST.m) return;
  var cod = ST.m.cod;
  if(!force && PAG.cod===cod && PAG.rows) return;
  if(PAG.carregando) return;
  PAG.carregando = true; PAG.cod = cod;
  gid('pagLista').innerHTML = '<div style="padding:14px;color:var(--cinza)">Carregando pagamentos...</div>';
  var meses = Number(gid('pagPer').value)||0;
  var fim = function(rows){
    PAG.carregando = false;
    if(!ST.m || ST.m.cod!==cod) return;
    PAG.rows = (rows||[]).map(pagClass);
    gid('cntPag').textContent = String(PAG.rows.length);
    pagRender();
  };
  execSQL(pagSQL(cod, meses, !PAG.semTit), fim, function(m){
    if(!PAG.semTit && /00942|00904/.test(String(m))){   // sem acesso/coluna em TGFTIT: refaz sem a descrição
      PAG.semTit = true; PAG.carregando = false; PAG.rows = null; pagCarregar(true); return;
    }
    PAG.carregando = false;
    gid('pagLista').innerHTML = '<div style="padding:14px;color:#b03a2e">Erro ao carregar pagamentos: '+esc(m)+'</div>';
  });
}
function pagRender(){
  var rows = PAG.rows || [], fil = gid('pagFil').value;
  var pagos = rows.filter(function(r){return r._s==='ANT'||r._s==='DIA'||r._s==='ATR';});
  var ant = pagos.filter(function(r){return r._s==='ANT';}), dia = pagos.filter(function(r){return r._s==='DIA';}), atr = pagos.filter(function(r){return r._s==='ATR';});
  var ven = rows.filter(function(r){return r._s==='VEN';}), fut = rows.filter(function(r){return r._s==='FUT';});
  function soma(a,f){ return a.reduce(function(s,r){return s+(Number(r[f])||0);},0); }
  function media(a){ return a.length ? a.reduce(function(s,r){return s+r._d;},0)/a.length : null; }
  function f1(n){ return n==null ? '-' : n.toLocaleString('pt-BR',{minimumFractionDigits:1,maximumFractionDigits:1}); }
  function pct(n,t){ return t ? Math.round(n*100/t)+'%' : '-'; }
  var pontuais = ant.length + dia.length;
  var mAtr = media(atr), mGeral = media(pagos);
  var maxAtr = atr.reduce(function(m,r){return Math.max(m,r._d);},0);
  var pPont = pagos.length ? pontuais*100/pagos.length : null;
  var clsPont = pPont==null ? '' : (pPont>=80 ? '' : (pPont>=50 ? ' med' : ' ruim'));
  var clsAtr = mAtr==null ? '' : (mAtr<=5 ? '' : (mAtr<=15 ? ' med' : ' ruim'));
  function k(t,v,c){ return '<div class="pg-kpi'+(c||'')+'"><small>'+t+'</small><b>'+v+'</b></div>'; }
  gid('pagKpis').innerHTML =
    k('Títulos no período', rows.length)
   +k('Pagos', pagos.length+' ('+brl(soma(pagos,'VLRBAIXA'))+')')
   +k('Pagos no prazo ou antes', pct(pontuais,pagos.length)+' ('+pontuais+')', clsPont)
   +k('Pagos antes do venc.', pct(ant.length,pagos.length)+' ('+ant.length+')')
   +k('Pagos no vencimento', pct(dia.length,pagos.length)+' ('+dia.length+')')
   +k('Pagos com atraso', pct(atr.length,pagos.length)+' ('+atr.length+')', atr.length ? clsAtr : '')
   +k('Atraso médio (só atrasados)', mAtr==null ? '-' : f1(mAtr)+' dias', clsAtr)
   +k('Média geral (− = antecipa)', mGeral==null ? '-' : f1(mGeral)+' dias')
   +k('Maior atraso pago', maxAtr ? maxAtr+' dias' : '-')
   +k('Em aberto vencido', ven.length+' ('+brl(soma(ven,'VLRDESDOB'))+')', ven.length ? ' ruim' : '')
   +k('Atraso médio dos vencidos', ven.length ? f1(media(ven))+' dias' : '-', ven.length ? ' ruim' : '')
   +k('A vencer', fut.length+' ('+brl(soma(fut,'VLRDESDOB'))+')');
  var lista = rows.filter(function(r){
    if(fil==='A') return r._s==='ATR';
    if(fil==='V') return r._s==='VEN';
    if(fil==='P') return !!r.DHBAIXA;
    return true;
  });
  if(!lista.length){ gid('pagLista').innerHTML = '<div style="padding:14px;color:var(--cinza)">Nenhum título encontrado.</div>'; return; }
  var tag = {ANT:['pg-ok','Antecipado'], DIA:['pg-dia','No vencimento'], ATR:['pg-atr','Pago com atraso'], VEN:['pg-ab','Vencido em aberto'], FUT:['pg-fut','A vencer']};
  var h = '<table><thead><tr><th>Nota</th><th>Tipo título</th><th>Venda</th><th>Vencimento</th><th>Baixa</th><th class="n">Valor</th><th class="n">Dias</th><th>Situação</th></tr></thead><tbody>';
  lista.forEach(function(r){
    var t = tag[r._s], dias = r._s==='FUT' ? ('faltam '+(-r._d)) : (r._d>0 ? '+'+r._d : String(r._d));
    h += '<tr><td>'+esc(r.NUMNOTA||'')+(r.DESDOBRAMENTO ? '/'+esc(r.DESDOBRAMENTO) : '')+'</td>'
      +'<td>'+esc(r.DESCTIT ? r.DESCTIT : (r.CODTIPTIT!=null ? r.CODTIPTIT : '-'))+'</td>'
      +'<td>'+(r.DTNEG ? dmy(r.DTNEG) : '-')+'</td><td>'+(r.DTVENC ? dmy(r.DTVENC) : '-')+'</td>'
      +'<td>'+(r.DHBAIXA ? dmy(r.DHBAIXA) : '-')+'</td><td class="n">'+brl(r.VLRDESDOB)+'</td><td class="n">'+dias+'</td>'
      +'<td><span class="pg-tag '+t[0]+'">'+t[1]+'</span></td></tr>';
  });
  gid('pagLista').innerHTML = h+'</tbody></table>';
}

/* ===================== ANEXOS (TSIANX) ===================== */
/*  Anexos novos ficam NA PRÓPRIA ANÁLISE (mesmo padrão de Manutenções/Multas do gestaofrota):
      NOMEINSTANCIA = AD_ANALISECRED  e  PKREGISTRO = <NUANALISE>_AD_ANALISECRED
    Anexos antigos feitos no clipe do cadastro do parceiro (NOMEINSTANCIA = Parceiro) continuam aparecendo, só para consulta.
    Envio: 1) sessionUpload.mge?sessionkey=ANEXO_SISTEMA_<entidade>_<pk>  2) sessionUpload.mge?salvar=S  3) AnexoSistemaSP.salvar */
var EXT_IMG = /\.(jpe?g|png|gif|bmp|webp)$/i;
var MIMES = {jpg:'image/jpeg',jpeg:'image/jpeg',png:'image/png',gif:'image/gif',bmp:'image/bmp',webp:'image/webp'};
var BLOBS = {};
var ENT_ANALISE = ENTIDADE_ANALISE;

function uploadHTML(pre){
  if(PERFIL==='DIR') return '';    // a diretoria só consulta os anexos
  return '<div class="anx-up">'
    +'<div><label>Descrição (máx. 20 caracteres)</label><input type="text" id="axD_'+pre+'" maxlength="20" placeholder="Ex: SERASA"></div>'
    +'<div style="flex:1;min-width:200px"><label>Arquivo(s) - imagens, PDF, etc.</label><input type="file" id="axF_'+pre+'" multiple style="width:100%"></div>'
    +'<div class="peq" style="flex-basis:100%">Os arquivos escolhidos ficam gravados na análise (AD_ANALISECRED) quando você clicar em <b>Salvar análise</b>.</div></div>';
}

function sqlAnexos(cod, comAd, nureg){
  var c = [];
  if(cod) c.push("(A.NOMEINSTANCIA = 'Parceiro' AND A.PKREGISTRO IN ("+q(cod+'_Parceiro')+","+q(String(cod))+"))");
  if(cod && comAd) c.push("(A.NOMEINSTANCIA = "+q(ENT_ANALISE)+" AND (A.PKREGISTRO IN (SELECT TO_CHAR(Z.NUANALISE)||'_"+ENT_ANALISE+"' FROM "+ENT_ANALISE+" Z WHERE Z.CODPARC = "+cod+")"
      +" OR A.PKREGISTRO IN (SELECT TO_CHAR(Z.NUANALISE) FROM "+ENT_ANALISE+" Z WHERE Z.CODPARC = "+cod+")))");
  if(nureg) c.push("(A.NOMEINSTANCIA = "+q(ENT_SOL)+" AND A.PKREGISTRO IN ("+q(nureg+'_'+ENT_SOL)+","+q(String(nureg))+"))");
  return "SELECT A.NUATTACH, A.NOMEINSTANCIA AS ENT, A.PKREGISTRO, A.CHAVEARQUIVO, "+TXT('A.NOMEARQUIVO',200)+" AS NOMEARQUIVO,"
    +" "+TXT('A.DESCRICAO',200)+" AS DESCRICAO, TO_CHAR(A.DHCAD,'DD/MM/YYYY HH24:MI') AS DHCAD,"
    +" TO_CHAR(A.DHCAD,'YYYYMMDDHH24MISS') AS SORTKEY, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU,"
    +" CASE WHEN TRUNC(A.DHCAD) = TRUNC(SYSDATE) THEN 1 ELSE 0 END AS HOJE"
    +" FROM TSIANX A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU"
    +" WHERE ("+c.join(' OR ')+") ORDER BY A.NUATTACH DESC";
}

function axCarregar(pre, cod, cb){
  AX[pre].cod = cod;
  var box = gid('axL_'+pre); if(box) box.innerHTML = '<div class="vazio">Carregando...</div>';
  function aplicar(rows){
    rows.forEach(function(a){ a.PK = String(a.PKREGISTRO||'').split('_')[0]; a.NU = (a.ENT===ENT_ANALISE) ? a.PK : ''; });
    AX[pre].itens = rows;
    if(pre==='m'){
      gid('cntAnx').textContent = rows.length;
      gid('cntImg').textContent = rows.filter(function(a){ return EXT_IMG.test(a.NOMEARQUIVO||''); }).length;
    }
    axRenderLista(pre);
    if(pre!=='m' || gid('pImg').className.indexOf('act')>=0) axRenderGaleria(pre);
    renderTimeline(pre);
    if(cb) cb();
  }
  var nu = AX[pre].nureg;
  execSQL(sqlAnexos(cod,true,nu), aplicar, function(){
    execSQL(sqlAnexos(cod,false,nu), aplicar, function(m){ if(box) box.innerHTML = '<div class="vazio">Erro ao listar: '+esc(m)+'</div>'; });
  });
}

// Só o financeiro exclui, e só anexos de análise feitos HOJE (anexos antigos preservam o histórico)
function nomeAnx(a){ return (a.DESCRICAO && String(a.DESCRICAO).trim()) ? a.DESCRICAO : (a.NOMEARQUIVO||'arquivo'); }
function subAnx(a){
  var p = [];
  if(a.DESCRICAO && a.NOMEARQUIVO) p.push(a.NOMEARQUIVO);
  if(a.NOMEUSU) p.push(a.NOMEUSU);
  if(a.DHCAD) p.push(a.DHCAD);
  return p.map(esc).join(' &middot; ');
}
// agrupa os anexos por análise (anexos antigos do cadastro formam o último grupo)
function gruposAnx(pre){
  var itens = AX[pre].itens, mapa = {}, ordem = [];
  itens.forEach(function(a,i){
    var k = (a.ENT===ENT_ANALISE) ? 'A'+a.NU : (a.ENT===ENT_SOL ? 'S' : 'C');
    if(!mapa[k]){ mapa[k] = {k:k, nu:a.NU, idx:[], dia:String(a.DHCAD||'').substr(0,10)}; ordem.push(mapa[k]); }
    mapa[k].idx.push(i);
  });
  function peso(g){ return g.k==='S' ? 0 : (g.k==='C' ? 2 : 1); }
  ordem.sort(function(x,y){ if(peso(x)!==peso(y)) return peso(x)-peso(y); return Number(y.nu||0)-Number(x.nu||0); });
  return ordem;
}
function tituloGrupo(g){ return g.k==='S' ? 'Anexos da solicitação do vendedor' : (g.k==='C' ? 'Anexos antigos do cadastro (anteriores à tela de análise)' : 'Análise #'+g.nu+' - '+g.dia); }
function podeExcluir(a){ return PERFIL==='FIN' && a.ENT===ENT_ANALISE && Number(a.HOJE)===1; }
function origemAnx(a){ return a.ENT===ENT_ANALISE ? 'Análise #'+a.NU : (a.ENT===ENT_SOL ? 'Solicitação #'+a.PK : 'Cadastro do parceiro'); }
function btnsAnx(pre, i){
  var a = AX[pre].itens[i]; if(!a) return '';
  var h = '<button class="btn sec mini" onclick="axVer(\''+pre+'\','+i+')">Visualizar</button>';
  if(pre!=='n') h += ' <button class="btn mini" onclick="axAbrir(\''+pre+'\','+i+',true)">&#x2B07; Baixar</button>';
  if(podeExcluir(a)) h += ' <button class="btn sec mini" style="color:var(--vermelho)" onclick="axExcluir(\''+pre+'\','+i+')">Excluir</button>';
  return h;
}
function axVer(pre, i){
  var a = AX[pre].itens[i]; if(!a) return;
  if(EXT_IMG.test(a.NOMEARQUIVO||'')) axAmpliar(pre, i); else axAbrir(pre, i, false);
}

function axRenderLista(pre){
  var box = gid('axL_'+pre); if(!box) return;
  var itens = AX[pre].itens;
  if(!itens.length){ box.innerHTML = '<div class="vazio">Nenhum arquivo anexado a este parceiro.</div>'; return; }
  box.innerHTML = gruposAnx(pre).map(function(g){
    return '<div class="grp">'+esc(tituloGrupo(g))+' ('+g.idx.length+')</div>'+g.idx.map(function(i){
      var a = itens[i], img = EXT_IMG.test(a.NOMEARQUIVO||'');
      return '<div class="anx-row"><span style="font-size:18px">'+(img?'&#x1F5BC;':'&#x1F4C4;')+'</span>'
        +'<div style="flex:1;min-width:0"><div class="anx-tt">'+esc(nomeAnx(a))+'</div><div class="mt">'+subAnx(a)+'</div></div>'
        +'<div style="display:flex;gap:6px">'+btnsAnx(pre,i)+'</div></div>';
    }).join('');
  }).join('');
}

/* Chave de SESSÃO do arquivo (AnexoSistemaSP.baixar). Ela é de uso único: cada visualização/download pede uma NOVA
   (reaproveitar a chave faz o servidor responder "O arquivo solicitado não existe no servidor"). */
function achaChave(o){
  if(o==null) return null;
  if(typeof o==='string') return (o.indexOf('ARQUIVOANEXO')===0 || (/^[A-Za-z0-9_]{24,}$/.test(o) && o.indexOf('ARQUIVOANEXO')>-1)) ? o : null;
  if(typeof o==='object'){ for(var k in o){ if(Object.prototype.hasOwnProperty.call(o,k)){ var r=achaChave(o[k]); if(r) return r; } } }
  return null;
}
function chaveSessao(a){
  var payload = {serviceName:'AnexoSistemaSP.baixar', requestBody:{paramsDown:{
    keyAttach:String(a.CHAVEARQUIVO||''), nameAttach:String(a.NOMEARQUIVO||''), nameEntity:String(a.ENT||''),
    nuAttach:String(a.NUATTACH||''), pkEntity:String(a.PK||'')}}};
  return fetch('/mge/service.sbr?serviceName=AnexoSistemaSP.baixar&outputType=json', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
  }).then(function(r){return r.json();}).then(function(res){
    if(DEBUG_ANEXO) console.log('[ANEXO] baixar retorno:', JSON.stringify(res));
    if(res && res.status && String(res.status)!=='1') throw new Error(msgServidor(res)||'serviço retornou status '+res.status);
    var ch = achaChave(res); if(!ch) throw new Error('o serviço não devolveu a chave do arquivo');
    return ch;
  });
}
function urlArquivo(ch, baixar){
  return '/mge/visualizadorArquivos.mge?chaveArquivo='+encodeURIComponent(ch)+(baixar?'&forcarDownload=S':'');
}
function axAbrir(pre, i, baixar){
  var a = AX[pre].itens[i]; if(!a) return;
  var win = window.open('', '_blank');           // abre no clique, antes do fetch (senão o pop-up é bloqueado)
  if(!win){ toast('Permita pop-ups para abrir o arquivo.', 'err'); return; }
  try{ win.document.write('Preparando o arquivo...'); }catch(e){}
  chaveSessao(a).then(function(ch){ win.location.href = urlArquivo(ch, baixar); })
    .catch(function(e){ try{win.close();}catch(x){} toastErro(e.message||e); });
}

/* Pré-visualização sem baixar: fetch dos bytes + blob (uma chave nova a cada tentativa) */
function urlImagem(a){
  if(BLOBS[a.NUATTACH]) return Promise.resolve(BLOBS[a.NUATTACH]);
  var ext = (String(a.NOMEARQUIVO||'').split('.').pop()||'').toLowerCase();
  var mime = MIMES[ext] || 'image/jpeg';
  var seq = Promise.reject(new Error('sem tentativa'));
  [true,false].forEach(function(forca){
    seq = seq.catch(function(){
      return chaveSessao(a).then(function(ch){
        var u = urlArquivo(ch, forca);
        return fetch(u, {credentials:'same-origin'}).then(function(r){
          var ct = r.headers.get('Content-Type')||'';
          if(DEBUG_ANEXO) console.log('[ANEXO] preview', u, 'HTTP', r.status, ct);
          if(!r.ok) throw new Error('HTTP '+r.status);
          return r.blob().then(function(b){
            if(/text\/html|json/i.test(ct) || b.size < 100) throw new Error('resposta não é imagem ('+ct+', '+b.size+' bytes)');
            var url = URL.createObjectURL(new Blob([b], {type: mime}));
            BLOBS[a.NUATTACH] = url; return url;
          });
        });
      });
    });
  });
  return seq;
}

function axRenderGaleria(pre){
  var g = gid('axG_'+pre); if(!g) return;
  var itens = AX[pre].itens;
  if(!itens.length){ g.innerHTML = '<div class="vazio" style="grid-column:1/-1">Nenhum arquivo anexado a este parceiro.</div>'; return; }
  function cap(a){ return '<div class="cap"><b title="'+esc(a.NOMEARQUIVO)+'" style="font-size:13px">'+esc(nomeAnx(a))+'</b>'+(a.DESCRICAO?esc(a.NOMEARQUIVO||''):'')+'</div>'; }
  var html = [], imgs = [];
  gruposAnx(pre).forEach(function(gr){
    html.push('<div class="grp-g">'+esc(tituloGrupo(gr))+'</div>');
    gr.idx.forEach(function(i){
      var a = itens[i];
      if(EXT_IMG.test(a.NOMEARQUIVO||'')){
        imgs.push(i);
        html.push('<div class="thumb"><div class="im" id="im_'+pre+'_'+i+'" onclick="axAmpliar(\''+pre+'\','+i+')">Carregando...</div>'+cap(a)+'</div>');
      } else {
        html.push('<div class="thumb"><div class="im doc" onclick="axAbrir(\''+pre+'\','+i+',false)">&#x1F4C4;</div>'+cap(a)+'</div>');
      }
    });
  });
  g.innerHTML = html.join('');
  var cadeia = Promise.resolve();   // uma miniatura por vez
  imgs.forEach(function(i){
    cadeia = cadeia.then(function(){
      return urlImagem(itens[i]).then(function(url){
        var box = gid('im_'+pre+'_'+i); if(!box) return;
        var im = new Image();
        im.onload = function(){ box.innerHTML=''; box.appendChild(im); };
        im.onerror = function(){ box.innerHTML = 'Não foi possível exibir.<br>Clique para abrir'; box.onclick = function(){ axAbrir(pre,i,false); }; };
        im.src = url;
      }).catch(function(e){
        console.log('[ANEXO] preview falhou:', e);
        var box = gid('im_'+pre+'_'+i); if(box){ box.innerHTML = 'Não foi possível exibir.<br>Clique para abrir'; box.onclick = function(){ axAbrir(pre,i,false); }; }
      });
    });
  });
}
function axAmpliar(pre, i){
  var a = AX[pre].itens[i]; if(!a) return;
  urlImagem(a).then(function(url){
    gid('lbImg').src = url;
    gid('lbNome').textContent = nomeAnx(a)+(a.DESCRICAO?' ('+a.NOMEARQUIVO+')':'');
    gid('lbBaixar').style.display = (pre==='n') ? 'none' : '';
    gid('lbBaixar').onclick = function(){ axAbrir(pre,i,true); };
    gid('lb').style.display='flex';
  }).catch(function(e){ toastErro(e.message||e); });
}
function fecharLb(){ gid('lb').style.display='none'; gid('lbImg').src=''; }

/* Exclusão: somente anexos de análise do dia (confere de novo no banco antes de apagar) */
function axExcluir(pre, i){
  var a = AX[pre].itens[i]; if(!a || !podeExcluir(a)) return;
  confirmar('Excluir anexo',
    'Excluir <b>'+esc(nomeAnx(a))+'</b> da análise #'+esc(a.NU)+'?<br><span class="peq">Só é possível excluir anexos feitos hoje.</span>',
    'Excluir', function(){
      execSQL("SELECT NUATTACH FROM TSIANX WHERE NUATTACH = "+parseInt(a.NUATTACH,10)+" AND TRUNC(DHCAD) = TRUNC(SYSDATE)", function(rows){
        if(!rows.length){ toast('Este anexo não é de hoje: não pode mais ser excluído.'); axCarregar(pre, AX[pre].cod); return; }
        removerAnexo(a.NUATTACH, function(){
          toast('Anexo excluído.'); ANX_ALTEROU = true; axCarregar(pre, AX[pre].cod);
        }, function(m){ toastErro('Ao excluir: '+m); });
      });
    });
}
function removerAnexo(nuAttach, ok, err){
  var pkS = {NUATTACH:String(nuAttach)}, pkN = {NUATTACH:Number(nuAttach)};
  var tent = [
    {svc:'DatasetSP.removeRecord', body:{entityName:'AnexoSistema', standAlone:false, pk:pkS}},
    {svc:'DatasetSP.removeRecord', body:{entityName:'AnexoSistema', standAlone:false, pk:pkN}},
    {svc:'DatasetSP.removeRecord', body:{entityName:'AnexoSistema', standAlone:false, pks:[pkS]}},
    {svc:'DatasetSP.removeRecord', body:{entityName:'AnexoSistema', standAlone:false, records:[{pk:pkS}]}},
    {svc:'CRUDServiceProvider.removeRecord', body:{entityName:'AnexoSistema', pk:pkS}}
  ], ultimo = '';
  function tentar(n){
    if(n >= tent.length){ err(ultimo || 'sem retorno do servidor'); return; }
    var t = tent[n], payload = {serviceName:t.svc, requestBody:t.body};
    fetch('/mge/service.sbr?serviceName='+t.svc+'&outputType=json', {
      method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
    }).then(function(r){return r.text();}).then(function(txt){
      var res = null; try{ res = JSON.parse(txt); }catch(e){}
      console.log('[EXCLUIR ANEXO] tentativa '+(n+1)+' ->', JSON.stringify(payload), '=>', txt);
      if(res && String(res.status)==='1'){ ok(); return; }
      var msg = (res && msgServidor(res)) || txt; ultimo = msg;
      if(msg && !/sem mensagem de erro/i.test(msg) && !/servi[cç]o|service|par[aâ]metro|requestBody|nullpointer|invalid|inval/i.test(msg)){ err(msg); return; }
      tentar(n+1);
    }).catch(function(e){ console.log('[EXCLUIR ANEXO] falhou:', e); ultimo = e.message||String(e); tentar(n+1); });
  }
  tentar(0);
}

/* Envio de arquivos para uma análise (entidade AD_ANALISECRED, pk = NUANALISE) */
function enviarUmAnexo(ent, pk, arq, desc){
  var sk = 'ANEXO_SISTEMA_'+ent+'_'+pk;
  if(DEBUG_ANEXO) console.log('[ANEXO] 1) sessionkey:', sk);
  return fetch('/mge/sessionUpload.mge?sessionkey='+encodeURIComponent(sk)+'&fitem=S&salvar=S&useCache=N', {method:'GET', credentials:'same-origin'})
    .then(function(r){ if(!r.ok) throw new Error('registro da chave HTTP '+r.status); return r.text(); })
    .then(function(){
      var fd = new FormData(); fd.append('arquivo', arq, arq.name);
      if(DEBUG_ANEXO) console.log('[ANEXO] 2) enviando', arq.name, arq.size+' bytes');
      return fetch('/mge/sessionUpload.mge?salvar=S', {method:'POST', credentials:'same-origin', body:fd});
    })
    .then(function(r){ if(!r.ok) throw new Error('upload HTTP '+r.status); return r.text(); })
    .then(function(){
      var payload = {serviceName:'AnexoSistemaSP.salvar', requestBody:{params:{
        pkEntity:String(pk), keySession:sk, nameEntity:ent,
        description:String(desc).substring(0,20), keyAttach:'', typeAcess:'ALL', typeApres:'GLO',
        nuAttach:'', nameAttach:arq.name, fileSelect:1, oldFile:''}}};
      if(DEBUG_ANEXO) console.log('[ANEXO] 3) AnexoSistemaSP.salvar:', JSON.stringify(payload));
      return fetch('/mge/service.sbr?serviceName=AnexoSistemaSP.salvar&outputType=json', {
        method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
      }).then(function(r){return r.json();});
    })
    .then(function(res){
      if(DEBUG_ANEXO) console.log('[ANEXO] 3) retorno:', JSON.stringify(res));
      if(res && String(res.status)==='1') return res;
      throw new Error(msgServidor(res)||JSON.stringify(res));
    });
}
function enviarLote(nu, arqs, descDe){
  var ok = 0, falhas = [], cadeia = Promise.resolve();
  arqs.forEach(function(arq){
    cadeia = cadeia.then(function(){
      return enviarUmAnexo(ENT_ANALISE, nu, arq, descDe(arq)).then(function(){ ok++; })
        .catch(function(e){ console.log('[ANEXO] erro:', e); falhas.push(arq.name+': '+(e.message||e)); });
    });
  });
  return cadeia.then(function(){ return {ok:ok, falhas:falhas}; });
}
function lerFila(pre){ var inp = gid('axF_'+pre); return (inp && inp.files) ? Array.prototype.slice.call(inp.files) : []; }
function limparFila(pre){ var i = gid('axF_'+pre), d = gid('axD_'+pre); if(i) i.value=''; if(d) d.value=''; }

// "Anexar nesta análise" (cartão da linha do tempo, só análises de hoje)
function axAnexarCard(pre, nu, inp){
  var arqs = Array.prototype.slice.call(inp.files||[]); if(!arqs.length) return;
  toast('Enviando '+arqs.length+' arquivo(s)...');
  enviarLote(nu, arqs, function(a){ return a.name; }).then(function(r){
    inp.value = ''; ANX_ALTEROU = true;
    toast(r.falhas.length ? ('Erro ao anexar: '+r.falhas.join(' | ')) : (r.ok+' arquivo(s) anexado(s) à análise #'+nu+'.'));
    axCarregar(pre, AX[pre].cod);
  });
}

/* ===================== LINHA DO TEMPO (análises + anexos) ===================== */
function carregarTimeline(pre, cod, destaque){
  cod = cod || ST[pre].cod;
  if(destaque!==undefined) ST[pre].destaque = destaque;
  var box = gid(ST[pre].tlBox || (pre==='n' ? 'nTL' : 'fTL'));
  if(box) box.innerHTML = '<div class="vazio">Carregando...</div>';
  var sql = "SELECT A.NUANALISE, TO_CHAR(A.DHREG,'DD/MM/YYYY HH24:MI') AS DHREG, TO_CHAR(A.DHREG,'YYYYMMDDHH24MISS') AS SORTKEY,"
    +" A.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, A.ETAPA, A.ACAO, A.DECISAO, A.NUNOTA, A.EVENTO,"
    +" A.VLRSOLICIT, A.VLRLIB, A.LIMANT, A.LIMNOVO, "+PARECER_SQL('A.PARECER')
    +" FROM AD_ANALISECRED A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU"
    +" WHERE A.CODPARC = "+cod+" ORDER BY A.DHREG DESC, A.NUANALISE DESC";
  execSQL(sql, function(rows){
    ST[pre].analises = rows; ST[pre].sols = []; ST[pre].msgs = [];
    if(pre==='m') gid('cntHis').textContent = rows.length;
    // solicitações do vendedor e conversa do parceiro entram na mesma linha do tempo (se falhar, mostra só as análises)
    carregarSolTimeline(cod, function(sols, msgs){
      ST[pre].sols = sols; ST[pre].msgs = msgs;
      if(pre==='m') gid('cntHis').textContent = rows.length + sols.length + msgs.length;
      renderTimeline(pre);
    });
  }, function(m){ if(box) box.innerHTML = '<div class="vazio">Erro ao ler o histórico: '+esc(m)+'</div>'; });
}
function carregarSolTimeline(cod, cb){
  var sqlS = "SELECT S.NUREG, TO_CHAR(S.DTSOLICIT,'DD/MM/YYYY HH24:MI') AS DH, TO_CHAR(S.DTSOLICIT,'YYYYMMDDHH24MISS') AS SK, S.CODUSU,"
    +" "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, S.TIPO, S.STATUS, "+TXTNL('S.OBSERVACAO',OBS_MAX)+" AS OBS"
    +" FROM "+ENT_SOL+" S LEFT JOIN TSIUSU U ON U.CODUSU = S.CODUSU WHERE S.CODPARC = "+cod+" ORDER BY S.NUREG";
  var sqlM = "SELECT M.NUMSG, M.NUREG, TO_CHAR(M.DHMSG,'DD/MM/YYYY HH24:MI') AS DH, TO_CHAR(M.DHMSG,'YYYYMMDDHH24MISS') AS SK, M.CODUSU,"
    +" "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, M.ORIGEM, M.STATUSNOVO,"
    +" "+chunkMsg('M.MENSAGEM',1)+" AS M1, "+chunkMsg('M.MENSAGEM',1001)+" AS M2, "+chunkMsg('M.MENSAGEM',2001)+" AS M3, "+chunkMsg('M.MENSAGEM',3001)+" AS M4"
    +" FROM "+ENT_MSG+" M JOIN "+ENT_SOL+" S ON S.NUREG = M.NUREG LEFT JOIN TSIUSU U ON U.CODUSU = M.CODUSU WHERE S.CODPARC = "+cod+" ORDER BY M.NUMSG";
  execSQL(sqlS, function(sols){
    execSQL(sqlM, function(msgs){ cb(sols, msgs); }, function(){ cb(sols, []); });
  }, function(){ cb([], []); });
}

function anxLinha(pre, i){
  var x = AX[pre].itens[i];
  return '<div class="anx-in"><span style="font-size:18px">'+(EXT_IMG.test(x.NOMEARQUIVO||'')?'&#x1F5BC;':'&#x1F4C4;')+'</span>'
    +'<div style="flex:1;min-width:0"><div class="anx-tt">'+esc(nomeAnx(x))+'</div><div class="peq">'+subAnx(x)+'</div></div>'
    +'<span style="display:flex;gap:6px">'+btnsAnx(pre,i)+'</span></div>';
}
function anxCardHTML(pre, a){
  var idx = [];
  (AX[pre].itens||[]).forEach(function(x,i){ if(x.ENT===ENT_ANALISE && String(x.NU)===String(a.NUANALISE)) idx.push(i); });
  var out = '';
  if(idx.length){
    out += '<details class="anx-det"'+(idx.length<=4?' open':'')+'><summary>&#x1F4CE; Anexos desta análise ('+idx.length+')</summary>'
      + idx.map(function(i){ return anxLinha(pre,i); }).join('')+'</details>';
  }
  var hojeAna = PERFIL==='FIN' && agoraBR().substr(0,10) === String(a.DHREG||'').substr(0,10);
  if(hojeAna){
    var idf = 'axC_'+pre+'_'+a.NUANALISE;
    out += '<div style="margin-top:6px"><button class="btn sec mini" onclick="gid(\''+idf+'\').click()">&#x1F4CE; Anexar nesta análise</button>'
      +'<input type="file" multiple style="display:none" id="'+idf+'" onchange="axAnexarCard(\''+pre+'\','+parseInt(a.NUANALISE,10)+',this)"></div>';
  }
  return out;
}

function renderTimeline(pre){
  var st = ST[pre]; if(!st || st.analises===undefined) return;
  var box = gid(st.tlBox || (pre==='n' ? 'nTL' : 'fTL')); if(!box) return;
  var analises = st.analises||[];
  var antigos = [];
  (AX[pre].itens||[]).forEach(function(x,i){ if(x.ENT==='Parceiro') antigos.push(i); });
  var antigo = '';
  if(st.obsAnt || antigos.length){
    antigo = '<div class="tl-item" style="border-left-color:#d98e04;margin-top:10px"><div class="aviso-hist" style="margin-top:0">Cliente com histórico antigo, anterior à tela de análise de crédito.</div>'
      +(st.obsAnt ? '<div class="peq">Observações do cadastro do parceiro:</div><div class="tl-par">'+esc(st.obsAnt)+'</div>' : '')
      +(antigos.length ? '<details class="anx-det"><summary>&#x1F4CE; Anexos antigos do cadastro ('+antigos.length+')</summary>'+antigos.map(function(i){ return anxLinha(pre,i); }).join('')+'</details>' : '')
      +'</div>';
  }
  var sols = st.sols||[], msgs = st.msgs||[];
  if(!analises.length && !sols.length && !msgs.length){ box.innerHTML = '<div class="vazio">Nenhuma análise registrada na nova tela para este parceiro.</div>'+antigo; return; }
  function cardAnalise(a){
    var hl = (String(st.destaque)===String(a.NUANALISE)) ? ' hl' : '';
    var lim = '';
    if(a.LIMANT!=null || a.LIMNOVO!=null){
      var d = (a.LIMANT!=null && a.LIMNOVO!=null) ? Number(a.LIMNOVO)-Number(a.LIMANT) : null;
      lim = '<span>Limite: <b>'+brlN(a.LIMANT)+'</b> &rarr; <b>'+brlN(a.LIMNOVO)+'</b>'
        +(d ? ' <span style="color:'+(d>0?'var(--verde-esc)':'var(--vermelho)')+'">('+(d>0?'+':'')+brl(d)+')</span>' : '')+'</span>';
    }
    var par = parecerDe(a);
    return '<div class="tl-item'+hl+'"><div class="tl-head"><b>'+esc(a.DHREG)+'</b>'
      +'<span>'+esc(a.NOMEUSU||('usuário '+(a.CODUSU||'')))+'</span>'
      +'<span class="tag">'+esc(ETAPAS[String(a.ETAPA)]||a.ETAPA||'')+'</span>'
      +'<span class="tag dir">'+esc(ACOES[String(a.ACAO)]||a.ACAO||'')+'</span>'+tagDec(a.DECISAO)
      +'<span class="peq">#'+esc(a.NUANALISE)+'</span></div>'
      +'<div class="tl-info">'+lim
      +(a.EVENTO?'<span>Evento <b>'+esc(a.EVENTO)+'</b></span>':'')
      +(a.NUNOTA?'<span>Nota '+linkNota(a.NUNOTA)+'</span>':'')
      +(a.VLRSOLICIT!=null?'<span>Solicitado <b>'+brl(a.VLRSOLICIT)+'</b></span>':'')
      +(a.VLRLIB!=null?'<span>Liberado <b>'+brl(a.VLRLIB)+'</b></span>':'')+'</div>'
      +(par?'<div class="tl-par">'+esc(par)+'</div>':'')
      +anxCardHTML(pre, a)+'</div>';
  }
  function cardSol(s){
    var texto = nl(s.OBS||'').split(/\n*--- Resposta do vendedor \(/)[0].trim();
    return '<div class="tl-item sol"><div class="tl-head"><b>'+esc(s.DH)+'</b><span>'+esc(s.NOMEUSU||('usuário '+(s.CODUSU||'')))+'</span>'
      +'<span class="tag">Vendedor</span><span class="tag dir">Abriu solicitação - '+esc(TIPOS[String(s.TIPO)]||s.TIPO||'')+'</span>'
      +'<span class="peq">solicitação #'+esc(s.NUREG)+'</span></div>'
      +(texto ? '<div class="tl-par">'+esc(texto)+'</div>' : '')+'</div>';
  }
  function cardMsg(m){
    var v = String(m.ORIGEM)==='1';
    var sn = m.STATUSNOVO ? ' '+tagStatusSol(m.STATUSNOVO) : '';
    return '<div class="tl-item '+(v?'msg-v':'')+'"><div class="tl-head"><b>'+esc(m.DH)+'</b><span>'+esc(m.NOMEUSU||('usuário '+(m.CODUSU||'')))+'</span>'
      +'<span class="tag '+(v?'':'ok')+'">'+(v?'Vendedor respondeu':'Financeiro')+'</span>'+sn
      +'<span class="peq">solicitação #'+esc(m.NUREG)+'</span></div>'
      +'<div class="tl-par">'+esc(nl((m.M1||'')+(m.M2||'')+(m.M3||'')+(m.M4||'')))+'</div></div>';
  }
  // junta análises, solicitações e mensagens em ordem cronológica
  var itens = [];
  analises.forEach(function(a){ itens.push({k:'A', r:a, sk:String(a.SORTKEY||''), pr:2, seq:Number(a.NUANALISE)||0}); });
  sols.forEach(function(s){ itens.push({k:'S', r:s, sk:String(s.SK||''), pr:0, seq:Number(s.NUREG)||0}); });
  msgs.forEach(function(m){ itens.push({k:'M', r:m, sk:String(m.SK||''), pr:1, seq:Number(m.NUMSG)||0}); });
  itens.sort(function(x,y){ return x.sk<y.sk ? -1 : x.sk>y.sk ? 1 : (x.pr-y.pr) || (x.seq-y.seq); });   // do mais antigo ao mais novo
  // fluxo: termina ao liberar o evento ou ao finalizar a solicitação; depois disso começa outro
  function fimFluxo(it){ return (it.k==='A' && String(it.r.ACAO)==='4') || (it.k==='M' && String(it.r.STATUSNOVO)==='3'); }
  var fl = 0;
  itens.forEach(function(it,i){
    if(i>0 && fimFluxo(itens[i-1])) fl++;
    it.fl = fl;
  });
  itens.forEach(function(it,i){
    it.inicio = (i===0 || itens[i-1].fl !== it.fl);
    it.ultimo = (i===itens.length-1 || itens[i+1].fl !== it.fl);
  });
  function selo(it){
    var s = '';
    if(it.inicio) s += '<span class="tag inf" title="Primeira etapa deste fluxo">&#x25B6; Início do fluxo</span> ';
    if(it.ultimo) s += fimFluxo(it) ? '<span class="tag ok" title="Fluxo concluído">&#x2714; Fim do fluxo</span>' : '<span class="tag warn" title="Ainda sem liberação ou finalização">Fluxo em aberto</span>';
    return s ? '<div style="margin-bottom:6px">'+s+'</div>' : '';
  }
  var desc = itens.slice().reverse(), out = [];   // mais novo em cima; a seta aponta para cima (sentido do fluxo)
  desc.forEach(function(it,i){
    var card = it.k==='A' ? cardAnalise(it.r) : it.k==='S' ? cardSol(it.r) : cardMsg(it.r);
    card = card.replace(/^(<div class="tl-item[^>]*>)/, '$1'+selo(it));
    out.push(card);
    var prox = desc[i+1];
    if(prox){
      out.push(prox.fl === it.fl ? '<div class="tl-seta" title="Sentido do fluxo: de baixo para cima">&uarr;</div>' : '<div class="tl-sep">fluxo anterior</div>');
    }
  });
  box.innerHTML = '<div class="tl">'+out.join('')+'</div>'+antigo;
}

/* ===================== AÇÕES: FINANCEIRO ===================== */
// Financeiro envia o parceiro para a diretoria: AD_AVADIRETORIA = 1 (Sim)
function avaliarDiretoria(i){
  var r = LINHAS[i]; if(!r || !r.CODPARC) return;
  if(semFlowEv(r)){ flowAvisoAguarde(); return; }
  var cod = parseInt(r.CODPARC,10);
  confirmar('Enviar para a diretoria',
    'O parceiro <b>'+esc(r.CODPARC)+' - '+esc(r.NOMEPARC||'')+'</b> será marcado para avaliação da diretoria e passa para o status <b>Pendente diretoria</b>.',
    'Avaliar diretoria', function(){
      gravarParceiro(cod, {AD_AVADIRETORIA:'1'}, function(){
        var lim = (r.LIMCRED==null || r.LIMCRED==='') ? '' : Number(r.LIMCRED);
        registrarAnalise({CODPARC:cod, ACAO:'2', DECISAO:'3', NUNOTA:r.NUNOTA, EVENTO:r.EVENTO, VLRSOLICIT:Number(r.VLRATUAL),
          LIMANT:lim, LIMNOVO:lim, PARECER:'Enviado para avaliação da diretoria.'});
        toast('Parceiro '+cod+' enviado para a diretoria.');
        HIST_CARREGADO = false; carregar();
      });
    });
}

// Libera o evento direto do dashboard (mesma chamada do botão Liberar da tela Liberação de Limites)
function liberarEvento(i){
  var r = LINHAS[i]; if(!r) return;
  if(semFlowEv(r)){ flowAvisoAguarde(); return; }
  if(statusDe(r)==='dir'){ toast('Parceiro aguardando a diretoria. Espere o retorno antes de liberar.'); return; }
  if(!CODUSU_LOGADO){ toast('Não foi possível identificar o usuário logado.'); return; }
  var vlr = Number(r.VLRATUAL)||0;
  confirmar('Liberar evento '+esc(r.EVENTO),
    '<div class="linfo"><span>Evento <b>'+esc(r.EVENTO)+' - '+esc(r.DESCEVENTO||'')+'</b></span>'
    +'<span>Nro. único <b>'+esc(r.NUNOTA||'-')+'</b></span>'
    +'<span>Parceiro <b>'+esc(r.CODPARC||'-')+' - '+esc(r.NOMEPARC||'')+'</b></span>'
    +'<span>Solicitado <b>'+brl(vlr)+'</b></span><span>Limite atual <b>'+brl(r.LIMCRED)+'</b></span></div>'
    +'<label>Valor liberado (R$)</label><input id="lbVlr" value="'+fmtNumBR(vlr)+'">'
    +'<label>Observação do liberador</label><textarea id="lbObs" rows="3"></textarea>',
    'Liberar', function(){
      executarLiberacao(r, numBR(gid('lbVlr').value), gid('lbObs').value.trim());
    }, function(){
      var v = numBR(gid('lbVlr').value);
      return (isNaN(v) || v < 0) ? 'Informe um valor liberado válido.' : '';
    });
}

function executarLiberacao(r, vlrLib, obsLib){
  var nuchave = parseInt(r.NUCHAVE,10) || parseInt(r.NUNOTA,10) || 0, evento = parseInt(r.EVENTO,10);
  if(!nuchave){ toastErro('Solicitação sem NUCHAVE.'); return; }
  function seguir(d){
    var item = {nuChave:nuchave, evento:evento, nucll:d.nucll, seqCascata:d.seqCascata, sequencia:d.sequencia, tabela:d.tabela};
    var body = {serviceName:'LiberacaoLimitesSP.liberarNegarLimites', requestBody:{
      clientEventList:{clientEvent: EVENTOS_CLIENTE.map(function(x){ return {'$':x}; })},
      params:{itens:[item], liberar:'S', nuNota:parseInt(r.NUNOTA,10)||nuchave, obsLib:obsLib, usuario:CODUSU_LOGADO, vlrLib:vlrLib}}};
    console.log('[LIBERAR] item:', JSON.stringify(item), 'vlrLib:', vlrLib, 'usuario:', CODUSU_LOGADO);
    fetch('/mge/service.sbr?serviceName=LiberacaoLimitesSP.liberarNegarLimites&outputType=json', {
      method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
    }).then(function(x){return x.text();}).then(function(t){
      console.log('[LIBERAR] retorno:', t);
      var j; try{ j=JSON.parse(t); }catch(e){ throw new Error('Retorno inválido do servidor'); }
      if(String(j.status)!=='1') throw new Error(msgServidor(j)||'O Sankhya não liberou o evento');
      var lim = (r.LIMCRED==null || r.LIMCRED==='') ? '' : Number(r.LIMCRED);
      registrarAnalise({CODPARC:parseInt(r.CODPARC,10), ETAPA:'3', ACAO:'4', DECISAO:'1', NUNOTA:r.NUNOTA, EVENTO:r.EVENTO,
        VLRSOLICIT:Number(r.VLRATUAL), VLRLIB:vlrLib, LIMANT:lim, LIMNOVO:lim, PARECER:obsLib||'Evento liberado.'});
      toast('Evento '+evento+' liberado (nota '+(r.NUNOTA||nuchave)+').');
      HIST_CARREGADO = false; carregar();
    }).catch(function(e){ toastErro(e.message||e); });
  }
  execSQL("SELECT TABELA, SEQUENCIA, SEQCASCATA, NUCLL FROM TSILIB WHERE NUCHAVE = "+nuchave+" AND EVENTO = "+evento+" AND DHLIB IS NULL ORDER BY SEQUENCIA",
    function(rows){
      var x = rows[0] || {};
      seguir({tabela:x.TABELA||'TGFCAB', sequencia:parseInt(x.SEQUENCIA,10)||0, seqCascata:parseInt(x.SEQCASCATA,10)||0, nucll:parseInt(x.NUCLL,10)||0});
    },
    function(){ seguir({tabela:'TGFCAB', sequencia:0, seqCascata:0, nucll:0}); });
}

/* ===================== AÇÕES: DIRETORIA ===================== */
// Devolve ao financeiro: AD_AVADIRETORIA = 2 (Não).
// Trava: desde o último envio, a diretoria precisa ter salvo uma análise em que a observação ou o limite mudaram.
function enviarFinanceiro(i){ var r = LINHAS[i]; if(r && r.CODPARC) enviarFinanceiroCod(parseInt(r.CODPARC,10), r); }
function enviarFinanceiroCod(cod, sol, direto, done){
  var sql = "SELECT A.NUANALISE, A.ETAPA, A.ACAO, A.DECISAO, A.LIMANT, A.LIMNOVO, "+PARECER_SQL('A.PARECER')
    +" FROM AD_ANALISECRED A WHERE A.CODPARC = "+cod+" ORDER BY A.NUANALISE DESC";
  execSQL(sql, function(rows){
    rows = rows.slice(0,80).reverse();          // ordem cronológica
    var prev = null, ok = false, decisao = '', lim = null;
    rows.forEach(function(r){
      var acao = String(r.ACAO), etapa = String(r.ETAPA);
      if(acao==='2'){ ok = false; decisao = ''; }                 // novo envio à diretoria zera a análise anterior
      if(acao==='1'){
        var par = norm(parecerDe(r)), l = Number(r.LIMNOVO)||0;
        if(etapa==='2'){
          var mudou = prev ? (par!==prev.par || l!==prev.lim) : (par!=='' || l!==(Number(r.LIMANT)||0));
          if(mudou){ ok = true; decisao = r.DECISAO; }
        }
        prev = {par:par, lim:l}; lim = (r.LIMNOVO==null ? null : Number(r.LIMNOVO));
      }
    });
    if(!ok){
      var mNok = 'Para enviar ao financeiro, a análise da diretoria precisa ter a decisão e a observação ou o limite de crédito alterados.';
      if(direto && done) done('Análise salva, mas NÃO foi enviada ao financeiro: '+mNok); else toast(mNok);
      return;
    }
    function fazerEnvio(){
        gravarParceiro(cod, {AD_AVADIRETORIA:'2'}, function(){
          registrarAnalise({CODPARC:cod, ACAO:'3', DECISAO:decisao,
            NUNOTA: sol ? sol.NUNOTA : '', EVENTO: sol ? sol.EVENTO : '', VLRSOLICIT: sol ? Number(sol.VLRATUAL) : '',
            LIMANT: (lim==null?'':lim), LIMNOVO: (lim==null?'':lim), PARECER:'Devolvido ao financeiro pela diretoria.'});
          toast('Parceiro '+cod+' enviado ao financeiro.');
          if(gid('ov').style.display==='flex'){ gid('ov').style.display='none'; }
          HIST_CARREGADO = false; carregar();
          if(done) done('');
        }, (direto && done) ? function(m){ done('Análise salva, mas NÃO foi enviada ao financeiro: '+m); } : undefined);
    }
    if(direto){ fazerEnvio(); return; }
    confirmar('Enviar pro Financeiro',
      'O parceiro <b>'+cod+'</b> volta para o financeiro e sai desta lista.',
      'Enviar pro Financeiro', fazerEnvio);
  });
}

/* ===================== NOVA ANÁLISE (fora de eventos) ===================== */
// Condição de busca de parceiro por código, nome ou CNPJ/CPF
function condParceiro(t, alias){
  var dig = t.replace(/\D/g,''), c = [];
  c.push("UPPER("+alias+".NOMEPARC) LIKE "+q('%'+t.toUpperCase()+'%'));
  if(dig){
    c.push(alias+".CGC_CPF LIKE "+q('%'+dig+'%'));
    if(dig.length <= 9) c.push(alias+".CODPARC = "+parseInt(dig,10));
  }
  return '('+c.join(' OR ')+')';
}

function novaBuscar(){
  var t = gid('nBusca').value.trim();
  if(!t){ toast('Digite código, nome ou CNPJ/CPF do parceiro.'); return; }
  var box = gid('nResultados'); box.innerHTML = '<div class="vazio">Buscando...</div>';
  var sql = "SELECT * FROM (SELECT P.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED FROM TGFPAR P WHERE "
    +condParceiro(t,'P')+" ORDER BY P.NOMEPARC) WHERE ROWNUM <= 30";
  execSQL(sql, function(rows){
    if(!rows.length){ box.innerHTML = '<div class="vazio">Nenhum parceiro encontrado.</div>'; return; }
    box.innerHTML = '<div class="res-busca"><table><thead><tr><th>Cód.</th><th>Parceiro</th><th>CNPJ / CPF</th><th class="num">Limite</th><th></th></tr></thead><tbody>'
      + rows.map(function(r){
          return '<tr><td><b>'+esc(r.CODPARC)+'</b></td><td>'+esc(r.NOMEPARC)+'</td><td>'+esc(fmtCnpj(r.CGC_CPF))+'</td><td class="num">'+brl(r.LIMCRED)+'</td>'
            +'<td class="num"><button class="btn mini" onclick="novaSelecionar('+parseInt(r.CODPARC,10)+')">Analisar</button></td></tr>';
        }).join('')+'</tbody></table></div>';
  }, function(m){ box.innerHTML = '<div class="vazio">Erro: '+esc(m)+'</div>'; });
}

function novaSelecionar(cod){
  ST.n = {cod:cod, sol:null, limAnt:null, tlBox:'nTL'};
  AX.n = {cod:cod, itens:[]};
  gid('nAnalise').style.display = 'block';
  gid('nResumo').innerHTML = '<div><small>Tipo</small>Análise fora de evento</div><div><small>Parceiro</small><b>'+cod+'</b></div>';
  gid('nMsg').textContent=''; gid('nMsg').className='msg';
  limparForm('n');
  gid('nUp').innerHTML = uploadHTML('n');
  gid('axL_n').innerHTML=''; gid('axG_n').innerHTML=''; gid('nTL').innerHTML='';
  carregarCadastro('n', cod, function(d){ gid('nResumo').innerHTML = '<div><small>Tipo</small>Análise fora de evento</div><div><small>Parceiro</small><b>'+cod+' - </b>'+linkParc(cod, d.NOMEPARC||'')+'</div>'; });
  axCarregar('n', cod);
  carregarTimeline('n', cod);
  gid('nAnalise').scrollIntoView({behavior:'smooth', block:'start'});
}

/* ===================== HISTÓRICO DE ANÁLISE ===================== */
function carregarHistorico(){
  var body = gid('hBody');
  if(!HIST_COD && !gid('hBusca').value.trim() && !gid('hIni').value && !gid('hFim').value){
    body.innerHTML = '<tr><td colspan="12" class="vazio">Informe um parceiro ou um período (data inicial e/ou final) e clique em Buscar.</td></tr>';
    gid('hQtd').textContent = '-'; gid('hParc').textContent = '-'; return;
  }
  body.innerHTML = '<tr><td colspan="12" class="vazio">Carregando...</td></tr>';
  var w = [], t = gid('hBusca').value.trim();
  if(HIST_COD) w.push('A.CODPARC = '+HIST_COD); else if(t) w.push(condParceiro(t,'P'));
  var ini = gid('hIni').value, fim = gid('hFim').value;
  if(/^\d{4}-\d{2}-\d{2}$/.test(ini)) w.push("A.DHREG >= TO_DATE("+q(dmy(ini))+",'DD/MM/YYYY')");
  if(/^\d{4}-\d{2}-\d{2}$/.test(fim)) w.push("A.DHREG < TO_DATE("+q(dmy(fim))+",'DD/MM/YYYY') + 1");
  [['hEtapa','ETAPA'],['hAcao','ACAO'],['hDec','DECISAO']].forEach(function(p){
    var v = gid(p[0]).value; if(/^\d$/.test(v)) w.push("A."+p[1]+" = "+q(v));
  });
  var sql = "SELECT * FROM (SELECT A.NUANALISE, A.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF,"
    +" TO_CHAR(A.DHREG,'DD/MM/YYYY HH24:MI') AS DHREG, A.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU,"
    +" A.ETAPA, A.ACAO, A.DECISAO, A.NUNOTA, A.EVENTO, A.VLRSOLICIT, A.VLRLIB, A.LIMANT, A.LIMNOVO,"
    +" "+TXT('A.PARECER',300)+" AS PARECER, TO_CHAR(A.DHREG,'YYYYMMDDHH24MISS') AS SK,"
    +" "+qtdAnxSQL('A.CODPARC', true)+" AS QTDANX"
    +" FROM AD_ANALISECRED A LEFT JOIN TGFPAR P ON P.CODPARC = A.CODPARC LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU"
    +(w.length ? " WHERE "+w.join(' AND ') : "")
    +" ORDER BY A.DHREG DESC, A.NUANALISE DESC) WHERE ROWNUM <= 500";
  // solicitações dos vendedores também entram no histórico (não entram quando há filtro de etapa/ação/decisão, que são da análise)
  var semFiltroAna = !/^\d$/.test(gid('hEtapa').value) && !/^\d$/.test(gid('hAcao').value) && !/^\d$/.test(gid('hDec').value);
  var ws = [];
  if(HIST_COD) ws.push('S.CODPARC = '+HIST_COD); else if(t) ws.push(condParceiro(t,'P'));
  if(/^\d{4}-\d{2}-\d{2}$/.test(ini)) ws.push("S.DTSOLICIT >= TO_DATE("+q(dmy(ini))+",'DD/MM/YYYY')");
  if(/^\d{4}-\d{2}-\d{2}$/.test(fim)) ws.push("S.DTSOLICIT < TO_DATE("+q(dmy(fim))+",'DD/MM/YYYY') + 1");
  var sqlS = "SELECT * FROM (SELECT S.NUREG, S.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF,"
    +" TO_CHAR(S.DTSOLICIT,'DD/MM/YYYY HH24:MI') AS DH, TO_CHAR(S.DTSOLICIT,'YYYYMMDDHH24MISS') AS SK, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU,"
    +" S.TIPO, S.STATUS, "+TXT('S.OBSERVACAO',300)+" AS OBS,"
    +" (SELECT COUNT(*) FROM TSIANX X WHERE X.NOMEINSTANCIA = '"+ENT_SOL+"' AND X.PKREGISTRO IN (TO_CHAR(S.NUREG)||'_"+ENT_SOL+"', TO_CHAR(S.NUREG))) AS QTDANX"
    +" FROM "+ENT_SOL+" S LEFT JOIN TGFPAR P ON P.CODPARC = S.CODPARC LEFT JOIN TSIUSU U ON U.CODUSU = S.CODUSU"
    +(ws.length ? " WHERE "+ws.join(' AND ') : "")+" ORDER BY S.DTSOLICIT DESC, S.NUREG DESC) WHERE ROWNUM <= 300";
  function montar(rows, sols){
    var parc = {}; rows.forEach(function(r){ parc[r.CODPARC]=1; }); sols.forEach(function(r){ if(r.CODPARC) parc[r.CODPARC]=1; });
    var todos = rows.map(function(r){ return {sk:String(r.SK||''), a:r}; }).concat(sols.map(function(r){ return {sk:String(r.SK||''), s:r}; }));
    todos.sort(function(x,y){ return x.sk<y.sk ? 1 : x.sk>y.sk ? -1 : 0; });
    gid('hQtd').textContent = todos.length; gid('hParc').textContent = Object.keys(parc).length;
    if(!todos.length){ body.innerHTML = '<tr><td colspan="12" class="vazio">Nenhum registro encontrado para os filtros.</td></tr>'; return; }
    body.innerHTML = todos.map(function(it){
      if(it.s){
        var r = it.s, obs = nl(r.OBS||'').split(/\n*--- Resposta do vendedor \(/)[0].replace(/\s+/g,' ');
        return '<tr'+(r.CODPARC ? ' class="clk" onclick="abrirFicha('+parseInt(r.CODPARC,10)+')"' : '')+'>'
          +'<td><span class="tag" title="Solicitação do vendedor">S#'+esc(r.NUREG)+'</span></td><td>'+esc(r.DH)+'</td>'
          +'<td>'+(r.CODPARC ? '<b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC||'') : '<span class="tag warn">Novo cadastro</span>')+'</td>'
          +'<td>'+esc(fmtCnpj(r.CGC_CPF))+'</td>'
          +'<td><span class="tag">Vendedor</span> <span class="tag dir">'+esc(TIPOS[String(r.TIPO)]||r.TIPO||'')+'</span></td>'
          +'<td>'+tagStatusSol(r.STATUS)+'</td><td>'+esc(r.NOMEUSU||'')+'</td><td></td><td class="num"></td><td class="num"></td>'
          +'<td title="'+esc(obs)+'">'+esc(obs.length>90 ? obs.substr(0,90)+'...' : obs)+'</td>'
          +'<td class="num">'+(Number(r.QTDANX)||0)+'</td></tr>';
      }
      var r = it.a, par = nl(r.PARECER||'').replace(/\s+/g,' ');
      return '<tr class="clk" onclick="abrirFicha('+parseInt(r.CODPARC,10)+','+parseInt(r.NUANALISE,10)+')">'
        +'<td>'+esc(r.NUANALISE)+'</td><td>'+esc(r.DHREG)+'</td>'
        +'<td><b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC||'')+'</td><td>'+esc(fmtCnpj(r.CGC_CPF))+'</td>'
        +'<td><span class="tag">'+esc(ETAPAS[String(r.ETAPA)]||r.ETAPA||'')+'</span> <span class="tag dir">'+esc(ACOES[String(r.ACAO)]||r.ACAO||'')+'</span></td>'
        +'<td>'+tagDec(r.DECISAO)+'</td><td>'+esc(r.NOMEUSU||'')+'</td>'
        +'<td>'+(r.EVENTO?'<span class="tag">'+esc(r.EVENTO)+'</span> ':'')+(r.NUNOTA?linkNota(r.NUNOTA):'')+'</td>'
        +'<td class="num">'+brlN(r.LIMANT)+'</td><td class="num">'+brlN(r.LIMNOVO)+'</td>'
        +'<td title="'+esc(par)+'">'+esc(par.length>90 ? par.substr(0,90)+'...' : par)+'</td>'
        +'<td class="num">'+(Number(r.QTDANX)||0)+'</td></tr>';
    }).join('');
  }
  execSQL(sql, function(rows){
    if(!semFiltroAna){ montar(rows, []); return; }
    execSQL(sqlS, function(sols){ montar(rows, sols); }, function(){ montar(rows, []); });
  }, function(m){ body.innerHTML = '<tr><td colspan="12" class="vazio">Erro ao ler o histórico: '+esc(m)+'</td></tr>'; });
}

/* ===================== FICHA DO PARCEIRO ===================== */
function abrirFicha(cod, destaque){
  ST.f = {cod:cod, tlBox:'fTL', destaque:destaque};
  AX.f = {cod:cod, itens:[]};
  gid('fTitulo').textContent = 'Ficha do parceiro '+cod;
  gid('fCad').innerHTML = '<dd>Carregando...</dd>';
  gid('fUp').innerHTML = '';
  gid('fTL').innerHTML = ''; gid('axG_f').innerHTML = ''; gid('axL_f').innerHTML = '';
  gid('ovDet').style.display = 'flex';
  var sql = "SELECT P.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.TIPPESSOA, "+TXT('P.IDENTINSCESTAD',20)+" AS IE, P.CEP,"
    +" "+TXT('E.NOMEEND',100)+" AS NOMEEND, "+TXT('P.COMPLEMENTO',60)+" AS COMPLEMENTO, "+TXT('B.NOMEBAI',100)+" AS NOMEBAI,"
    +" "+TXT('C.NOMECID',100)+" AS NOMECID, "+TXT('P.TELEFONE',20)+" AS TELEFONE, "+TXT('P.EMAIL',80)+" AS EMAIL, P.LIMCRED,"
    +" "+TXTNL('P.OBSERVACOES',OBS_MAX)+" AS OBSERVACOES, P.AD_AVADIRETORIA AS AVADIR"
    +" FROM TGFPAR P LEFT JOIN TSIEND E ON E.CODEND = P.CODEND LEFT JOIN TSIBAI B ON B.CODBAI = P.CODBAI LEFT JOIN TSICID C ON C.CODCID = P.CODCID"
    +" WHERE P.CODPARC = "+cod;
  execSQL(sql, function(rows){
    if(!rows.length){ gid('fCad').innerHTML = '<dd>Parceiro não encontrado.</dd>'; return; }
    var p = rows[0];
    gid('fTitulo').textContent = 'Ficha do parceiro '+cod+' - '+(p.NOMEPARC||'');
    function li(k,v){ return '<dt>'+k+'</dt><dd>'+(v==null||v===''?'<span class="peq">-</span>':v)+'</dd>'; }
    gid('fCad').innerHTML =
       li('Cód. Parceiro','<b>'+esc(p.CODPARC)+'</b>')
      +li('Nome',linkParc(p.CODPARC, p.NOMEPARC))
      +li('Tipo de pessoa', p.TIPPESSOA==='J'?'Jurídica':(p.TIPPESSOA==='F'?'Física':esc(p.TIPPESSOA)))
      +li('CNPJ / CPF',esc(fmtCnpj(p.CGC_CPF)))
      +li('Insc. Estadual',esc(p.IE))
      +li('CEP',esc(p.CEP))
      +li('Endereço',esc(p.NOMEEND))
      +li('Complemento',esc(p.COMPLEMENTO))
      +li('Bairro',esc(p.NOMEBAI))
      +li('Cidade',esc(p.NOMECID))
      +li('Telefone',esc(p.TELEFONE))
      +li('E-mail',esc(p.EMAIL))
      +li('Limite atual','<b>'+brlN(p.LIMCRED)+'</b>')
      +li('Status', String(p.AVADIR)==='1' ? '<span class="tag dir">Pendente diretoria</span>' : '<span class="tag">Com o financeiro</span>')
      +li('Observações antigas', nl(p.OBSERVACOES).trim() ? '<div class="aviso-hist">Cliente com histórico antigo, anterior à tela de análise de crédito.</div><div style="white-space:pre-wrap">'+esc(nl(p.OBSERVACOES))+'</div>' : '');
    ST.f.obsAnt = nl(p.OBSERVACOES).trim();
    renderTimeline('f');
  }, function(m){ gid('fCad').innerHTML = '<dd>Erro: '+esc(m)+'</dd>'; });
  axCarregar('f', cod, function(){ axRenderGaleria('f'); });
  carregarTimeline('f', cod, destaque);
}
function fecharFicha(){ gid('ovDet').style.display='none'; }

/* ===================== SUGESTÕES AO DIGITAR (parceiro) ===================== */
function sugerir(inputId, boxId, aoEscolher){
  var inp = gid(inputId), box = gid(boxId), tm = null, seq = 0;
  inp.addEventListener('input', function(){
    clearTimeout(tm);
    var t = inp.value.trim();
    if(t.length < 2){ box.style.display = 'none'; return; }
    tm = setTimeout(function(){
      var meu = ++seq;
      var sql = "SELECT * FROM (SELECT P.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF FROM TGFPAR P WHERE "
        +condParceiro(t,'P')+" ORDER BY P.NOMEPARC) WHERE ROWNUM <= 8";
      execSQL(sql, function(rows){
        if(meu !== seq) return;
        if(!rows.length){ box.innerHTML = '<div class="sug-i peq">Nenhum parceiro encontrado</div>'; box.style.display = 'block'; return; }
        box.innerHTML = rows.map(function(r){
          return '<div class="sug-i" data-cod="'+esc(r.CODPARC)+'" data-nome="'+esc(r.NOMEPARC)+'"><b>'+esc(r.CODPARC)+'</b> - '+esc(r.NOMEPARC)+'<small>'+esc(fmtCnpj(r.CGC_CPF))+'</small></div>';
        }).join('');
        box.style.display = 'block';
      }, function(){});
    }, 300);
  });
  box.addEventListener('click', function(e){
    var el = e.target; while(el && el!==box && !(el.className||'').toString().match(/sug-i/)) el = el.parentNode;
    if(!el || el===box || !el.getAttribute('data-cod')) return;
    box.style.display = 'none';
    aoEscolher(parseInt(el.getAttribute('data-cod'),10), el.getAttribute('data-nome')||'');
  });
  document.addEventListener('click', function(e){ if(e.target!==inp && !box.contains(e.target)) box.style.display = 'none'; });
}

/* ===================== LIMITE CONSUMIDO ===================== */
/* Entidade de credito = grupo de empresa (AD_GRUPEMP, limite unico para todos os parceiros do grupo) ou o proprio parceiro (TGFPAR.LIMCRED).
   Utilizado = financeiro a receber em aberto (TGFFIN RECDESP=1, sem baixa, sem provisao, sem TOP de orcamento) + pedidos de venda (TIPMOV P)
   confirmados e pendentes, sem TOP de orcamento (pedido ja consome credito; pedido que ja gerou financeiro em aberto nao e somado de novo). */
var TELA_LIMITE = true;
var LIM_CRIT = 80;        // % a partir do qual o parceiro e considerado critico
var LIM_TOP = 200;        // quantos PJs que mais compraram entram na analise
var PEND_JANELA_SOL = 7;   // dias: solicitacao finalizada aberta ate N dias antes da analise tira a analise da lista "Falta enviar a diretoria"
var LIM_DIAS = 60;        // janela de compras (2 meses)
var LIM_GRUPO_NOME = true;  // tenta ler AD_GRUPEMP.NOMEGRUPO; se a coluna tiver outro nome cai para "Grupo N" sozinho
var LIM_SO_COMISSAO = true;  // true: so conta venda de TOP que calcula comissao (TGFTOP.ATUALCOM = 'C'); NF X e afins ficam de fora
var LIMS = [], LIM_BUSY = false;
/* Trava de perfil: esta tela e do financeiro (Analisar / Salvar e enviar diretoria abrem solicitacao DIRETO para a diretoria).
   Vendedor deve usar a tela "Limite consumido / Meus parceiros" (Solicitar analise -> vai para o financeiro).
   FIN_GRUPOS = grupos de usuario (TSIUSU.CODGRUPO) com acesso; mesma lista da tela Solicitacao de cadastro/analise. Falha de leitura = nao bloqueia. */
var FIN_GRUPOS = [1, 4, 47, 9, 49];
var FIN_OK = true;
var FIN_MSG = 'Esta tela é do financeiro. Para pedir a análise de um parceiro, use a tela "Limite de crédito consumido e meus parceiros" e clique em Solicitar análise.';
execSQL("SELECT CODGRUPO FROM TSIUSU WHERE CODUSU = "+CODUSU_LOGADO, function(rows){
  var g = rows[0] ? parseInt(rows[0].CODGRUPO,10) : NaN;
  FIN_OK = isNaN(g) ? true : (FIN_GRUPOS.indexOf(g) >= 0);
  if(!FIN_OK){ FIN_MSG += ' (Seu usuário: '+CODUSU_LOGADO+' / grupo: '+g+'. Grupos liberados: '+FIN_GRUPOS.join(', ')+'.)'; }
  if(!FIN_OK){ var a = gid('avisoLim'); if(a){ a.textContent = FIN_MSG; a.style.display = 'block'; } }
}, function(){});

function limOrcSQL(a){
  return "NOT EXISTS (SELECT 1 FROM TGFTOP T WHERE T.CODTIPOPER = "+a+".CODTIPOPER AND T.DHALTER = "+a+".DHTIPOPER AND NVL(T.ORCAMENTO,'N') <> 'N')";
}
/* compras: so TOP que calcula comissao */
function limComSQL(a){
  return LIM_SO_COMISSAO ? " AND EXISTS (SELECT 1 FROM TGFTOP TC WHERE TC.CODTIPOPER = "+a+".CODTIPOPER AND TC.DHALTER = "+a+".DHTIPOPER AND TC.ATUALCOM = 'C')" : '';
}
/* financeiro: titulo de nota (NUNOTA > 0) so conta se a TOP da nota calcula comissao; lancamento financeiro (sem nota) conta sempre */
function limFinComSQL(){
  return LIM_SO_COMISSAO ? " AND NOT EXISTS (SELECT 1 FROM TGFTOP TF WHERE TF.CODTIPOPER = F.CODTIPOPER AND TF.DHALTER = F.DHTIPOPER AND NVL(F.NUNOTA,0) > 0 AND NVL(TF.ATUALCOM,'N') <> 'C')" : '';
}
function limSqlTop(){
  return "SELECT * FROM (SELECT C.CODPARC, SUM(C.VLRNOTA) AS VLRCOMPRA, COUNT(*) AS QTDNOTAS, COUNT(DISTINCT TRUNC(C.DTNEG)) AS QTDDIAS,"
    +" TRUNC(SYSDATE) - MAX(TRUNC(C.DTNEG)) AS DIASULT, MAX(TRUNC(C.DTNEG)) - MIN(TRUNC(C.DTNEG)) AS SPAN"
    +" FROM TGFCAB C JOIN TGFPAR P ON P.CODPARC = C.CODPARC"
    +" WHERE C.TIPMOV = 'V' AND C.STATUSNOTA = 'L' AND C.DTNEG >= TRUNC(SYSDATE) - "+LIM_DIAS+" AND P.TIPPESSOA = 'J' AND C.CODPARC > 0"+limComSQL('C')
    +" GROUP BY C.CODPARC ORDER BY SUM(C.VLRNOTA) DESC) WHERE ROWNUM <= "+LIM_TOP;
}
function limSqlCred(cods){
  var L = cods.join(',');
  var base = "(SELECT P.CODPARC, GP.CODGRUP FROM TGFPAR P LEFT JOIN AD_ADPARCGRUPO GP ON GP.CODPARC = P.CODPARC WHERE P.CODPARC IN ("+L+"))";
  var memb = "(SELECT B.CODPARC, B.CODGRUP FROM "+base+" B WHERE B.CODGRUP IS NULL"
    +" UNION SELECT AG.CODPARC, AG.CODGRUP FROM AD_ADPARCGRUPO AG WHERE AG.CODGRUP IN (SELECT B2.CODGRUP FROM "+base+" B2 WHERE B2.CODGRUP IS NOT NULL))";
  var fin = "(SELECT F.CODPARC, SUM(F.VLRDESDOB) AS V FROM TGFFIN F WHERE F.RECDESP = 1 AND NVL(F.PROVISAO,'N') = 'N' AND F.DHBAIXA IS NULL"
    +" AND F.CODPARC IN (SELECT M1.CODPARC FROM "+memb+" M1) AND "+limOrcSQL('F')+limFinComSQL()+" GROUP BY F.CODPARC)";
  var ped = "(SELECT C.CODPARC, SUM(C.VLRNOTA) AS V, COUNT(*) AS Q FROM TGFCAB C WHERE C.TIPMOV = 'P' AND C.STATUSNOTA = 'L' AND C.PENDENTE = 'S'"
    +" AND C.CODPARC IN (SELECT M2.CODPARC FROM "+memb+" M2) AND "+limOrcSQL('C')
    +" AND NOT EXISTS (SELECT 1 FROM TGFFIN F2 WHERE F2.NUNOTA = C.NUNOTA AND F2.RECDESP = 1 AND F2.DHBAIXA IS NULL) GROUP BY C.CODPARC)";
  return "SELECT M.CODPARC, M.CODGRUP, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED, P.AD_AVADIRETORIA AS AVADIR, P.BLOQUEAR, G.VLRLIMITE,"
    +(LIM_GRUPO_NOME ? " "+TXT('G.NOMEGRUPO',60)+" AS NOMEGRUP," : "")
    +" NVL(FIN.V,0) AS VLRFIN, NVL(PED.V,0) AS VLRPED, NVL(PED.Q,0) AS QTDPED,"
    +" (SELECT TO_CHAR(MAX(A.DHREG),'YYYY-MM-DD') FROM AD_ANALISECRED A WHERE A.CODPARC = M.CODPARC) AS ULTANA"
    +" FROM "+memb+" M JOIN TGFPAR P ON P.CODPARC = M.CODPARC LEFT JOIN AD_GRUPEMP G ON G.CODGRUP = M.CODGRUP"
    +" LEFT JOIN "+fin+" FIN ON FIN.CODPARC = M.CODPARC LEFT JOIN "+ped+" PED ON PED.CODPARC = M.CODPARC";
}
function nz(v){ var n = Number(v); return isNaN(n) ? 0 : n; }
/* Junta parceiros do mesmo grupo numa unica linha (limite e consumo do grupo) */
function limAgregar(top, rows){
  var tp = {}; top.forEach(function(t){ tp[String(t.CODPARC)] = t; });
  var ents = {}, ordem = [];
  rows.forEach(function(r){
    var k = r.CODGRUP ? 'G'+r.CODGRUP : 'P'+r.CODPARC;
    var e = ents[k];
    if(!e){
      e = ents[k] = {k:k, grupo:!!r.CODGRUP, codgrup:r.CODGRUP||null, nomegrup:r.NOMEGRUP||'', limite:0, fin:0, ped:0, qtdped:0, membros:0,
        compra:0, notas:0, princ:null, ultana:'', avadir:false, qtdBloq:0};
      ordem.push(e);
    }
    e.membros++;
    e.fin += nz(r.VLRFIN); e.ped += nz(r.VLRPED); e.qtdped += nz(r.QTDPED);
    if(r.CODGRUP){ e.limite = nz(r.VLRLIMITE); } else { e.limite = nz(r.LIMCRED); }
    if(String(r.AVADIR)==='1') e.avadir = true;
    if(String(r.BLOQUEAR)==='S') e.qtdBloq++;
    if(r.ULTANA && String(r.ULTANA) > e.ultana) e.ultana = String(r.ULTANA);
    var t = tp[String(r.CODPARC)];
    if(t){
      e.compra += nz(t.VLRCOMPRA); e.notas += nz(t.QTDNOTAS);
      if(!e.princ || nz(t.VLRCOMPRA) > nz(e.princ.t.VLRCOMPRA)) e.princ = {cod:r.CODPARC, nome:r.NOMEPARC, cnpj:r.CGC_CPF, bloq:String(r.BLOQUEAR||'N'), t:t};
      e.diasUlt = (e.diasUlt==null) ? nz(t.DIASULT) : Math.min(e.diasUlt, nz(t.DIASULT));
    }
  });
  var out = [];
  ordem.forEach(function(e){
    if(!e.princ) return;                       // grupo/parceiro sem compra na janela
    e.usado = e.fin + e.ped;
    e.saldo = e.limite - e.usado;
    e.pct = e.limite > 0 ? (e.usado / e.limite * 100) : null;
    e.semLimite = !(e.limite > 0);
    e.sit = e.semLimite ? 'sem' : (e.pct >= 100 ? 'est' : (e.pct >= LIM_CRIT ? 'crit' : 'ok'));
    var t = e.princ.t, dias = nz(t.QTDDIAS), span = nz(t.SPAN);
    e.intervalo = dias > 1 ? span / (dias - 1) : null;
    e.recor = dias <= 1 ? 'Compra única' : (e.intervalo <= 8 ? 'Semanal' : (e.intervalo <= 16 ? 'Quinzenal' : (e.intervalo <= 35 ? 'Mensal' : 'Esporádica')));
    e.alerta = (e.sit==='est' || e.sit==='crit' || (e.sit==='sem' && e.compra > 0));
    out.push(e);
  });
  return out;
}
function limCarregar(){ carregarLimite(); }
function carregarLimite(){
  if(LIM_BUSY) return;
  LIM_BUSY = true;
  gid('limBody').innerHTML = '<tr><td colspan="11" class="vazio">Carregando...</td></tr>';
  var av = gid('avisoLim'); av.style.display = 'none';
  function fim(){ LIM_BUSY = false; }
  function falha(m){ fim(); LIMS = []; limRender(); av.textContent = 'Não foi possível calcular o limite consumido: '+m; av.style.display = 'block'; }
  execSQL(limSqlTop(), function(top){
    if(!top.length){ fim(); LIMS = []; limRender(); return; }
    var cods = top.map(function(t){ return parseInt(t.CODPARC,10); }).filter(function(n){ return n > 0; });
    execSQL(limSqlCred(cods), function(rows){
      LIMS = limAgregar(top, rows); fim(); limRender();
    }, function(m){
      if(LIM_GRUPO_NOME && /NOMEGRUP|ORA-00904|invalid identifier/i.test(String(m))){ LIM_GRUPO_NOME = false; console.log('[limite] AD_GRUPEMP.NOMEGRUPO nao existe; seguindo sem o nome do grupo'); fim(); carregarLimite(); return; }
      falha(m);
    });
  }, falha);
}
function limFiltradas(){
  var f = gid('limFiltro').value, b = gid('limBusca').value.trim().toLowerCase(), o = gid('limOrd').value;
  var rows = LIMS.filter(function(e){
    if(f==='p50' && !(e.pct!=null && e.pct >= 50)) return false;
    if(f==='crit' && !(e.sit==='crit' || e.sit==='est')) return false;
    if(f==='est' && e.sit!=='est') return false;
    if(f==='sem' && e.sit!=='sem') return false;
    if(b){
      var alvo = (e.princ.cod+' '+e.princ.nome+' '+(e.nomegrup||'')+' '+(e.grupo ? 'grupo '+e.codgrup : '')+' '+(e.princ.cnpj||'')).toLowerCase();
      if(alvo.indexOf(b)<0) return false;
    }
    return true;
  });
  function pctv(e){ return e.pct==null ? -1 : e.pct; }   // sem limite (sem % calculavel) vai para o fim
  rows.sort(function(x,y){
    if(o==='usado') return y.usado - x.usado;
    if(o==='compra') return y.compra - x.compra;
    if(o==='saldo') return x.saldo - y.saldo;
    return (pctv(y) - pctv(x)) || (y.usado - x.usado);
  });
  return rows;
}
function limTag(e){
  if(e.sit==='est') return '<span class="tag no">Estourado</span>';
  if(e.sit==='crit') return '<span class="tag warn">Crítico</span>';
  if(e.sit==='sem') return '<span class="tag inf">Sem limite</span>';
  return '<span class="tag ok">Dentro do limite</span>';
}
function limBloq(e){
  var b = e.princ.bloq==='S' ? '<span class="tag no">Sim</span>' : '<span class="tag ok">Não</span>';
  if(e.grupo && e.qtdBloq) b += '<div class="peq">'+e.qtdBloq+' de '+e.membros+' bloqueado(s) no grupo</div>';
  return b;
}
function limGrupoCel(e){
  return e.grupo ? '<b>'+esc(e.codgrup)+'</b>'+(e.nomegrup ? '<div class="peq">'+esc(e.nomegrup)+'</div>' : '') : '<span class="peq">-</span>';
}
function limBarra(e){
  if(e.pct==null) return '<span class="peq">-</span>';
  var w = Math.min(100, e.pct), cor = e.sit==='est' ? '#c0392b' : (e.sit==='crit' ? '#d98e04' : '#0a9a6b');
  return '<div style="display:flex;align-items:center;gap:8px"><div style="flex:1;min-width:70px;height:8px;background:#e9edf0;border-radius:4px;overflow:hidden"><div style="width:'+w.toFixed(1)+'%;height:100%;background:'+cor+'"></div></div>'
    +'<b style="min-width:52px;text-align:right;color:'+cor+'">'+e.pct.toFixed(1).replace('.',',')+'%</b></div>';
}
function limRender(){
  var rows = limFiltradas(), html = [];
  var crit = 0, est = 0, sem = 0;
  LIMS.forEach(function(e){ if(e.sit==='est'){ est++; crit++; } else if(e.sit==='crit') crit++; else if(e.sit==='sem' && e.compra>0) sem++; });
  rows.forEach(function(e){
    var i = LIMS.indexOf(e);
    var nome = e.grupo
      ? '<span class="tag dir">Grupo '+esc(e.codgrup)+(e.nomegrup ? ' - '+esc(e.nomegrup) : '')+'</span> <span class="peq">'+e.membros+' parceiros</span><div><b>'+esc(e.princ.cod)+'</b> - '+linkParc(e.princ.cod, e.princ.nome||'')+' <span class="peq">(maior comprador)</span></div>'
      : '<b>'+esc(e.princ.cod)+'</b> - '+linkParc(e.princ.cod, e.princ.nome||'')+'<div class="peq">'+esc(fmtCnpj(e.princ.cnpj))+'</div>';
    var rec = '<div><span class="tag">'+esc(e.recor)+'</span></div><div class="peq">'+(e.intervalo!=null ? 'a cada ~'+Math.round(e.intervalo)+' dias · ' : '')+'última compra há '+nz(e.diasUlt)+' dia(s)</div>';
    var ana = e.ultana ? esc(dmy(e.ultana)) : '<span class="peq">Nunca analisado</span>';
    var btn = '<button class="btn" onclick="limAnalisar('+i+')">Analisar</button>';
    html.push('<tr><td>'+nome+'<div>'+limTag(e)+(e.avadir ? ' <span class="tag dir">Pendente diretoria</span>' : '')+'</div></td>'
      +'<td>'+limGrupoCel(e)+'</td><td>'+limBloq(e)+'</td>'
      +'<td class="num">'+(e.semLimite ? '<span class="peq">sem limite</span>' : brl(e.limite))+'</td>'
      +'<td class="num" title="Financeiro em aberto: '+brl(e.fin)+' | Pedidos confirmados e pendentes: '+brl(e.ped)+' ('+e.qtdped+')"><b>'+brl(e.usado)+'</b><div class="peq">fin. '+brl(e.fin)+' · ped. '+brl(e.ped)+'</div></td>'
      +'<td>'+limBarra(e)+'</td>'
      +'<td class="num" style="color:'+(e.saldo<0 ? 'var(--vermelho)' : 'inherit')+'"><b>'+brl(e.saldo)+'</b></td>'
      +'<td class="num">'+brl(e.compra)+'<div class="peq">'+e.notas+' nota(s)</div></td>'
      +'<td>'+rec+'</td><td>'+ana+'</td><td class="num">'+btn+'</td></tr>');
  });
  gid('limBody').innerHTML = html.length ? html.join('') : '<tr><td colspan="11" class="vazio">Nenhum parceiro nesta situação.</td></tr>';
  gid('lkQtd').textContent = LIMS.length; gid('lkCrit').textContent = crit; gid('lkEst').textContent = est; gid('lkSem').textContent = sem;
  gid('limNota').textContent = 'Os '+LIM_TOP+' PJs que mais compraram nos últimos '+LIM_DIAS+' dias (notas de venda confirmadas, só TOP que calcula comissão). Utilizado = financeiro a receber em aberto (títulos de nota só de TOP que calcula comissão; lançamentos financeiros entram) + pedidos de venda confirmados e pendentes (orçamento não entra). Parceiros de grupo de empresa usam o limite e o consumo do grupo todo.';
}
function limAnalisar(i){
  if(!FIN_OK){ toast(FIN_MSG); return; }
  var e = LIMS[i]; if(!e) return;
  var p = e.princ;
  var resumo = '<div><small>'+(e.grupo ? 'Grupo de empresa' : 'Tipo')+'</small><b>'+(e.grupo ? esc(e.codgrup)+(e.nomegrup ? ' - '+esc(e.nomegrup) : '') : 'Limite consumido')+'</b></div>'
    +'<div><small>Bloqueado</small>'+(p.bloq==='S' ? 'Sim' : 'Não')+'</div>'
    +'<div><small>Limite de crédito</small><b>'+(e.semLimite ? 'sem limite' : brl(e.limite))+'</b></div>'
    +'<div><small>Utilizado</small><b>'+brl(e.usado)+'</b></div>'
    +'<div><small>% consumido</small><b>'+(e.pct==null ? '-' : e.pct.toFixed(1).replace('.',',')+'%')+'</b></div>'
    +'<div><small>Saldo disponível</small><b>'+brl(e.saldo)+'</b></div>'
    +'<div><small>Compras ('+LIM_DIAS+' dias)</small>'+brl(e.compra)+' ('+e.notas+' nota(s))</div>'
    +'<div><small>Periodicidade</small>'+esc(e.recor)+(e.intervalo!=null ? ' (~'+Math.round(e.intervalo)+' dias)' : '')+'</div>'
    +(e.grupo ? '<div style="flex-basis:100%" class="peq">O limite vigente é o do <b>grupo</b> (cadastrado em Grupos de Empresa) e vale para os '+e.membros+' parceiros. A análise abaixo é do parceiro '+esc(p.cod)+' (maior comprador) e altera o limite individual dele na TGFPAR.</div>' : '');
  abrirModal({cod:parseInt(p.cod,10), nome:p.nome, sol:null, req:null, criaSolFin:true, resumo:resumo});
}


/* ===================== SOLICITACOES DO FINANCEIRO (TIPO 6) + PENDENCIAS DE ENVIO ===================== */
var APP_FLOW = 'br.com.sankhya.workflow.listatarefa';
var LIMFS = {reqs:[], pend:[]}, LIMFS_BUSY = false;
/* Abre a Lista de Tarefas do Flow (sem parametros abre a lista; com {} vazio ela tenta abrir uma tarefa inexistente) */
function limAbrirFlow(params){
  var fn = null;
  try{ if(typeof openApp === 'function') fn = openApp; }catch(e){}
  try{ if(!fn && window.parent && typeof window.parent.openApp === 'function') fn = window.parent.openApp; }catch(e){}
  try{ if(!fn && window.top && typeof window.top.openApp === 'function') fn = window.top.openApp; }catch(e){}
  if(!fn){ toast('openApp não encontrado nesta tela.'); return; }
  if(params) fn(APP_FLOW, params); else fn(APP_FLOW);
}
/* Abre direto a tarefa da solicitacao (igual ao card): IDINSTPRN = nro da instancia, IDINSTTAR = tarefa atual em TWFITAR */
function limAbrirTarefa(nu){
  var n = parseInt(nu,10);
  if(!n){ limAbrirFlow(); return; }
  execSQL("SELECT MAX(T.IDINSTTAR) AS IT FROM TWFITAR T WHERE T.IDINSTPRN = "+n, function(rows){
    var it = rows[0] && rows[0].IT;
    if(!it){ limAbrirFlow(); return; }
    limAbrirFlow({IDINSTPRN:String(n), IDINSTTAR:String(it)});
  }, function(){ limAbrirFlow(); });
}
function limAviso(tit, html, nu){
  gid('limAvTit').textContent = tit; gid('limAvTxt').innerHTML = html;
  gid('limAvIr').onclick = function(){ limAvFechar(); limAbrirTarefa(nu); };
  gid('ovLimAviso').style.display = 'flex';
}
function limAvFechar(){ gid('ovLimAviso').style.display = 'none'; }
function limAvisoAberta(){
  limAviso('Solicitação aberta',
    'A solicitação foi aberta e a tarefa nasce no Flow em alguns minutos, direto em <b>Analisa e decide</b>.<br><br>Por esta tela só é possível <b>abrir</b> a solicitação. Ela deve ser continuada pela <b>Lista de Tarefas</b>.', 0);
}
function limAvisoFinalizar(req){
  var nu = req && req.NUFLOW;
  limAviso('Não é possível finalizar por aqui',
    'É impossível finalizar esta tarefa por este dashboard (Limite consumido).<br><br>Finalize na <b>Lista de Tarefas</b>'+(nu ? ' (tarefa nº <b>'+esc(nu)+'</b>)' : '')+'.', nu);
}
function limFinCarregar(){
  if(LIMFS_BUSY) return;
  LIMFS_BUSY = true;
  gid('lfBody').innerHTML = '<tr><td colspan="8" class="vazio">Carregando...</td></tr>';
  var av = gid('avisoFs');
  function fim(){ LIMFS_BUSY = false; limFsRender(); }
  var sqlReq = "SELECT * FROM (SELECT S.NUREG, S.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, S.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED,"
    +" P.AD_AVADIRETORIA AS AVADIR, S.NUFLOW, TO_CHAR(S.DTSOLICIT,'DD/MM/YYYY HH24:MI') AS DTSOLICIT, S.TIPO, S.STATUS,"
    +" "+TXTNL('S.OBSERVACAO',OBS_MAX)+" AS OBSERVACAO, "+TXTNL('S.OBSERVACAOFIN',OBS_MAX)+" AS OBSERVACAOFIN"
    +" FROM "+ENT_SOL+" S LEFT JOIN TSIUSU U ON U.CODUSU = S.CODUSU LEFT JOIN TGFPAR P ON P.CODPARC = S.CODPARC"
    +" WHERE S.TIPO = 6 AND (S.STATUS IS NULL OR S.STATUS IN ('1','2','4')) ORDER BY S.DTSOLICIT DESC) WHERE ROWNUM <= 300";
  // pendencia de envio: a ultima movimentacao do parceiro e uma analise salva pelo financeiro, fora de evento e de solicitacao, nao enviada a diretoria
  var sqlPend = "SELECT * FROM (SELECT A.NUANALISE, A.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF, P.LIMCRED, TO_CHAR(A.DHREG,'DD/MM/YYYY HH24:MI') AS DHREG,"
    +" A.LIMNOVO, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, "+CHUNK('A.PARECER',1)+" AS PAR1"
    +" FROM AD_ANALISECRED A JOIN TGFPAR P ON P.CODPARC = A.CODPARC LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU"
    +" WHERE A.NUANALISE = (SELECT MAX(A2.NUANALISE) FROM AD_ANALISECRED A2 WHERE A2.CODPARC = A.CODPARC)"
    +" AND A.ETAPA = '1' AND A.ACAO = '1' AND A.EVENTO IS NULL AND A.NUNOTA IS NULL AND NVL(P.AD_AVADIRETORIA,'2') <> '1' AND A.DHREG >= SYSDATE - 30"
    +" AND NOT EXISTS (SELECT 1 FROM "+ENT_SOL+" S WHERE S.CODPARC = A.CODPARC AND (S.STATUS IS NULL OR S.STATUS IN ('1','2','4')))"
    +" AND NOT EXISTS (SELECT 1 FROM VSILIB L WHERE L.CODPARC = A.CODPARC AND L.DHLIB IS NULL)"
    +" AND NOT EXISTS (SELECT 1 FROM "+ENT_SOL+" S WHERE S.CODPARC = A.CODPARC AND S.STATUS = '3' AND S.DTSOLICIT >= A.DHREG - "+PEND_JANELA_SOL+")"   // analise que atendeu uma solicitacao ja FINALIZADA nao precisa ir para a diretoria
    +" ORDER BY A.NUANALISE DESC) WHERE ROWNUM <= 300";
  execSQL(sqlReq, function(reqs){
    LIMFS.reqs = reqs;
    execSQL(sqlPend, function(pend){ LIMFS.pend = pend; fim(); }, function(m){
      LIMFS.pend = []; fim(); av.insertAdjacentHTML('beforeend', '<div class="peq">Pendências de envio indisponíveis: '+esc(m)+'</div>');
    });
  }, function(m){ LIMFS.reqs = []; LIMFS.pend = []; fim(); av.insertAdjacentHTML('beforeend', '<div class="peq">Solicitações indisponíveis: '+esc(m)+'</div>'); });
}
function limFsRender(){
  var html = [];
  LIMFS.pend.forEach(function(r, i){
    var par = nl(r.PAR1||'').replace(/\s+/g,' ');
    html.push('<tr><td><span class="tag warn">Falta enviar à diretoria</span></td><td><span class="peq">ainda sem solicitação</span></td><td>'+esc(r.DHREG)+'</td><td>'+esc(r.NOMEUSU||'')+'</td>'
      +'<td><b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC||'')+'<div class="peq">'+esc(fmtCnpj(r.CGC_CPF))+'</div></td>'
      +'<td title="'+esc(par)+'">'+esc(par.length>110 ? par.substr(0,110)+'...' : par)+'</td>'
      +'<td class="num">'+brl(r.LIMCRED)+'</td>'
      +'<td class="num"><button class="btn dir" onclick="limFsEnviar('+i+')" title="Abre a análise para enviar à diretoria">Analisar e enviar</button> '
      +'<button class="btn sec" onclick="limFsDescartar('+i+')" title="Tira esta análise da lista (ela continua no histórico)">Descartar</button></td></tr>');
  });
  LIMFS.reqs.forEach(function(r, i){
    var obs = nl(r.OBSERVACAO||'').replace(/\s+/g,' ');
    html.push('<tr><td>'+tagStatusSol(r.STATUS)+' <span class="tag dir">Na diretoria / Flow</span></td>'
      +'<td>'+(r.NUFLOW ? '<b>'+esc(r.NUFLOW)+'</b>' : '<span class="peq">aguardando Flow...</span>')+'</td>'
      +'<td>'+esc(r.DTSOLICIT||'')+'</td><td>'+esc(r.NOMEUSU||'')+'</td>'
      +'<td>'+(r.CODPARC ? '<b>'+esc(r.CODPARC)+'</b> - '+linkParc(r.CODPARC, r.NOMEPARC||'')+'<div class="peq">'+esc(fmtCnpj(r.CGC_CPF))+'</div>' : '-')+'</td>'
      +'<td title="'+esc(obs)+'">'+esc(obs.length>110 ? obs.substr(0,110)+'...' : obs)+'</td>'
      +'<td class="num">'+brl(r.LIMCRED)+'</td>'
      +'<td class="num"><button class="btn dir" '+(r.NUFLOW ? '' : 'disabled ')+'onclick="limAbrirTarefa('+(parseInt(r.NUFLOW,10)||0)+')" title="Abrir a tarefa no Flow">Ir para a tarefa</button> '
      +'<button class="btn sec" onclick="limFsVer('+i+')">Ver</button></td></tr>');
  });
  gid('lfBody').innerHTML = html.length ? html.join('') : '<tr><td colspan="8" class="vazio">Nenhuma solicitação do financeiro pendente.</td></tr>';
  gid('lfAb').textContent = LIMFS.reqs.length; gid('lfPend').textContent = LIMFS.pend.length;
}
function limFsVer(i){ var r = LIMFS.reqs[i]; if(r) abrirReqObj(r); }
/* Descartar pendencia: grava um movimento ACAO 5 no historico do parceiro. Como a lista considera so o ULTIMO movimento (ACAO 1 = salvou, sem envio),
   a analise deixa de aparecer. Nada e apagado: o historico mostra "Pendência descartada". */
function limFsDescartar(i){
  if(typeof FIN_OK !== 'undefined' && !FIN_OK){ toast(FIN_MSG); return; }
  var r = LIMFS.pend[i]; if(!r) return;
  var cod = parseInt(r.CODPARC,10);
  confirmar('Descartar pendência',
    'A análise salva do parceiro <b>'+esc(r.CODPARC)+' - '+esc(r.NOMEPARC||'')+'</b> deixará de aparecer em "Falta enviar à diretoria".<br><br>Ela continua no histórico de análise. Use quando a análise já foi concluída por outro caminho (por exemplo, solicitação finalizada) e não precisa ir para a diretoria.',
    'Descartar', function(){
      var lim = (r.LIMNOVO==null || r.LIMNOVO==='') ? '' : Number(r.LIMNOVO);
      registrarAnalise({CODPARC:cod, ACAO:'5', LIMANT:lim, LIMNOVO:lim, PARECER:'Pendência de envio à diretoria descartada.'}, function(){
        toast('Pendência do parceiro '+cod+' descartada.');
        limFinCarregar();
      }, function(m){ toast('Não foi possível descartar: '+m); });
    });
}
function limFsEnviar(i){
  var r = LIMFS.pend[i]; if(!r) return;
  abrirModal({cod:parseInt(r.CODPARC,10), nome:r.NOMEPARC, sol:null, req:null, criaSolFin:true,
    resumo:'<div><small>Tipo</small><b>Análise salva (falta enviar à diretoria)</b></div><div><small>Salva em</small>'+esc(r.DHREG)+'</div><div><small>Usuário</small>'+esc(r.NOMEUSU||'')+'</div>'
      +'<div><small>Limite gravado</small><b>'+brlN(r.LIMNOVO)+'</b></div>'});
}
/* ===================== INICIALIZAÇÃO ===================== */
(function init(){
  /* Nova analise fica visivel nesta tela */
  // período inicial: do 1º dia do mês até hoje
  var hoje = new Date(), ini = new Date(hoje.getFullYear(), hoje.getMonth(), 1);
  gid('dtFim').value = iso(hoje); gid('dtIni').value = iso(ini);
  irVisao('EV');
  initForm('m'); initForm('n');
  gid('nUp').innerHTML = '';
  gid('mUp').innerHTML = uploadHTML('m');
  gid('btnAtualizar').onclick = carregar;
  gid('fEvento').onchange = render;
  gid('fStatus').onchange = render;
  gid('fBusca').oninput = function(){ render(); renderSol(); };
  gid('fTipo').onchange = renderSol;
  gid('btnFechar').onclick = fechar; gid('btnCancelar').onclick = fechar;
  gid('btnSalvar').onclick = function(){ salvarAnalise('m'); };
  gid('btnNSalvar').onclick = function(){ salvarAnalise('n'); };
  gid('btnSalvarEnv').textContent = (PERFIL==='DIR') ? 'Salvar e enviar financeiro' : 'Salvar e enviar diretoria';
  gid('btnSalvarEnv').onclick = function(){ salvarAnalise('m', {enviar: (PERFIL==='DIR' ? 'FIN' : 'DIR')}); };
  if(PERFIL==='FIN') gid('btnNSalvarEnv').onclick = function(){ salvarAnalise('n', {enviar:'DIR'}); }; else gid('btnNSalvarEnv').style.display = 'none';
  gid('btnEnviar').onclick = function(){ if(ST.m && ST.m.cod) enviarFinanceiroCod(ST.m.cod, ST.m.sol); };
  gid('pagAtu').onclick = function(){ pagCarregar(true); };
  gid('pagPer').onchange = function(){ pagCarregar(true); };
  gid('pagFil').onchange = function(){ pagRender(); };
  gid('btnFFechar').onclick = fecharFicha;
  gid('btnNBuscar').onclick = novaBuscar;
  gid('nBusca').onkeydown = function(e){ if(e.key==='Enter') novaBuscar(); };
  gid('btnHBuscar').onclick = carregarHistorico;
  gid('hBusca').onkeydown = function(e){ if(e.key==='Enter') carregarHistorico(); };
  gid('lb').onclick = function(e){ if(e.target===this) fecharLb(); };
  sugerir('nBusca','nSug', function(cod, nome){ gid('nBusca').value = cod+' - '+nome; gid('nResultados').innerHTML=''; novaSelecionar(cod); });
  sugerir('hBusca','hSug', function(cod, nome){ gid('hBusca').value = cod+' - '+nome; HIST_COD = cod; carregarHistorico(); });
  gid('hBusca').addEventListener('input', function(){ HIST_COD = null; });
  gid('btnLimAtualizar').onclick = carregarLimite;
  gid('limFiltro').onchange = limRender; gid('limOrd').onchange = limRender; gid('limBusca').oninput = limRender;
  carregar();
})();
</script>
</body>
</html>
