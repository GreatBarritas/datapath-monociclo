/* main.js — efectos del reporte: progreso de lectura, navegación activa,
   aparición al hacer scroll, contadores, capítulos del video y diagrama interactivo. */
(function () {
  'use strict';
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  document.documentElement.classList.add('js');

  /* ---------- barra de progreso + botón volver arriba ---------- */
  var bar = document.createElement('div'); bar.className = 'progress'; document.body.appendChild(bar);
  var top = document.createElement('button'); top.className = 'totop'; top.type = 'button';
  top.setAttribute('aria-label', 'Volver arriba'); top.textContent = '↑'; document.body.appendChild(top);
  top.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: reduce ? 'auto' : 'smooth' }); });
  function onScroll() {
    var h = document.documentElement, max = h.scrollHeight - h.clientHeight;
    bar.style.setProperty('--p', max > 0 ? (h.scrollTop / max).toFixed(4) : 0);
    top.classList.toggle('show', h.scrollTop > 700);
  }
  window.addEventListener('scroll', onScroll, { passive: true }); onScroll();

  /* ---------- navegación activa ---------- */
  var links = Array.prototype.slice.call(document.querySelectorAll('nav a[href^="#"]'));
  var byId = {};
  links.forEach(function (a) { byId[a.getAttribute('href').slice(1)] = a; });
  var sections = links.map(function (a) { return document.getElementById(a.getAttribute('href').slice(1)); }).filter(Boolean);
  function spy() {
    var y = window.innerHeight * 0.3, cur = sections[0];
    sections.forEach(function (s) { if (s.getBoundingClientRect().top <= y) cur = s; });
    links.forEach(function (a) { a.classList.toggle('active', byId[cur.id] === a); });
    var act = byId[cur.id];
    if (act && window.innerWidth <= 900 && act.scrollIntoView) {
      var nav = act.parentNode, r = act.getBoundingClientRect(), n = nav.getBoundingClientRect();
      if (r.left < n.left || r.right > n.right) nav.scrollLeft += r.left - n.left - 16;
    }
  }
  window.addEventListener('scroll', spy, { passive: true }); spy();

  /* ---------- aparición al hacer scroll ---------- */
  var targets = document.querySelectorAll('main section > h2, main section > p, .stagebar, .stats li, .team li, .fig, .dtools, .legend, .doc, .video-wrap, .slot, footer');
  if ('IntersectionObserver' in window && !reduce) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.06 });
    Array.prototype.forEach.call(targets, function (el, i) {
      if (el.closest('.hero') && !el.matches('.stats li, .team li, .stagebar')) return;
      el.classList.add('rv');
      if (el.matches('.stats li, .team li')) el.style.transitionDelay = (Array.prototype.indexOf.call(el.parentNode.children, el) * 90) + 'ms';
      io.observe(el);
    });
  }

  /* ---------- contadores de la portada ---------- */
  Array.prototype.forEach.call(document.querySelectorAll('[data-count]'), function (el) {
    var end = parseFloat(el.getAttribute('data-count')), suf = el.getAttribute('data-suffix') || '';
    if (reduce) { el.textContent = end + suf; return; }
    var t0 = null; el.textContent = '0' + suf;
    function step(ts) {
      if (!t0) t0 = ts; var f = Math.min(1, (ts - t0) / 1400), e = 1 - Math.pow(1 - f, 3);
      el.textContent = Math.round(end * e) + suf; if (f < 1) requestAnimationFrame(step);
    }
    setTimeout(function () { requestAnimationFrame(step); }, 350);
  });

  /* ---------- video: capítulos ---------- */
  var video = document.getElementById('pitch');
  var chs = Array.prototype.slice.call(document.querySelectorAll('.chapters button'));
  if (video && chs.length) {
    var marks = chs.map(function (b) { return parseFloat(b.getAttribute('data-t')); });
    chs.forEach(function (b, i) {
      b.addEventListener('click', function () {
        video.currentTime = marks[i] + 0.05;
        var p = video.play(); if (p && p.catch) p.catch(function () {});
      });
    });
    function syncCh() {
      var t = video.currentTime, d = video.duration || marks[marks.length - 1] + 20, k = 0;
      marks.forEach(function (m, i) { if (t >= m) k = i; });
      chs.forEach(function (b, i) {
        b.classList.toggle('on', i === k);
        if (i === k) {
          var end = i + 1 < marks.length ? marks[i + 1] : d;
          b.style.setProperty('--cp', Math.max(0, Math.min(100, (t - marks[i]) / (end - marks[i]) * 100)).toFixed(1) + '%');
        }
      });
    }
    video.addEventListener('timeupdate', syncCh); video.addEventListener('seeked', syncCh); syncCh();
  }

  /* ---------- diagrama: enfoque por etapa y flujo animado ---------- */
  var fig = document.querySelector('#datapath .fig');
  var tools = document.querySelector('#datapath .dtools');
  if (fig && tools) {
    var svg = fig.querySelector('svg'), NS = 'http://www.w3.org/2000/svg', dims = {};
    Array.prototype.forEach.call(svg.querySelectorAll('rect.d-band'), function (b) {
      var st = b.getAttribute('class').replace('d-band', '').trim();
      var r = document.createElementNS(NS, 'rect');
      r.setAttribute('class', 'dimr'); r.setAttribute('x', b.getAttribute('x')); r.setAttribute('y', '0');
      r.setAttribute('width', b.getAttribute('width')); r.setAttribute('height', '890');
      svg.appendChild(r); dims[st] = r;
    });
    var stageBtns = Array.prototype.slice.call(tools.querySelectorAll('button[data-stage]'));
    stageBtns.forEach(function (btn) {
      btn.addEventListener('click', function () {
        var st = btn.getAttribute('data-stage');
        stageBtns.forEach(function (o) { o.classList.toggle('on', o === btn); o.setAttribute('aria-pressed', o === btn); });
        Object.keys(dims).forEach(function (k) { dims[k].classList.toggle('on', st !== 'all' && k !== st); });
      });
    });
    var flowBtn = tools.querySelector('button.flow');
    function setFlow(on) { fig.classList.toggle('flow', on); flowBtn.classList.toggle('on', on); flowBtn.setAttribute('aria-pressed', on); }
    flowBtn.addEventListener('click', function () { setFlow(!fig.classList.contains('flow')); });
    setFlow(!reduce);
    // los botones no deben abrir la vista ampliada
    tools.addEventListener('click', function (e) { e.stopPropagation(); });
  }
})();
