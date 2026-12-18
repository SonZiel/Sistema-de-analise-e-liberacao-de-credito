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
<title>Solicitação de análise e cadastro</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<snk:load/>
<style>
  :root{ --verde:#0a9a6b; --verde-esc:#067a55; --borda:#e1e6ea; --fundo:#f4f6f8; --txt:#1f2d3a; --cinza:#6b7a88; --vermelho:#c0392b; --ambar:#d98e04; --azul:#2563a8; }
  *{box-sizing:border-box}
  body{margin:0;font-family:Segoe UI,Arial,sans-serif;font-size:13px;color:var(--txt);background:var(--fundo)}
  .wrap{padding:14px 18px;max-width:1300px}
  h1{font-size:18px;margin:0 0 2px}
  .sub{color:var(--cinza);margin-bottom:12px}
  .card{background:#fff;border:1px solid var(--borda);border-radius:8px;padding:14px 16px;margin-bottom:14px}
  .sec{font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--verde-esc);margin:0 0 10px;padding-bottom:4px;border-bottom:1px solid var(--borda)}
  label{display:block;font-size:11px;color:var(--cinza);margin-bottom:3px}
  input,select,textarea{font:inherit;padding:7px 9px;border:1px solid var(--borda);border-radius:5px;background:#fff;color:var(--txt);width:100%}
  button{font:inherit;cursor:pointer;border:0;border-radius:5px;padding:8px 16px}
  .btn{background:var(--verde);color:#fff}.btn:hover{background:var(--verde-esc)}
  .btn.sec{background:#e9edf0;color:var(--txt)}
  .btn.mini{padding:4px 10px;font-size:12px}
  .btn:disabled{opacity:.5;cursor:not-allowed}
  .grid{display:grid;grid-template-columns:repeat(12,1fr);gap:12px}
  .c4{grid-column:span 4}.c6{grid-column:span 6}.c8{grid-column:span 8}.c12{grid-column:span 12}
  @media(max-width:800px){.c4,.c6,.c8{grid-column:span 12}}
  .dica{background:#eef6f3;border:1px solid #d3ebe2;border-radius:6px;padding:8px 12px;color:var(--verde-esc);margin-top:10px}
  .req{color:var(--vermelho)}
  .peq{font-size:11px;color:var(--cinza)}
  .msg{font-size:12px;margin-right:auto}.msg.ok{color:var(--verde-esc)}.msg.err{color:var(--vermelho)}
  table{width:100%;border-collapse:collapse}
  th{background:#eef2f4;text-align:left;padding:8px;font-size:11px;text-transform:uppercase;color:var(--cinza)}
  td{padding:8px;border-top:1px solid var(--borda);vertical-align:top}
  .tag{display:inline-block;padding:2px 8px;border-radius:10px;font-size:11px;background:#e8f6f0;color:var(--verde-esc);white-space:nowrap}
  .tag.warn{background:#fdf1dc;color:var(--ambar)}.tag.ok{background:#e0f5ec;color:#067a55}.tag.inf{background:#e6eefb;color:var(--azul)}.tag.dir{background:#e6eefb;color:var(--azul)}
  .vazio{padding:24px;text-align:center;color:var(--cinza)}
  .pre{white-space:pre-wrap}
  /* conversa da solicitacao (AD_CADANALISEMSG) */
  .conv{background:#f7f9fa;border:1px solid var(--borda);border-radius:8px;padding:10px;max-height:320px;overflow:auto;display:flex;flex-direction:column;gap:8px}
  .bal{max-width:86%;padding:8px 12px;border-radius:12px;border:1px solid var(--borda);background:#fff}
  .bal.v{align-self:flex-start;border-top-left-radius:2px}
  .bal.f{align-self:flex-end;background:#e8f6f0;border-color:#cdeadf;border-top-right-radius:2px}
  .bal-h{font-size:11px;color:var(--cinza);margin-bottom:3px;display:flex;gap:8px;flex-wrap:wrap;align-items:center}
  .bal-h b{color:var(--txt)}
  .bal-t{white-space:pre-wrap;word-break:break-word}
  .conv-vazio{color:var(--cinza);font-size:12px;text-align:center;padding:6px}
  .ret{background:#f4f9f7;border-left:3px solid var(--verde);padding:6px 10px;border-radius:4px;white-space:pre-wrap}
  .sug{position:absolute;left:0;right:0;top:100%;z-index:60;background:#fff;border:1px solid var(--borda);border-radius:6px;box-shadow:0 8px 24px rgba(0,0,0,.18);display:none;max-height:280px;overflow:auto}
  .sug-i{padding:8px 12px;cursor:pointer;border-bottom:1px solid var(--borda)}.sug-i:hover{background:#eef6f3}.sug-i small{color:var(--cinza);margin-left:8px}
  .ov{position:fixed;inset:0;background:rgba(15,25,35,.5);display:none;align-items:flex-start;justify-content:center;overflow:auto;padding:24px;z-index:50}
  .modal{background:#fff;border-radius:10px;width:min(760px,100%);box-shadow:0 10px 40px rgba(0,0,0,.3)}
  .mh{padding:14px 18px;border-bottom:1px solid var(--borda);display:flex;justify-content:space-between;align-items:center}.mh h2{margin:0;font-size:16px}
  .mb{padding:16px 18px}
  .anx-row{display:flex;align-items:center;gap:10px;padding:9px 12px;border-bottom:1px solid var(--borda)}
  .anx-row:last-child{border-bottom:0}
  .anx-tt{font-size:14px;font-weight:700}
  .lista{border:1px solid var(--borda);border-radius:6px}
  .toast{position:fixed;right:18px;bottom:18px;background:#1f2d3a;color:#fff;padding:10px 16px;border-radius:6px;display:none;z-index:300;max-width:460px}
  .filtros{display:flex;gap:12px;align-items:flex-end;margin-bottom:10px}
</style>
</head>
<body>
<div class="wrap">
  <h1>Solicitação de análise e cadastro</h1>
  <div class="sub">Abra uma demanda para o financeiro: cadastro de cliente, análise de crédito, inclusão em grupo ou reanálise.</div>

  <div class="card">
    <div class="sec">Nova solicitação</div>
    <div class="grid">
      <div class="c6"><label>Tipo de serviço <span class="req">*</span></label>
        <select id="fTipo">
          <option value="">Selecione...</option>
          <option value="1">Cadastro</option>
          <option value="2">Análise de crédito</option>
          <option value="4">Inclusão ao grupo de parceiro</option>
          <option value="5">Reanálise de cadastro</option>
        </select></div>
      <div class="c6" id="wParc" style="position:relative;display:none"><label>Parceiro (código, nome ou CNPJ/CPF) <span class="req">*</span></label>
        <input type="text" id="fParc" placeholder="Comece a digitar..." autocomplete="off">
        <div class="sug" id="sugParc"></div>
        <div class="peq" id="parcSel" style="margin-top:3px"></div></div>
      <div class="c12"><label>Observação <span class="req" id="reqObs"></span></label>
        <textarea id="fObs" rows="4" placeholder="Informe o que o financeiro precisa saber"></textarea></div>
      <div class="c6" id="wEmail" style="display:none"><label>E-mail do cliente <span class="req">*</span></label>
        <input type="email" id="fEmail" maxlength="100" placeholder="exemplo@empresa.com.br" autocomplete="off"></div>
      <div class="c6" id="wCel" style="display:none"><label>Celular do cliente <span class="req">*</span></label>
        <input type="text" id="fCel" maxlength="15" placeholder="(00) 00000-0000" autocomplete="off" inputmode="tel"></div>
      <div class="c4"><label>Descrição do anexo (máx. 20 caracteres)</label><input type="text" id="fDesc" maxlength="20" placeholder="Ex: Ficha CNPJ"></div>
      <div class="c8"><label>Anexo(s) <span class="req" id="reqAnx"></span></label><input type="file" id="fArq" multiple></div>
    </div>
    <div class="dica" id="dica">Selecione o tipo de serviço.</div>
    <div style="display:flex;gap:10px;align-items:center;margin-top:12px">
      <span class="msg" id="msg"></span>
      <button class="btn" id="btnEnviar">Enviar solicitação</button>
    </div>
  </div>

  <div class="card">
    <div class="sec">Minhas solicitações</div>
    <div class="filtros">
      <div style="width:200px"><label>Status</label><select id="lStatus"><option value="">Todos</option><option value="1">Aberto</option><option value="4">Em andamento</option><option value="2">Pendente</option><option value="3">Finalizado</option></select></div>
      <div id="wMinhas" style="width:200px;display:none"><label>Exibir</label><select id="lMinhas"><option value="">Todas as solicitações</option><option value="1">Somente as minhas</option></select></div>
      <div><button class="btn sec" id="btnAtualizar">Atualizar</button></div>
      <div class="peq" id="avisoTudo" style="display:none;align-self:center">Seu grupo permite visualizar as solicitações de todos os usuários.</div>
    </div>
    <div style="overflow:auto">
      <table>
        <thead><tr><th>Nº</th><th>Data</th><th>Solicitante</th><th>Tipo</th><th>Parceiro</th><th>Status</th><th>Minha observação</th><th>Retorno do financeiro</th><th>Anexos</th></tr></thead>
        <tbody id="lBody"><tr><td colspan="9" class="vazio">Carregando...</td></tr></tbody>
      </table>
    </div>
  </div>
</div>

<div class="ov" id="ovAnx"><div class="modal">
  <div class="mh"><h2 id="aTitulo">Anexos</h2><button class="btn sec" onclick="gid('ovAnx').style.display='none'">Fechar</button></div>
  <div class="mb"><div class="lista" id="aLista"></div></div>
</div></div>
<div class="ov" id="ovResp"><div class="modal">
  <div class="mh"><h2 id="rTitulo">Conversa da solicitação</h2><button class="btn sec" onclick="fecharResp()">Fechar</button></div>
  <div class="mb">
    <div class="conv" id="rConv" style="margin-bottom:12px"></div>
    <div id="rResponder">
      <label>Sua mensagem <span class="req">*</span></label>
      <textarea id="rTexto" rows="4" placeholder="Escreva a mensagem para o financeiro"></textarea>
      <div class="grid" style="margin-top:10px">
        <div class="c4"><label>Descrição do anexo (máx. 20 caracteres)</label><input type="text" id="rDesc" maxlength="20" placeholder="Ex: Comprovante"></div>
        <div class="c8"><label>Anexo(s) (opcional)</label><input type="file" id="rArq" multiple></div>
      </div>
      <div style="display:flex;gap:10px;align-items:center;margin-top:12px"><span class="msg" id="rMsg"></span><button class="btn" id="rBtn" onclick="enviarResposta()">Enviar mensagem</button></div>
      <div class="peq" style="margin-top:8px">A mensagem entra na conversa e o financeiro é avisado. Se a solicitação estiver Pendente, ela volta para o financeiro com o status Aberto; nos demais status, o status é mantido.</div>
    </div>
    <div class="peq" id="rSomenteLeitura" style="display:none">Solicitação finalizada. Para um novo assunto, abra uma nova solicitação.</div>
  </div>
</div></div>
<div class="toast" id="toast"></div>

<script>
var CODUSU_LOGADO = parseInt('<%= codUsuLogado %>',10) || 0;
var ENT_SOL = 'AD_CADANALISE';
// Usuários cujo grupo (TSIUSU.CODGRUPO) está nesta lista visualizam as solicitações de TODOS; os demais, só as próprias
var GRUPOS_VE_TUDO = [1, 47, 9];
var VE_TUDO = false;
var TIPOS = {'1':'Cadastro','2':'Análise de crédito','3':'Cadastro e análise de crédito','4':'Inclusão ao grupo de parceiro','5':'Reanálise de cadastro','6':'Análise do financeiro'};
var STATUS_SOL = {'1':'Aberto','2':'Pendente','3':'Finalizado','4':'Em andamento'};
var DEBUG_ANEXO = true;
// Regras por tipo: parc = exige parceiro já cadastrado | obs = observação obrigatória | anx = anexo obrigatório
var REGRAS = {
  '1': {parc:false, obs:true,  anx:true,  contato:true, dica:'Cadastro: descreva a solicitação e anexe a ficha do CNPJ. O financeiro fará o cadastro e retornará aqui.'},
  '2': {parc:true,  obs:false, anx:false, contato:true, dica:'Análise de crédito: selecione o parceiro já cadastrado. Anexos e observação ajudam o financeiro.'},
  '3': {parc:false, obs:true,  anx:true,  contato:true, dica:'Cadastro e análise de crédito: descreva a solicitação e anexe a ficha do CNPJ. O financeiro cadastra e analisa.'},
  '4': {parc:true,  obs:false, anx:false, contato:true, dica:'Inclusão ao grupo de parceiro: selecione o parceiro e informe na observação o grupo desejado.'},
  '5': {parc:true,  obs:false, anx:false, contato:true, dica:'Reanálise de cadastro: selecione o parceiro e informe o motivo da reanálise na observação.'}
};
var PARC_SEL = null, LISTA = [], ANX = [];
var CONTATO_OK = true;   // false = campos EMAIL/CELULAR ainda nao existem em AD_CADANALISE (tela segue funcionando sem eles)

/* ===== infra ===== */
function gid(i){ return document.getElementById(i); }
function esc(s){ return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];}); }
function q(v){ return "'" + String(v).replace(/'/g,"''") + "'"; }
function toast(m){ var t=gid('toast'); t.textContent=m; t.style.display='block'; clearTimeout(toast._t); toast._t=setTimeout(function(){t.style.display='none';},6000); }
function pad(n){ return String(n).padStart(2,'0'); }
function agoraBR(){ var d=new Date(); return pad(d.getDate())+'/'+pad(d.getMonth()+1)+'/'+d.getFullYear()+' '+pad(d.getHours())+':'+pad(d.getMinutes())+':'+pad(d.getSeconds()); }
function fmtCnpj(v){
  var s = String(v==null?'':v).replace(/\D/g,'');
  if(s.length===14) return s.replace(/(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})/,'$1.$2.$3/$4-$5');
  if(s.length===11) return s.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/,'$1.$2.$3-$4');
  return String(v==null?'':v);
}
function msgServidor(j){ var m = j && j.statusMessage; if(!m) return ''; try{ return decodeURIComponent(escape(atob(m))); }catch(e){ return m; } }
function TXT(col, tam){ return "REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR("+col+",1,"+(tam||4000)+")),CHR(13),' '),CHR(10),' '),CHR(9),' ')"; }
function TXTNL(col, tam){ return "REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR("+col+",1,"+(tam||3800)+")),CHR(13),''),CHR(10),'~NL~'),CHR(9),' ')"; }
function nl(s){ return String(s==null?'':s).replace(/~NL~/g,'\n'); }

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
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'},
    body: JSON.stringify({serviceName:'DbExplorerSP.executeQuery', requestBody:{sql:sql, outputType:'json'}})
  }).then(function(r){return r.arrayBuffer();}).then(function(buf){
    var t; try{ t = new TextDecoder('utf-8',{fatal:true}).decode(buf); }catch(e){ t = new TextDecoder('windows-1252').decode(buf); }
    var j; try{ j = JSON.parse(t); }catch(e){ console.log('[execSQL] retorno cru:', t); throw new Error('Retorno inválido do servidor'); }
    if(String(j.status) !== '1'){ throw new Error(msgServidor(j) || 'Erro na consulta'); }
    var meta = (j.responseBody.fieldsMetadata||[]).map(function(f){return f.name;});
    ok((j.responseBody.rows||[]).map(function(row){ var o={}; for(var i=0;i<meta.length;i++){ o[meta[i]] = row[i]; } return o; }));
  }).catch(function(e){ console.log('[execSQL] erro:', e, sql); (err||function(m){ toast('Erro: '+m); })(e.message||String(e)); });
}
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
  }).catch(function(e){ console.log('[dsSave] erro:', e); err(e.message||String(e)); });
}

/* ===== anexos (TSIANX): entidade AD_CADANALISE, pk = NUREG ===== */
function enviarUmAnexo(pk, arq, desc){
  var sk = 'ANEXO_SISTEMA_'+ENT_SOL+'_'+pk;
  return fetch('/mge/sessionUpload.mge?sessionkey='+encodeURIComponent(sk)+'&fitem=S&salvar=S&useCache=N', {method:'GET', credentials:'same-origin'})
    .then(function(r){ if(!r.ok) throw new Error('registro da chave HTTP '+r.status); return r.text(); })
    .then(function(){
      var fd = new FormData(); fd.append('arquivo', arq, arq.name);
      return fetch('/mge/sessionUpload.mge?salvar=S', {method:'POST', credentials:'same-origin', body:fd});
    })
    .then(function(r){ if(!r.ok) throw new Error('upload HTTP '+r.status); return r.text(); })
    .then(function(){
      var payload = {serviceName:'AnexoSistemaSP.salvar', requestBody:{params:{
        pkEntity:String(pk), keySession:sk, nameEntity:ENT_SOL, description:String(desc).substring(0,20), keyAttach:'', typeAcess:'ALL', typeApres:'GLO',
        nuAttach:'', nameAttach:arq.name, fileSelect:1, oldFile:''}}};
      return fetch('/mge/service.sbr?serviceName=AnexoSistemaSP.salvar&outputType=json', {
        method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
      }).then(function(r){return r.json();});
    })
    .then(function(res){
      if(DEBUG_ANEXO) console.log('[ANEXO] retorno:', JSON.stringify(res));
      if(res && String(res.status)==='1') return res;
      throw new Error(msgServidor(res)||JSON.stringify(res));
    });
}
function enviarLote(pk, arqs, desc){
  var ok = 0, falhas = [], cadeia = Promise.resolve();
  arqs.forEach(function(arq){
    cadeia = cadeia.then(function(){
      return enviarUmAnexo(pk, arq, desc||arq.name).then(function(){ ok++; })
        .catch(function(e){ falhas.push(arq.name+': '+(e.message||e)); });
    });
  });
  return cadeia.then(function(){ return {ok:ok, falhas:falhas}; });
}
// A chave de download é de uso único: pede uma nova a cada abertura
function achaChave(o){
  if(o==null) return null;
  if(typeof o==='string') return (o.indexOf('ARQUIVOANEXO')===0 || (/^[A-Za-z0-9_]{24,}$/.test(o) && o.indexOf('ARQUIVOANEXO')>-1)) ? o : null;
  if(typeof o==='object'){ for(var k in o){ if(Object.prototype.hasOwnProperty.call(o,k)){ var r=achaChave(o[k]); if(r) return r; } } }
  return null;
}
function axAbrir(i, baixar){
  var a = ANX[i]; if(!a) return;
  var win = window.open('', '_blank');
  if(!win){ toast('Permita pop-ups para abrir o arquivo.'); return; }
  try{ win.document.write('Preparando o arquivo...'); }catch(e){}
  var payload = {serviceName:'AnexoSistemaSP.baixar', requestBody:{paramsDown:{
    keyAttach:String(a.CHAVEARQUIVO||''), nameAttach:String(a.NOMEARQUIVO||''), nameEntity:ENT_SOL, nuAttach:String(a.NUATTACH||''), pkEntity:String(a.PK||'')}}};
  fetch('/mge/service.sbr?serviceName=AnexoSistemaSP.baixar&outputType=json', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
  }).then(function(r){return r.json();}).then(function(res){
    if(res && res.status && String(res.status)!=='1') throw new Error(msgServidor(res)||'serviço retornou status '+res.status);
    var ch = achaChave(res); if(!ch) throw new Error('o serviço não devolveu a chave do arquivo');
    win.location.href = '/mge/visualizadorArquivos.mge?chaveArquivo='+encodeURIComponent(ch)+(baixar?'&forcarDownload=S':'');
  }).catch(function(e){ try{win.close();}catch(x){} toast('Erro: '+(e.message||e)); });
}
function verAnexos(nureg){
  gid('aTitulo').textContent = 'Anexos da solicitação #'+nureg;
  gid('aLista').innerHTML = '<div class="vazio">Carregando...</div>'; gid('ovAnx').style.display = 'flex';
  var sql = "SELECT A.NUATTACH, A.PKREGISTRO, A.CHAVEARQUIVO, "+TXT('A.NOMEARQUIVO',200)+" AS NOMEARQUIVO, "+TXT('A.DESCRICAO',200)+" AS DESCRICAO,"
    +" TO_CHAR(A.DHCAD,'DD/MM/YYYY HH24:MI') AS DHCAD FROM TSIANX A WHERE A.NOMEINSTANCIA = "+q(ENT_SOL)
    +" AND A.PKREGISTRO IN ("+q(nureg+'_'+ENT_SOL)+","+q(String(nureg))+") ORDER BY A.NUATTACH DESC";
  execSQL(sql, function(rows){
    rows.forEach(function(a){ a.PK = String(a.PKREGISTRO||'').split('_')[0]; });
    ANX = rows;
    gid('aLista').innerHTML = rows.length ? rows.map(function(a,i){
      return '<div class="anx-row"><div style="flex:1;min-width:0"><div class="anx-tt">'+esc((a.DESCRICAO||'').trim() ? a.DESCRICAO : a.NOMEARQUIVO)+'</div>'
        +'<div class="peq">'+esc(a.DESCRICAO ? a.NOMEARQUIVO+' &middot; ' : '')+esc(a.DHCAD||'')+'</div></div>'
        +'<button class="btn sec mini" onclick="axAbrir('+i+',false)">Visualizar</button>'
        +'<button class="btn mini" onclick="axAbrir('+i+',true)">&#x2B07; Baixar</button></div>';
    }).join('') : '<div class="vazio">Nenhum anexo nesta solicitação.</div>';
  }, function(m){ gid('aLista').innerHTML = '<div class="vazio">Erro: '+esc(m)+'</div>'; });
}

/* ===== formulário ===== */
function aplicarTipo(){
  var t = gid('fTipo').value, r = REGRAS[t];
  gid('wParc').style.display = (r && r.parc) ? '' : 'none';
  gid('reqObs').textContent = (r && r.obs) ? '*' : '';
  gid('reqAnx').textContent = (r && r.anx) ? '*' : '';
  var mostraCont = !!(r && r.contato && CONTATO_OK);
  gid('wEmail').style.display = mostraCont ? '' : 'none'; gid('wCel').style.display = mostraCont ? '' : 'none';
  gid('dica').textContent = r ? r.dica : 'Selecione o tipo de serviço.';
  if(!(r && r.parc)){ PARC_SEL = null; gid('fParc').value = ''; gid('parcSel').textContent = ''; }
}

function maskCel(v){ var d=String(v||'').replace(/\D/g,'').substr(0,11); if(d.length>10) return '('+d.substr(0,2)+') '+d.substr(2,5)+'-'+d.substr(7); if(d.length>6) return '('+d.substr(0,2)+') '+d.substr(2,4)+'-'+d.substr(6); if(d.length>2) return '('+d.substr(0,2)+') '+d.substr(2); return d; }
function emailOk(v){ return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v); }
function condParceiro(t){
  var dig = t.replace(/\D/g,''), c = ["UPPER(P.NOMEPARC) LIKE "+q('%'+t.toUpperCase()+'%')];
  if(dig){ c.push("P.CGC_CPF LIKE "+q('%'+dig+'%')); if(dig.length <= 9) c.push("P.CODPARC = "+parseInt(dig,10)); }
  return '('+c.join(' OR ')+')';
}
(function sugerir(){
  var inp = gid('fParc'), box = gid('sugParc'), tm = null, seq = 0;
  inp.addEventListener('input', function(){
    PARC_SEL = null; gid('parcSel').textContent = '';
    clearTimeout(tm);
    var t = inp.value.trim();
    if(t.length < 2){ box.style.display = 'none'; return; }
    tm = setTimeout(function(){
      var meu = ++seq;
      execSQL("SELECT * FROM (SELECT P.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC, P.CGC_CPF FROM TGFPAR P WHERE "+condParceiro(t)+" ORDER BY P.NOMEPARC) WHERE ROWNUM <= 8", function(rows){
        if(meu !== seq) return;
        box.innerHTML = rows.length ? rows.map(function(r){
          return '<div class="sug-i" data-cod="'+esc(r.CODPARC)+'" data-nome="'+esc(r.NOMEPARC)+'"><b>'+esc(r.CODPARC)+'</b> - '+esc(r.NOMEPARC)+'<small>'+esc(fmtCnpj(r.CGC_CPF))+'</small></div>';
        }).join('') : '<div class="sug-i peq">Nenhum parceiro encontrado</div>';
        box.style.display = 'block';
      }, function(){});
    }, 300);
  });
  box.addEventListener('click', function(e){
    var el = e.target; while(el && el!==box && !el.getAttribute('data-cod')) el = el.parentNode;
    if(!el || el===box) return;
    PARC_SEL = {cod:parseInt(el.getAttribute('data-cod'),10), nome:el.getAttribute('data-nome')};
    inp.value = PARC_SEL.cod+' - '+PARC_SEL.nome; gid('parcSel').textContent = 'Parceiro selecionado: '+PARC_SEL.cod; box.style.display = 'none';
  });
  document.addEventListener('click', function(e){ if(e.target!==inp && !box.contains(e.target)) box.style.display = 'none'; });
})();

/* ===================== ABERTURA AUTOMATICA NO SANKHYA FLOW =====================
   Isolado de proposito: usa ListaTarefaSP.startProcess (servico interno do modulo /workflow).
   Qualquer falha aqui e silenciosa para o vendedor: a solicitacao ja foi gravada e segue normal.
   Desligar: FLOW_ATIVO = false.  Requer o campo AD_CADANALISE.NUFLOW (Numero Inteiro). */
var FLOW_ATIVO = false;   // desligado: a tarefa agora nasce pelo inicio Temporal do processo 6 (script 08)
var FLOW_CODPRN = 6;   // 6 - ANALISE E LIBERACAO DE CREDITO
function flowStart(cb, falha){
  var body = {serviceName:'ListaTarefaSP.startProcess', requestBody:{
    param:{codPrn:FLOW_CODPRN},
    clientEventList:{clientEvent:[{$:'br.com.sankhya.workflow.listatarefa.necessita.variavel.inicializacao'}]}
  }};
  fetch('/workflow/service.sbr?serviceName=ListaTarefaSP.startProcess&application=ListaTarefa&outputType=json&preventTransform=false&resourceID=br.com.sankhya.workflow.listatarefa&vss=1', {
    method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  }).then(function(r){return r.text();}).then(function(t){
    var j; try{ j = JSON.parse(t); }catch(e){ console.log('[flow] retorno cru:', t); throw new Error('retorno invalido'); }
    if(String(j.status)!=='1') throw new Error(msgServidor(j)||'recusado');
    var id = j.responseBody && j.responseBody.IDINSTPRN;
    if(!id) throw new Error('sem IDINSTPRN');
    cb(parseInt(id,10));
  }).catch(function(e){ console.log('[flow] nao abriu a tarefa:', e); falha(); });
}
// Sempre chama done() no final (sucesso ou falha). Roda em sequencia, nunca em paralelo com outra chamada /mge.
function abrirTarefaFlow(nu, done){
  if(!FLOW_ATIVO || !nu){ done(); return; }
  flowStart(function(idFlow){
    dsSave(ENT_SOL, 'NUREG', {NUREG:nu}, {NUFLOW:idFlow}, false, function(){ done(); },
      function(m){ console.log('[flow] tarefa '+idFlow+' aberta, mas NUFLOW nao gravado:', m); done(); });
  }, done);
}

function enviar(){
  var msg = gid('msg'), btn = gid('btnEnviar');
  function erro(t){ msg.textContent = t; msg.className = 'msg err'; }
  var tipo = gid('fTipo').value, r = REGRAS[tipo];
  if(!r) return erro('Selecione o tipo de serviço.');
  var obs = gid('fObs').value.trim(), arqs = Array.prototype.slice.call(gid('fArq').files||[]), desc = gid('fDesc').value.trim();
  if(r.parc && !PARC_SEL) return erro('Selecione o parceiro na lista que aparece ao digitar.');
  if(r.obs && !obs) return erro('Preencha a observação.');
  var email = gid('fEmail').value.trim(), cel = gid('fCel').value.replace(/\D/g,'');
  if(r.contato && CONTATO_OK){
    if(!email) return erro('Informe o e-mail do cliente.');
    if(!emailOk(email)) return erro('E-mail inválido.');
    if(!cel) return erro('Informe o celular do cliente.');
    if(cel.length < 10 || cel.length > 11) return erro('Celular inválido: informe DDD + número.');
  }
  if(r.anx && !arqs.length) return erro('Anexe a ficha do cadastro (CNPJ).');
  if(!CODUSU_LOGADO) return erro('Não foi possível identificar o usuário logado.');
  btn.disabled = true; msg.textContent = 'Enviando...'; msg.className = 'msg';
  var dados = {CODUSU:CODUSU_LOGADO, DTSOLICIT:agoraBR(), TIPO:parseInt(tipo,10), STATUS:'1', OBSERVACAO:obs};
  if(r.parc) dados.CODPARC = PARC_SEL.cod;
  if(r.contato && CONTATO_OK){ dados.EMAIL = email; dados.CELULAR = cel; }
  dsSave(ENT_SOL, 'NUREG', null, dados, true, function(){
    function fim(aviso){
      msg.textContent = 'Solicitação enviada ao financeiro.'+(aviso?' '+aviso:''); msg.className = 'msg '+(aviso?'err':'ok');
      toast('Solicitação enviada.');
      gid('fTipo').value = ''; gid('fObs').value = ''; gid('fEmail').value = ''; gid('fCel').value = ''; gid('fArq').value = ''; gid('fDesc').value = ''; aplicarTipo();
      btn.disabled = false; carregarLista();
    }
    function flow(nu, aviso){ abrirTarefaFlow(nu, function(){ fim(aviso); }); }
    execSQL("SELECT MAX(NUREG) AS NU FROM "+ENT_SOL+" WHERE CODUSU = "+CODUSU_LOGADO, function(rows){
      var nu = rows[0] && rows[0].NU;
      if(!arqs.length){ flow(nu, ''); return; }
      if(!nu){ fim('Atenção: não localizei a solicitação para anexar os arquivos. Avise o financeiro.'); return; }
      msg.textContent = 'Enviando anexos...';
      enviarLote(nu, arqs, desc).then(function(res){ flow(nu, res.falhas.length ? 'Falha ao anexar: '+res.falhas.join(' | ') : ''); });
    }, function(m){ fim(arqs.length ? 'Atenção: anexos não enviados ('+m+').' : ''); });
  }, function(m){ erro('Não foi possível enviar: '+m); btn.disabled = false; });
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
  var atual = String(req.STATUS||'1'), mudou = (stt !== atual);
  if(!txt && !cod && !mudou) return err('Escreva a mensagem ao vendedor.');
  if(stt==='2' && !txt) return err('Para deixar a solicitação Pendente, escreva o que o vendedor precisa enviar.');
  if(cod && txt.indexOf(String(cod))<0) txt = 'Parceiro cadastrado - código '+cod+'.'+(txt ? '\n'+txt : '');
  if(!txt) txt = STATUS_AUTO[stt] || 'Status alterado.';
  if(txt.length > MSG_MAX) return err('Mensagem muito longa (máximo '+MSG_MAX+' caracteres).');
  convEnviar(req, '2', txt, stt, cod ? {CODPARC:cod} : null, ok, err);
}

/* ===== minhas solicitações ===== */
function condGrupos(){ return GRUPOS_VE_TUDO.map(function(g){ return parseInt(g,10)||0; }).join(','); }
function carregarLista(){
  var body = gid('lBody'); body.innerHTML = '<tr><td colspan="9" class="vazio">Carregando...</td></tr>';
  var st = gid('lStatus').value, soMinhas = (gid('lMinhas').value==='1');
  // Regra de visualização: o próprio usuário OU usuário de grupo liberado (CODGRUPO em GRUPOS_VE_TUDO)
  var vis = soMinhas ? "S.CODUSU = "+CODUSU_LOGADO
    : "(S.CODUSU = "+CODUSU_LOGADO+" OR EXISTS (SELECT 1 FROM TSIUSU G WHERE G.CODUSU = "+CODUSU_LOGADO+" AND G.CODGRUPO IN ("+condGrupos()+")))";
  var sql = "SELECT * FROM (SELECT S.NUREG, S.CODUSU, "+TXT('U.NOMEUSU',60)+" AS NOMEUSU, TO_CHAR(S.DTSOLICIT,'DD/MM/YYYY HH24:MI') AS DTSOLICIT, S.TIPO, S.STATUS, S.NUFLOW, S.CODPARC, "+TXT('P.NOMEPARC',100)+" AS NOMEPARC,"
    +" "+TXTNL('S.OBSERVACAO',3800)+" AS OBSERVACAO, "+TXTNL('S.OBSERVACAOFIN',3800)+" AS OBSERVACAOFIN,"
    +" (SELECT COUNT(*) FROM TSIANX X WHERE X.NOMEINSTANCIA = '"+ENT_SOL+"' AND X.PKREGISTRO IN (TO_CHAR(S.NUREG)||'_"+ENT_SOL+"', TO_CHAR(S.NUREG))) AS QTDANX,"
    +" (SELECT COUNT(*) FROM "+ENT_MSG+" M WHERE M.NUREG = S.NUREG) AS QTDMSG"
    +" FROM "+ENT_SOL+" S LEFT JOIN TGFPAR P ON P.CODPARC = S.CODPARC LEFT JOIN TSIUSU U ON U.CODUSU = S.CODUSU WHERE "+vis+" AND NVL(S.TIPO,0) <> 6"   // tipo 6 (aberto pelo financeiro na tela Limite consumido) acompanha-se so pela Lista de Tarefas do Flow
    +(st ? " AND NVL(S.STATUS,'1') = "+q(st) : "")+" ORDER BY S.NUREG DESC) WHERE ROWNUM <= 300";
  execSQL(sql, function(rows){
    LISTA = rows;
    if(!rows.length){ body.innerHTML = '<tr><td colspan="9" class="vazio">Nenhuma solicitação encontrada.</td></tr>'; return; }
    body.innerHTML = rows.map(function(r){
      var s = String(r.STATUS||'1'), minha = (parseInt(r.CODUSU,10) === CODUSU_LOGADO), n = Number(r.QTDANX)||0;
      var acoes = '<div style="display:flex;gap:6px;flex-wrap:wrap">'
        + (n ? '<button class="btn sec mini" onclick="verAnexos('+parseInt(r.NUREG,10)+')">&#x1F4CE; '+n+'</button>' : '<span class="peq">0</span>')
        + ((s!=='3' && minha)
            ? '<button class="btn mini" onclick="responder('+parseInt(r.NUREG,10)+')" title="Responder ao financeiro">&#x1F4AC; Responder</button>'
            : '<button class="btn sec mini" onclick="responder('+parseInt(r.NUREG,10)+')" title="Ver a conversa com o financeiro">&#x1F4AC; Conversa'+(Number(r.QTDMSG)>0 ? ' ('+Number(r.QTDMSG)+')' : '')+'</button>')
        + ((s==='1' && minha && !r.NUFLOW) ? '<button class="btn sec mini" style="color:#b3261e" onclick="excluirSol('+parseInt(r.NUREG,10)+')" title="Excluir a solicitação (só Aberta e sem tarefa no Flow)">Excluir</button>' : '')
        + '</div>';
      return '<tr><td>'+esc(r.NUREG)+'</td><td>'+esc(r.DTSOLICIT||'')+'</td><td>'+esc(r.NOMEUSU||'')+'</td><td><span class="tag dir">'+esc(TIPOS[String(r.TIPO)]||r.TIPO||'')+'</span></td>'
        +'<td>'+(r.CODPARC ? '<b>'+esc(r.CODPARC)+'</b> - '+esc(r.NOMEPARC||'') : '<span class="peq">-</span>')+'</td>'
        +'<td><span class="tag '+(s==='3'?'ok':(s==='2'?'warn':'inf'))+'">'+esc(STATUS_SOL[s]||s)+'</span></td>'
        +'<td class="pre">'+esc(nl(r.OBSERVACAO||''))+'</td>'
        +'<td>'+(r.OBSERVACAOFIN ? '<div class="ret">'+esc(nl(r.OBSERVACAOFIN))+'</div>' : '<span class="peq">Aguardando o financeiro</span>')+'</td>'
        +'<td>'+acoes+'</td></tr>';
    }).join('');
  }, function(m){ body.innerHTML = '<tr><td colspan="9" class="vazio">Erro ao ler as solicitações: '+esc(m)+'</td></tr>'; });
}

/* ===== excluir (somente o dono, somente enquanto o status for Aberto) ===== */
function removerRegistro(entidade, pkNome, pkVal, ok, err){
  var pkS = {}, pkN = {}; pkS[pkNome] = String(pkVal); pkN[pkNome] = Number(pkVal);
  var tent = [
    {svc:'DatasetSP.removeRecord', body:{entityName:entidade, standAlone:false, pk:pkS}},
    {svc:'DatasetSP.removeRecord', body:{entityName:entidade, standAlone:false, pk:pkN}},
    {svc:'DatasetSP.removeRecord', body:{entityName:entidade, standAlone:false, pks:[pkS]}},
    {svc:'DatasetSP.removeRecord', body:{entityName:entidade, standAlone:false, records:[{pk:pkS}]}},
    {svc:'CRUDServiceProvider.removeRecord', body:{entityName:entidade, pk:pkS}}
  ], ultimo = '';
  function tentar(n){
    if(n >= tent.length){ err(ultimo || 'sem retorno do servidor'); return; }
    var t = tent[n], payload = {serviceName:t.svc, requestBody:t.body};
    fetch('/mge/service.sbr?serviceName='+t.svc+'&outputType=json', {
      method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify(payload)
    }).then(function(r){return r.text();}).then(function(txt){
      var res = null; try{ res = JSON.parse(txt); }catch(e){}
      console.log('[EXCLUIR] '+entidade+' tentativa '+(n+1)+' =>', txt);
      if(res && String(res.status)==='1'){ ok(); return; }
      var msg = (res && msgServidor(res)) || txt; ultimo = msg;
      if(msg && !/sem mensagem de erro/i.test(msg) && !/servi[cç]o|service|par[aâ]metro|requestBody|nullpointer|invalid|inval/i.test(msg)){ err(msg); return; }
      tentar(n+1);
    }).catch(function(e){ console.log('[EXCLUIR] falhou:', e); ultimo = e.message||String(e); tentar(n+1); });
  }
  tentar(0);
}
function removerSequencia(ent, pkNome, ids, fim){
  var i = 0;
  (function prox(){
    if(i >= ids.length){ fim(); return; }
    removerRegistro(ent, pkNome, ids[i++], prox, function(m){ console.log('[EXCLUIR] '+ent+' '+pkNome+' nao removido:', m); prox(); });
  })();
}
function excluirSol(nureg){
  var r = LISTA.filter(function(x){ return String(x.NUREG)===String(nureg); })[0]; if(!r) return;
  if(parseInt(r.CODUSU,10) !== CODUSU_LOGADO){ toast('Só quem abriu a solicitação pode excluí-la.'); return; }
  // confere o status no banco: o financeiro pode ter mexido depois que a lista foi carregada
  execSQL("SELECT NVL(S.STATUS,'1') AS ST, S.NUFLOW AS NF FROM "+ENT_SOL+" S WHERE S.NUREG = "+parseInt(nureg,10)+" AND S.CODUSU = "+CODUSU_LOGADO, function(rows){
    if(!rows.length){ toast('Solicitação não encontrada.'); carregarLista(); return; }
    if(String(rows[0].ST)!=='1'){ toast('Só é possível excluir solicitações com status Aberto. Esta já está '+(STATUS_SOL[String(rows[0].ST)]||'em andamento')+'.'); carregarLista(); return; }
    if(rows[0].NF){ toast('Não é possível excluir: a solicitação já tem tarefa aberta no Flow (nº '+rows[0].NF+').'); carregarLista(); return; }
    if(!confirm('Excluir a solicitação #'+nureg+'?\n\nEsta ação não pode ser desfeita.')) return;
    var q2 = "SELECT NUMSG AS ID FROM "+ENT_MSG+" WHERE NUREG = "+parseInt(nureg,10);
    var q3 = "SELECT NUATTACH AS ID FROM TSIANX WHERE NOMEINSTANCIA = "+q(ENT_SOL)+" AND PKREGISTRO IN ("+q(nureg+'_'+ENT_SOL)+","+q(String(nureg))+")";
    execSQL(q2, function(msgs){
      execSQL(q3, function(anx){
        var idM = msgs.map(function(x){ return x.ID; }).filter(Boolean), idA = anx.map(function(x){ return x.ID; }).filter(Boolean);
        removerSequencia(ENT_MSG, 'NUMSG', idM, function(){
          removerSequencia('AnexoSistema', 'NUATTACH', idA, function(){
            removerRegistro(ENT_SOL, 'NUREG', nureg, function(){
              toast('Solicitação #'+nureg+' excluída.'); carregarLista();
            }, function(m){ toast('Não foi possível excluir: '+m); carregarLista(); });
          });
        });
      }, function(m){ toast('Erro: '+m); });
    }, function(m){ toast('Erro: '+m); });
  }, function(m){ toast('Erro: '+m); });
}

/* ===== responder (somente o dono, somente enquanto Pendente) ===== */
var RESP = null;
function responder(nureg){
  var r = LISTA.filter(function(x){ return String(x.NUREG)===String(nureg); })[0]; if(!r) return;
  RESP = r;
  var souDono = (parseInt(r.CODUSU,10)===CODUSU_LOGADO);
  var podeResp = (souDono && String(r.STATUS||'1')!=='3');   // o vendedor pode escrever em qualquer status, menos Finalizado
  gid('rTitulo').textContent = 'Solicitação #'+nureg+' - '+(TIPOS[String(r.TIPO)]||'')+' ('+(STATUS_SOL[String(r.STATUS||'1')]||'')+')';
  gid('rTexto').value = ''; gid('rArq').value = ''; gid('rDesc').value = '';
  gid('rMsg').textContent = ''; gid('rMsg').className = 'msg'; gid('rBtn').disabled = false;
  gid('rResponder').style.display = podeResp ? '' : 'none';
  gid('rSomenteLeitura').style.display = (souDono && String(r.STATUS||'1')==='3') ? '' : 'none';
  gid('ovResp').style.display = 'flex';
  convCarregar(r, 'rConv');
}
function fecharResp(){ gid('ovResp').style.display = 'none'; }
function enviarResposta(){
  var r = RESP; if(!r) return;
  var msg = gid('rMsg'), btn = gid('rBtn'), nureg = parseInt(r.NUREG,10);
  function erro(t){ msg.textContent = t; msg.className = 'msg err'; btn.disabled = false; }
  var txt = gid('rTexto').value.trim(), arqs = Array.prototype.slice.call(gid('rArq').files||[]), desc = gid('rDesc').value.trim();
  if(!txt) return erro('Escreva a mensagem.');
  if(txt.length > MSG_MAX) return erro('Mensagem muito longa (máximo '+MSG_MAX+' caracteres).');
  btn.disabled = true; msg.textContent = 'Enviando...'; msg.className = 'msg';
  // relê o registro: confere se continua pendente e se é do usuário
  execSQL("SELECT NVL(S.STATUS,'1') AS ST FROM "+ENT_SOL+" S WHERE S.NUREG = "+nureg+" AND S.CODUSU = "+CODUSU_LOGADO, function(rows){
    var x = rows[0];
    if(!x) return erro('Solicitação não encontrada para o seu usuário.');
    if(String(x.ST) === '3'){ erro('Esta solicitação já foi finalizada.'); carregarLista(); return; }
    var novoSt = (String(x.ST) === '2') ? '1' : String(x.ST);   // Pendente volta para Aberto; os outros status ficam como estão
    convEnviar(r, '1', txt, novoSt, null, function(){
      function fim(aviso){
        toast('Mensagem enviada ao financeiro.'+(aviso?' '+aviso:''));
        fecharResp(); carregarLista();
      }
      if(!arqs.length){ fim(''); return; }
      msg.textContent = 'Enviando anexos...';
      enviarLote(nureg, arqs, desc).then(function(res){ fim(res.falhas.length ? 'Falha ao anexar: '+res.falhas.join(' | ') : ''); });
    }, function(m){ erro(m); });
  }, function(m){ erro('Erro: '+m); });
}

gid('fTipo').onchange = aplicarTipo;
gid('fCel').oninput = function(){ this.value = maskCel(this.value); };
// sonda: os campos EMAIL e CELULAR existem em AD_CADANALISE? (se nao, a tela continua funcionando sem pedir contato)
execSQL("SELECT S.EMAIL, S.CELULAR FROM "+ENT_SOL+" S WHERE 1 = 0", function(){ CONTATO_OK = true; aplicarTipo(); },
  function(m){ CONTATO_OK = false; console.log('[contato] campos EMAIL/CELULAR nao existem em '+ENT_SOL+': '+m); aplicarTipo(); });
gid('btnEnviar').onclick = enviar;
gid('btnAtualizar').onclick = carregarLista;
gid('lStatus').onchange = carregarLista;
gid('lMinhas').onchange = carregarLista;
// grupo liberado para ver tudo? (só para mostrar o filtro "Somente as minhas"; a regra de visualização está no SQL da lista)
execSQL("SELECT COUNT(*) AS N FROM TSIUSU WHERE CODUSU = "+CODUSU_LOGADO+" AND CODGRUPO IN ("+condGrupos()+")", function(rows){
  VE_TUDO = !!(rows[0] && Number(rows[0].N) > 0);
  gid('wMinhas').style.display = VE_TUDO ? '' : 'none';
  gid('avisoTudo').style.display = VE_TUDO ? '' : 'none';
}, function(){});
aplicarTipo();
carregarLista();
</script>
</body>
</html>
