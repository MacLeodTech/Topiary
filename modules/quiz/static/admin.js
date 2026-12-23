(function () {
  'use strict';
  function $(id) { return document.getElementById(id); }
  function clear(el) { while (el.firstChild) { el.removeChild(el.firstChild); } }
  function cell(text) { var td = document.createElement('td'); td.textContent = text; return td; }
  function pct(v) { return v === null || v === undefined ? '-' : v + '%'; }
  function num(v, total) { return v === null || v === undefined ? '-' : v + '/' + total; }
  function draw(d) {
    $('title').textContent = d.title || '';
    if (d.took_pre || d.took_post) {
      var t = 'Before: ' + (d.avg_pre === null ? '-' : d.avg_pre) + '/' + d.total + ' (' + d.took_pre + ' took it). After: ' +
        (d.avg_post === null ? '-' : d.avg_post) + '/' + d.total + ' (' + d.took_post + ' took it).';
      if (d.avg_gain !== null) { t += ' Average gain: ' + (d.avg_gain > 0 ? '+' : '') + d.avg_gain + '.'; }
      $('headline').textContent = t;
    }
    clear($('qs'));
    d.questions.forEach(function (q) {
      var tr = document.createElement('tr');
      tr.appendChild(cell(q.q)); tr.appendChild(cell(pct(q.pre))); tr.appendChild(cell(pct(q.post)));
      $('qs').appendChild(tr);
    });
    clear($('rows'));
    d.students.forEach(function (s) {
      var tr = document.createElement('tr');
      tr.appendChild(cell(s.user)); tr.appendChild(cell(num(s.pre, d.total))); tr.appendChild(cell(num(s.post, d.total)));
      tr.appendChild(cell(s.gain === null ? '-' : (s.gain > 0 ? '+' : '') + s.gain));
      var td = document.createElement('td'), b = document.createElement('button');
      b.textContent = 'Let them retake'; b.className = 'danger';
      b.addEventListener('click', function () {
        if (!window.confirm('Clear ' + s.user + "'s quiz answers?")) { return; }
        fetch('api/reset', { method: 'POST', credentials: 'same-origin',
          headers: { 'Content-Type': 'application/json', 'X-Requested-With': 'dojo-admin' }, body: JSON.stringify({ user: s.user }) })
          .then(load).catch(function () { $('msg').textContent = 'reset failed'; });
      });
      td.appendChild(b); tr.appendChild(td); $('rows').appendChild(tr);
    });
  }
  function load() {
    fetch('api/summary', { credentials: 'same-origin', cache: 'no-store' })
      .then(function (r) { return r.ok ? r.json() : null; }).then(function (d) { if (d) { draw(d); } }).catch(function () {});
  }
  load();
  setInterval(load, 5000);
})();
