/**
 * Agenda → compromissos na aba "Agenda", cada um num objetivo
 * (CURTO PRAZO, MÉDIO PRAZO ou LONGO PRAZO).
 *
 * Publicado como "App da Web" (Executar como: eu; Quem pode acessar: qualquer
 * pessoa). O app manda POST com JSON { secret, action, ... } e recebe JSON.
 * A senha fica em Propriedades do script → SECRET (ver apps_script/README.md).
 *
 * Aba Agenda: ID | Objetivo | Data | Hora | Título | Descrição | Atualizado em
 *
 * Ações:
 *   ping   → { ok }
 *   read   → { ok, compromissos: [{ id, objetivo, data, hora, titulo, descricao }] }
 *            Data vai como "aaaa-mm-dd" e hora como "hh:mm".
 *   salvar { id?, objetivo, data, hora, titulo, descricao }
 *          → sem id: nova linha com o próximo ID; com id: altera a linha.
 *          → { ok, compromisso }
 *
 * Rodar uma vez no editor: criarAbas (cria a aba Agenda, se faltar).
 */

var SHEET_NAME = 'Agenda';
var HEADERS = ['ID', 'Objetivo', 'Data', 'Hora', 'Título', 'Descrição', 'Atualizado em'];
var COL = { id: 1, objetivo: 2, data: 3, hora: 4, titulo: 5, descricao: 6, atualizado: 7 };
var OBJETIVOS = ['CURTO PRAZO', 'MÉDIO PRAZO', 'LONGO PRAZO'];

function doPost(e) {
  var body;
  try {
    body = JSON.parse(e.postData.contents);
  } catch (err) {
    return reply({ ok: false, error: 'JSON inválido' });
  }
  var secret = PropertiesService.getScriptProperties().getProperty('SECRET');
  if (!secret || body.secret !== secret) {
    return reply({ ok: false, error: 'Senha da planilha incorreta' });
  }
  var lock = null;
  if (body.action === 'salvar') {
    lock = LockService.getScriptLock();
    if (!lock.tryLock(30000)) {
      return reply({ ok: false, error: 'A planilha está ocupada. Tente de novo.' });
    }
  }
  try {
    switch (body.action) {
      case 'ping': return reply({ ok: true });
      case 'read': return reply({ ok: true, compromissos: readAll() });
      case 'salvar': return reply({ ok: true, compromisso: save(body) });
      default: return reply({ ok: false, error: 'Ação desconhecida' });
    }
  } catch (err) {
    return reply({ ok: false, error: String(err && err.message || err) });
  } finally {
    if (lock) lock.releaseLock();
  }
}

function reply(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj))
      .setMimeType(ContentService.MimeType.JSON);
}

/** A aba Agenda; erro claro se ainda não foi criada. */
function agendaSheet() {
  var sh = SpreadsheetApp.getActive().getSheetByName(SHEET_NAME);
  if (!sh) throw new Error('Aba "' + SHEET_NAME + '" não existe. Rode criarAbas no editor.');
  return sh;
}

/** Linhas de dados (sem o cabeçalho). */
function rows(sh) {
  var last = sh.getLastRow();
  if (last < 2) return [];
  return sh.getRange(2, 1, last - 1, HEADERS.length).getValues();
}

function readAll() {
  return rows(agendaSheet())
      .filter(function (r) { return r[COL.id - 1] !== '' && r[COL.data - 1] !== ''; })
      .map(toItem);
}

function toItem(r) {
  return {
    id: String(r[COL.id - 1]),
    objetivo: String(r[COL.objetivo - 1]),
    data: dayText(r[COL.data - 1]),
    hora: timeText(r[COL.hora - 1]),
    titulo: String(r[COL.titulo - 1]),
    descricao: String(r[COL.descricao - 1]),
  };
}

function save(body) {
  var titulo = String(body.titulo || '').trim();
  if (!titulo) throw new Error('Escreva o título');
  var objetivo = String(body.objetivo || '');
  if (OBJETIVOS.indexOf(objetivo) < 0) throw new Error('Objetivo inválido: ' + objetivo);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(body.data || ''))) {
    throw new Error('Data inválida');
  }
  var sh = agendaSheet();
  var all = rows(sh);
  var id = String(body.id || '');
  var row;
  if (id) {
    var i = all.findIndex(function (r) { return String(r[COL.id - 1]) === id; });
    if (i < 0) throw new Error('Compromisso ' + id + ' não encontrado. Atualize a agenda.');
    row = i + 2;
  } else {
    var max = all.reduce(function (m, r) { return Math.max(m, Number(r[COL.id - 1]) || 0); }, 0);
    id = String(max + 1);
    row = sh.getLastRow() + 1;
  }
  var values = [
    Number(id),
    objetivo,
    toDate(body.data),
    String(body.hora || ''),
    titulo,
    String(body.descricao || '').trim(),
    new Date(),
  ];
  // Hora como texto: o Planilhas não a transforma em data de 1899.
  sh.getRange(row, COL.hora).setNumberFormat('@');
  sh.getRange(row, 1, 1, values.length).setValues([values]);
  return toItem(values);
}

/** "2026-12-08" → data (meio-dia, para o fuso não trocar o dia). */
function toDate(text) {
  var p = String(text).split('-');
  return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]), 12);
}

function dayText(v) {
  if (v instanceof Date) {
    return Utilities.formatDate(v, Session.getScriptTimeZone(), 'yyyy-MM-dd');
  }
  // Digitada à mão como texto: 08/12/2026 → 2026-12-08.
  var m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})$/.exec(String(v).trim());
  if (m) return m[3] + '-' + ('0' + m[2]).slice(-2) + '-' + ('0' + m[1]).slice(-2);
  return String(v);
}

function timeText(v) {
  if (v instanceof Date) {
    return Utilities.formatDate(v, Session.getScriptTimeZone(), 'HH:mm');
  }
  return String(v).trim();
}

/** Rodar no editor: cria a aba Agenda com o cabeçalho, se faltar. */
function criarAbas() {
  var ss = SpreadsheetApp.getActive();
  var sh = ss.getSheetByName(SHEET_NAME);
  if (sh) {
    Logger.log('A aba "' + SHEET_NAME + '" já existe; nada mudou.');
    return;
  }
  sh = ss.insertSheet(SHEET_NAME);
  sh.getRange(1, 1, 1, HEADERS.length).setValues([HEADERS]).setFontWeight('bold');
  sh.setFrozenRows(1);
  // Objetivo: lista suspensa com os três tipos.
  sh.getRange('B2:B').setDataValidation(
      SpreadsheetApp.newDataValidation().requireValueInList(OBJETIVOS, true).build());
  sh.getRange('C2:C').setNumberFormat('dd/mm/yyyy');
  sh.getRange('D2:D').setNumberFormat('@');
  sh.getRange('G2:G').setNumberFormat('dd/mm/yyyy hh:mm');
  Logger.log('Aba "' + SHEET_NAME + '" criada.');
}
