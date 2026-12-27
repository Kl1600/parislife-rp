// ParislifeRP : aperçu des 5 raccourcis (touche TAB)
(() => {
  const css = `
  #prlf-hotbar{position:fixed;left:50%;bottom:4.5vh;transform:translate(-50%,12px);display:flex;gap:.35vw;
    opacity:0;pointer-events:none;transition:opacity .18s ease,transform .18s ease;z-index:9999;font-family:'Poppins','Roboto',Arial,sans-serif}
  #prlf-hotbar.show{opacity:1;transform:translate(-50%,0)}
  /* même design que les cases de l'inventaire : case sombre, numéro dans un carré bleu foncé en haut à droite,
     quantité en haut à gauche, nom en bas */
  #prlf-hotbar .s{position:relative;width:5.9vw;height:4.9vw;min-width:84px;min-height:70px;border-radius:2px;
    background:rgba(18,18,20,.82);overflow:hidden}
  #prlf-hotbar .n{position:absolute;top:0;right:0;min-width:1.25vw;height:1.25vw;display:flex;align-items:center;justify-content:center;
    font-size:.66vw;font-weight:700;color:#fff;background:#0f2463;border-radius:0 2px 0 2px}
  #prlf-hotbar .c{position:absolute;top:.3vw;left:.4vw;font-size:.62vw;color:rgba(255,255,255,.85);font-weight:500}
  #prlf-hotbar img{position:absolute;left:50%;top:44%;transform:translate(-50%,-50%);max-width:58%;max-height:52%;object-fit:contain;
    filter:drop-shadow(0 2px 3px rgba(0,0,0,.5))}
  #prlf-hotbar .l{position:absolute;left:0;right:0;bottom:0;padding:.28vw .12vw;text-align:center;font-size:.54vw;font-weight:600;color:#fff;
    white-space:nowrap;overflow:hidden;text-overflow:ellipsis;background:rgba(0,0,0,.25)}
  #prlf-hotbar .d{position:absolute;left:0;bottom:0;height:2px;background:#2f6bff}
  `;
  const style = document.createElement('style');
  style.textContent = css;
  document.head.appendChild(style);

  const bar = document.createElement('div');
  bar.id = 'prlf-hotbar';
  const mount = () => document.body.appendChild(bar);
  if (document.body) mount(); else document.addEventListener('DOMContentLoaded', mount);

  const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  let timer = null;

  const render = (items) => {
    bar.innerHTML = items.map((it) => {
      if (!it || !it.name) return `<div class="s"><span class="n">${it ? it.slot : ''}</span></div>`;
      const dur = typeof it.durability === 'number' ? Math.max(0, Math.min(100, it.durability)) : null;
      return `<div class="s">
        <span class="n">${it.slot}</span>
        ${it.count > 1 ? `<span class="c">x${it.count}</span>` : ''}
        <img src="${esc(it.image)}" onerror="this.style.display='none'">
        <div class="l">${esc(it.label)}</div>
        ${dur !== null ? `<div class="d" style="width:${dur}%"></div>` : ''}
      </div>`;
    }).join('');
  };

  window.addEventListener('message', (e) => {
    const p = e.data;
    if (!p) return;
    if (p.action === 'prlf:hotbar') {
      if (bar.classList.contains('show')) { // 2e appui = on cache
        bar.classList.remove('show');
        clearTimeout(timer);
        return;
      }
      render((p.data && p.data.items) || []);
      bar.classList.add('show');
      clearTimeout(timer);
      timer = setTimeout(() => bar.classList.remove('show'), (p.data && p.data.duration) || 3000);
    } else if (p.action === 'setupInventory' || p.action === 'openInventory') {
      bar.classList.remove('show');
    }
  });
})();
