// =====================================================================
//  Interface LTD (tablette F6, fournisseur, historique)
//  Même design que la tablette mécano (vMecanoBuilder). Tout le contenu vient du Lua.
//  Tourne dans un cadre (iframe) de l'interface du PRLF_Core.
// =====================================================================
(() => {
    const $ = (id) => document.getElementById(id);
    const root = $('mc');
    const RES = (() => {
        if (typeof GetParentResourceName === 'function') return GetParentResourceName();
        try { return window.parent.GetParentResourceName(); } catch (e) { return 'PRLF_Core'; }
    })();
    const ICONS = {
        megaphone: '<path d="M3 10v4h3l6 4V6L6 10H3z"/><path d="M16 9a4 4 0 010 6M18.5 6.5a8 8 0 010 11"/>',
        open: '<path d="M4 20V9l8-5 8 5v11"/><path d="M9 20v-6h6v6"/>',
        closed: '<rect x="5" y="10" width="14" height="10" rx="1.5"/><path d="M8 10V7a4 4 0 018 0v3"/>',
        text: '<path d="M4 5h16v11H8l-4 4z"/><path d="M8 9h8M8 12h5"/>',
        bill: '<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6M9 16h3"/>',
        box: '<path d="M3 7l9-4 9 4-9 4-9-4z"/><path d="M3 7v10l9 4 9-4V7M12 11v10"/>',
        user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0116 0"/>',
        users: '<circle cx="9" cy="8" r="3.5"/><path d="M2 20a7 7 0 0114 0"/><path d="M16 4.5a3.5 3.5 0 010 7M18 14a6 6 0 014 6"/>',
        shop: '<path d="M4 9l1.5-5h13L20 9"/><path d="M4 9h16v11H4z"/><path d="M4 9a2.7 2.7 0 005.3 0 2.7 2.7 0 005.4 0 2.7 2.7 0 005.3 0"/><path d="M10 20v-5h4v5"/>',
        truck: '<path d="M2 16V6h11v10M13 10h4l4 4v2h-8"/><circle cx="6" cy="17.5" r="1.8"/><circle cx="17" cy="17.5" r="1.8"/>',
        gps: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0114 0C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
        clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
        search: '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l5 5"/>',
        clear: '<circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/>',
        prev: '<path d="M15 5l-7 7 7 7"/>',
        next: '<path d="M9 5l7 7-7 7"/>',
        power: '<path d="M12 3v9"/><path d="M6.3 7.3a8 8 0 1011.4 0"/>',
        mail: '<rect x="3" y="5" width="18" height="14" rx="1.5"/><path d="M3 7l9 6 9-6"/>',
        recruit: '<circle cx="10" cy="8" r="4"/><path d="M3 21a7 7 0 0114 0"/><path d="M19 8v6M16 11h6"/>',
    };
    const svg = (k, cls = 'lc-icon') => `<svg class="${cls}" viewBox="0 0 24 24">${ICONS[k] || ICONS.box}</svg>`;
    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

    let data = null, cat = null, sel = null, armed = null; // armed : action à confirmer (2e clic)
    const media = (it, big) => it.img ? `<img class="mc-face${big ? ' big' : ''}" src="${esc(it.img)}" alt="">`
        : it.pic ? `<img class="mc-pic${big ? ' big' : ''}" src="${esc(it.pic)}" alt="">` : svg(it.icon);

    function post(name, body = {}) {
        return fetch(`https://${RES}/ltd_${name}`, {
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
        const go = $('mcGo'), txt = $('mcText'), num = $('mcNum'), numLabel = $('mcNumLabel');
        if (!it) {
            $('mcDetailMedia').innerHTML = svg(data.icon || 'shop');
            $('mcDetailName').textContent = data.pick || 'Choisis une action';
            $('mcDetailRows').innerHTML = '';
            document.querySelector('.lc-detail-box').classList.remove('compact');
            txt.classList.add('hidden'); num.classList.add('hidden'); numLabel.classList.add('hidden');
            go.disabled = true; go.textContent = 'Choisir une action'; go.style.display = '';
            go.classList.remove('mc-danger', 'mc-armed');
            return;
        }
        $('mcDetailMedia').innerHTML = media(it, true);
        $('mcDetailName').textContent = it.label;
        // une ligne avec un seul texte = titre de section
        const rows = (it.rows || []).map((r) => r.length === 1
            ? `<div class="mc-sec">${esc(r[0])}</div>`
            : `<div class="lc-detail-row"><span>${esc(r[0])}</span><b class="${esc(r[2] || '')}">${esc(r[1])}</b></div>`).join('');
        document.querySelector('.lc-detail-box').classList.toggle('compact', (it.rows || []).length > 4);
        $('mcDetailRows').innerHTML = (it.desc ? `<div class="mc-desc">${esc(it.desc)}</div>` : '') + rows;
        // champ texte (message, motif de facture, recherche)
        txt.classList.toggle('hidden', !it.input);
        if (it.input) txt.placeholder = it.inputPh || 'Ton message (4 à 160 caractères)';
        // champ nombre (montant d'une facture, quantité à acheter)
        num.classList.toggle('hidden', !it.amount);
        numLabel.classList.toggle('hidden', !it.amount);
        if (it.amount) {
            numLabel.textContent = it.amountLabel || 'Montant';
            num.placeholder = it.amountPh || '';
            num.max = it.amountMax || '';
        }
        go.disabled = !!it.off || !it.button;
        go.textContent = (armed === it.id && it.confirm) ? it.confirm : (it.button || '');
        go.classList.toggle('mc-danger', !!it.danger);
        go.classList.toggle('mc-armed', armed === it.id);
        go.style.display = it.button ? '' : 'none';
    }

    function render() { renderCats(); renderGrid(); renderDetail(); }

    function resetFields() { $('mcText').value = ''; $('mcNum').value = ''; }

    function close(notify = true) {
        if (root.classList.contains('hidden')) return;
        root.classList.add('hidden');
        data = null;
        if (notify) post('close');
    }

    function flash(el) {
        el.focus();
        el.style.borderColor = '#e3262e';
        setTimeout(() => { el.style.borderColor = ''; }, 900);
    }

    root.addEventListener('click', (e) => {
        if (e.target.closest('#mcQuit') || e.target.closest('#mcCancel')) return close();
        const c = e.target.closest('[data-cat]');
        if (c) { armed = null; cat = c.dataset.cat; sel = null; resetFields(); post('category', { id: cat }); return render(); }
        const card = e.target.closest('.lc-card');
        if (card) {
            if (card.dataset.id !== sel) resetFields();
            armed = null; sel = card.dataset.id; post('hover', { id: sel }); return render();
        }
    });

    $('mcGo').addEventListener('click', () => {
        const it = current();
        if (!it || it.off) return;
        if (it.confirm && armed !== it.id) {
            armed = it.id; renderDetail();
            setTimeout(() => { if (armed === it.id) { armed = null; if (data) renderDetail(); } }, 4000);
            return;
        }
        armed = null;
        const text = $('mcText').value.trim();
        const min = it.inputMin != null ? it.inputMin : 4;
        if (it.input && (text.length < min || text.length > 160)) return flash($('mcText'));
        let amount;
        if (it.amount) {
            amount = Math.floor(Number($('mcNum').value));
            if (!Number.isFinite(amount) || amount < 1 || (it.amountMax && amount > it.amountMax)) return flash($('mcNum'));
        }
        post('select', { id: it.id, cat, text: it.input ? text : undefined, amount });
        if (it.clear) resetFields();
    });

    // saisie : on bloque le perso pendant qu'on écrit
    for (const el of [$('mcText'), $('mcNum')]) {
        el.addEventListener('focus', () => post('typing', { state: true }));
        el.addEventListener('blur', () => post('typing', { state: false }));
    }
    $('mcNum').addEventListener('keydown', (e) => { if (e.key === 'Enter') $('mcGo').click(); });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !root.classList.contains('hidden')) close();
    });

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action) return;
        if (d.action === 'ltdOpen') {
            data = d; armed = null;
            cat = d.cat || (d.cats && d.cats[0] && d.cats[0].id) || null;
            sel = null;
            $('mcTitle').textContent = d.title || 'LTD';
            $('mcBrand').textContent = d.brand || 'LTD';
            const logo = $('mcLogo');
            logo.onerror = () => { logo.onerror = null; logo.src = 'logo.png'; };
            logo.src = 'logo.png';
            $('mcId').classList.toggle('hidden', !d.name);
            $('mcName').textContent = d.name || '';
            $('mcGrade').textContent = d.grade || '';
            $('mcFace').innerHTML = d.face ? `<img src="${esc(d.face)}" alt="">` : '';
            $('mcFace').classList.toggle('hidden', !d.face);
            $('mcHint').textContent = d.hint || '';
            $('mcHint').className = 'mc-service ' + (d.hintClass || '');
            $('mcHint').classList.toggle('hidden', !d.hint);
            $('mcFoot').textContent = d.foot || '';
            resetFields();
            render();
            root.classList.remove('hidden');
        } else if (d.action === 'ltdUpdate' && data) {
            if (d.items) {
                data.items = Object.assign({}, data.items || {}, d.items); // seuls les onglets envoyés changent
                if (sel && !items().find((i) => i.id === sel)) sel = null;
            }
            if (d.emptyBy) data.emptyBy = d.emptyBy;
            if (d.hint != null) {
                data.hint = d.hint; $('mcHint').textContent = d.hint;
                if (d.hintClass != null) $('mcHint').className = 'mc-service ' + d.hintClass;
                $('mcHint').classList.toggle('hidden', !d.hint);
            }
            if (d.select) { cat = d.select.cat || cat; sel = d.select.id || null; }
            render();
        } else if (d.action === 'ltdClose') {
            close(false);
        }
    });
})();
