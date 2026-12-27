// =====================================================================
//  Interface mécano (tablette F6, stock, bureau du patron)
//  Même design que la location Parislife. Tout le contenu vient du Lua.
// =====================================================================
(() => {
    const $ = (id) => document.getElementById(id);
    const root = $('mc');
    const ICONS = {
        megaphone: '<path d="M3 10v4h3l6 4V6L6 10H3z"/><path d="M16 9a4 4 0 010 6M18.5 6.5a8 8 0 010 11"/>',
        open: '<path d="M4 20V9l8-5 8 5v11"/><path d="M9 20v-6h6v6"/>',
        closed: '<rect x="5" y="10" width="14" height="10" rx="1.5"/><path d="M8 10V7a4 4 0 018 0v3"/>',
        text: '<path d="M4 5h16v11H8l-4 4z"/><path d="M8 9h8M8 12h5"/>',
        bill: '<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6M9 16h3"/>',
        wrench: '<path d="M14.5 5.5a4 4 0 00-5 5L4 16l4 4 5.5-5.5a4 4 0 005-5l-2.5 2.5-2.5-.5-.5-2.5z"/>',
        clean: '<path d="M7 21h10l-1-9H8z"/><path d="M10 12V6a2 2 0 014 0v6M5 4l1 2M19 4l-1 2M12 2v1"/>',
        tow: '<path d="M2 16V8h9v8M11 11h5l3 3v2h-8"/><circle cx="6" cy="17.5" r="1.8"/><circle cx="16" cy="17.5" r="1.8"/><path d="M20 6l-6 5"/>',
        impound: '<path d="M4 16v-3l2-5h12l2 5v3H4z"/><path d="M4 16v2h3v-2M17 16v2h3v-2M9 4l6 6M15 4l-6 6"/>',
        ramp: '<path d="M3 18h18M5 18l10-8h6"/>',
        attach: '<path d="M10 14a4 4 0 005.7 0l3-3a4 4 0 00-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 00-5.7 0l-3 3a4 4 0 005.7 5.7l1-1"/>',
        box: '<path d="M3 7l9-4 9 4-9 4-9-4z"/><path d="M3 7v10l9 4 9-4V7M12 11v10"/>',
        user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0116 0"/>',
        car: '<path d="M4 16v-3l2-5h12l2 5v3M4 16h16M4 16v2h2.5v-2M17.5 16v2H20v-2"/>',
    };
    const svg = (k, cls = 'lc-icon') => `<svg class="${cls}" viewBox="0 0 24 24">${ICONS[k] || ICONS.box}</svg>`;
    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

    let data = null, cat = null, sel = null, armed = null; // armed : action à confirmer (2e clic)
    // photo du visage RP si on l'a, sinon l'icône
    const media = (it, big) => it.img ? `<img class="mc-face${big ? ' big' : ''}" src="${esc(it.img)}" alt="">`
        : it.pic ? `<img class="mc-pic${big ? ' big' : ''}" src="${esc(it.pic)}" alt="">` : svg(it.icon);

    function post(name, body = {}) {
        return fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
        }).catch(() => {});
    }

    const items = () => (data && data.items && data.items[cat]) || [];
    const current = () => items().find((i) => i.id === sel) || null;

    function renderCats() {
        $('mcCats').innerHTML = (data.cats || []).map((c) =>
            `<button class="lc-cat ${c.id === cat ? 'active' : ''}" data-cat="${esc(c.id)}" type="button">${svg(c.icon, 'lc-icon-sm')}<span>${esc(c.label)}</span></button>`).join('');
        const c = (data.cats || []).find((x) => x.id === cat);
        $('mcTab').textContent = c ? c.label : '—';
    }

    function renderGrid() {
        const list = items();
        if (!list.length) {
            $('mcGrid').innerHTML = `<div class="lc-empty">${esc((data.emptyBy && data.emptyBy[cat]) || data.empty || 'Rien à afficher ici.')}</div>`;
            return;
        }
        $('mcGrid').innerHTML = list.map((it) => `
            <div class="lc-card ${it.id === sel ? 'selected' : ''} ${it.off ? 'off' : ''}" data-id="${esc(it.id)}" role="option">
                ${it.price != null || it.tag ? `<div class="lc-card-price ${it.tag && it.price == null ? 'muted' : ''}">${esc(it.tag || (Number(it.price).toLocaleString('fr-FR') + ' €'))}</div>` : ''}
                ${it.online ? '<div class="mc-online"><i></i>En ligne</div>' : ''}
                <div class="lc-card-media">${media(it)}</div>
                <div class="lc-card-name">${esc(it.label)}</div>
            </div>`).join('');
    }

    function renderDetail() {
        const it = current();
        const go = $('mcGo'), txt = $('mcText');
        if (!it) {
            $('mcDetailMedia').innerHTML = svg(data.icon || 'wrench');
            $('mcDetailName').textContent = data.pick || 'Choisis une action';
            $('mcDetailRows').innerHTML = '';
            document.querySelector('.lc-detail-box').classList.remove('compact');
            txt.classList.add('hidden');
            go.disabled = true; go.textContent = 'Choisir une action'; go.style.display = '';
            go.classList.remove('mc-danger', 'mc-armed');
            return;
        }
        $('mcDetailMedia').innerHTML = media(it, true);
        $('mcDetailName').textContent = it.label;
        const rows = (it.rows || []).map((r) => `<div class="lc-detail-row"><span>${esc(r[0])}</span><b class="${esc(r[2] || '')}">${esc(r[1])}</b></div>`).join('');
        document.querySelector('.lc-detail-box').classList.toggle('compact', (it.rows || []).length > 4);
        $('mcDetailRows').innerHTML = (it.desc ? `<div class="mc-desc">${esc(it.desc)}</div>` : '') + rows;
        txt.classList.toggle('hidden', !it.input);
        go.disabled = !!it.off || !it.button;
        go.textContent = (armed === it.id && it.confirm) ? it.confirm : (it.button || '');
        go.classList.toggle('mc-danger', !!it.danger);
        go.classList.toggle('mc-armed', armed === it.id);
        go.style.display = it.button ? '' : 'none'; // fiche d'info (employé) : pas de bouton
    }

    function render() { renderCats(); renderGrid(); renderDetail(); }

    function close(notify = true) {
        if (root.classList.contains('hidden')) return;
        root.classList.add('hidden');
        data = null;
        if (notify) post('close');
    }

    root.addEventListener('click', (e) => {
        if (e.target.closest('#mcQuit') || e.target.closest('#mcCancel')) return close();
        const c = e.target.closest('[data-cat]');
        if (c) { armed = null; cat = c.dataset.cat; sel = null; $('mcText').value = ''; post('category', { id: cat }); return render(); }
        const card = e.target.closest('.lc-card');
        if (card) { armed = null; sel = card.dataset.id; post('hover', { id: sel }); return render(); }
    });

    $('mcGo').addEventListener('click', () => {
        const it = current();
        if (!it || it.off) return;
        // action sensible (licencier) : il faut cliquer une 2e fois pour confirmer
        if (it.confirm && armed !== it.id) {
            armed = it.id; renderDetail();
            setTimeout(() => { if (armed === it.id) { armed = null; if (data) renderDetail(); } }, 4000);
            return;
        }
        armed = null;
        const text = $('mcText').value.trim();
        if (it.input && (text.length < 4 || text.length > 160)) {
            $('mcText').focus();
            $('mcText').style.borderColor = '#e3262e';
            setTimeout(() => { $('mcText').style.borderColor = ''; }, 900);
            return;
        }
        post('select', { id: it.id, cat, text: it.input ? text : undefined });
    });

    // saisie du texte : on bloque le perso pendant qu'on écrit
    $('mcText').addEventListener('focus', () => post('typing', { state: true }));
    $('mcText').addEventListener('blur', () => post('typing', { state: false }));

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !root.classList.contains('hidden')) close();
    });

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action) return;
        if (d.action === 'open') {
            data = d; armed = null;
            cat = d.cat || (d.cats && d.cats[0] && d.cats[0].id) || null;
            sel = null;
            $('mcTitle').textContent = d.title || 'Mécano';
            $('mcBrand').textContent = d.brand || 'Mécano';
            const logo = $('mcLogo');
            logo.onerror = () => { logo.onerror = null; logo.src = 'logo.png'; };
            logo.src = d.society ? `logos/${d.society}.png` : 'logo.png';
            $('mcId').classList.toggle('hidden', !d.name);
            $('mcName').textContent = d.name || '';
            $('mcGrade').textContent = d.grade || '';
            $('mcFace').innerHTML = d.face ? `<img src="${esc(d.face)}" alt="">` : '';
            $('mcFace').classList.toggle('hidden', !d.face);
            $('mcHint').textContent = d.hint || '';
            $('mcHint').className = 'mc-service ' + (d.hintClass || '');
            $('mcHint').classList.toggle('hidden', !d.hint);
            $('mcFoot').textContent = d.foot || '';
            $('mcText').value = '';
            render();
            root.classList.remove('hidden');
        } else if (d.action === 'update' && data) {
            if (d.items) {
                data.items = d.items;
                if (sel && !items().find((i) => i.id === sel)) sel = null; // employé licencié : fiche fermée
            }
            if (d.hint != null) { data.hint = d.hint; $('mcHint').textContent = d.hint; }
            render();
        } else if (d.action === 'capture') {
            // photo du visage (texture du jeu) -> petite image JPEG enregistrée côté serveur
            const draw = (img) => {
                try {
                    const c = document.createElement('canvas');
                    c.width = 96; c.height = 96;
                    const g = c.getContext('2d');
                    g.fillStyle = '#0f2463'; g.fillRect(0, 0, 96, 96);
                    g.drawImage(img, 0, 0, 96, 96);
                    post('faceCaptured', { data: c.toDataURL('image/jpeg', 0.85) });
                    return true;
                } catch (e) { return false; }
            };
            const tryLoad = (cors) => {
                const img = new Image();
                if (cors) img.crossOrigin = 'anonymous';
                img.onload = () => { if (!draw(img)) { if (!cors) tryLoad(true); else post('faceCaptured', { data: null }); } };
                img.onerror = () => { if (!cors) tryLoad(true); else post('faceCaptured', { data: null }); };
                img.src = d.url;
            };
            tryLoad(false);
        } else if (d.action === 'close') {
            close(false);
        }
    });
})();
