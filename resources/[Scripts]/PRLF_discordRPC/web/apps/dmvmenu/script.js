// =====================================================================
//  AUTO-ÉCOLE : bulle « E » et menu — même mise en page que la banque
//  (barre latérale à gauche, cadres transparents, bleu nuit Parislife)
// =====================================================================
(() => {
    const root = document.getElementById('dmvMenu');
    const bubble = document.getElementById('dmvPrompt');

    const ICONS = {
        home: '<path d="M3 11l9-7 9 7"/><path d="M5 10v10h5v-6h4v6h5V10"/>',
        moto: '<circle cx="5.5" cy="16" r="3"/><circle cx="18.5" cy="16" r="3"/><path d="M5.5 16l4-6h5l4 6M9.5 10 8 7H6M14.5 10l1.5-3h2.5"/>',
        car: '<path d="M4 16v-3l2-5h12l2 5v3M4 16h16M4 16v2h2.5v-2M17.5 16v2H20v-2"/><circle cx="7.5" cy="13" r="0.6"/><circle cx="16.5" cy="13" r="0.6"/>',
        truck: '<path d="M2 16V6h11v10M13 9h4l3 3.5V16h-7M2 16h11"/><circle cx="6" cy="17.5" r="1.8"/><circle cx="16.5" cy="17.5" r="1.8"/>',
        quit: '<path d="M14 4h5v16h-5"/><path d="M10 8l-4 4 4 4M6 12h10"/>',
        book: '<path d="M4 5.5A1.5 1.5 0 015.5 4H11v16H5.5A1.5 1.5 0 014 18.5z"/><path d="M20 5.5A1.5 1.5 0 0018.5 4H13v16h5.5a1.5 1.5 0 001.5-1.5z"/>',
        wheel: '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="2"/><path d="M12 14v6.5M10.2 11.2 4 9.5M13.8 11.2 20 9.5"/>',
        check: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
        lock: '<rect x="5" y="10" width="14" height="10" rx="1.5"/><path d="M8 10V7a4 4 0 018 0v3"/>',
        card: '<rect x="2.5" y="5" width="19" height="14" rx="1.5"/><path d="M2.5 10h19M6 15h4"/>',
        cash: '<rect x="2.5" y="6" width="19" height="12" rx="1.5"/><circle cx="12" cy="12" r="2.6"/>',
        close: '<path d="M6 6l12 12M18 6 6 18"/>',
        warn: '<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17h.01"/>',
    };
    const svg = (k) => `<svg viewBox="0 0 24 24">${ICONS[k] || ''}</svg>`;

    let data = null;
    let page = 'home'; // 'home' ou la clé d'un permis (A, B, C...)

    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const euro = (n) => Number(n || 0).toLocaleString('fr-FR') + ' €';

    function post(name, body = {}) {
        return fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
        }).catch(() => {});
    }

    const isDone = (c) => c.practical.done || (!c.practical.enabled && c.theory.done);
    const cat = (k) => data.categories.find((x) => x.key === k);

    function status(step, locked) {
        if (!step.enabled) return { cls: 'lock', txt: 'Indisponible' };
        if (step.done) return { cls: 'ok', txt: 'Obtenu' };
        if (locked) return { cls: 'lock', txt: 'Code requis' };
        return { cls: 'price', txt: euro(step.price) };
    }

    /* ---------- Barre latérale ---------- */
    function side() {
        const items = [{ key: 'home', label: 'Accueil', icon: 'home' }]
            .concat(data.categories.map((c) => ({ key: c.key, label: `Permis ${c.key}`, icon: c.icon, done: isDone(c) })));
        return `
            <aside class="dmv-side">
                <div class="dmv-brand"><img src="apps/dmvmenu/logo.png" alt=""><span>Auto-école</span></div>
                <nav class="dmv-nav">
                    ${items.map((it) => `
                        <button class="${page === it.key ? 'active' : ''}" data-page="${esc(it.key)}" type="button">
                            ${svg(it.icon)}<span>${esc(it.label)}</span>${it.done ? `<i class="dmv-ok">${svg('check')}</i>` : ''}
                        </button>`).join('')}
                </nav>
                <button class="dmv-quit" data-close type="button">${svg('quit')}<span>Quitter</span></button>
            </aside>`;
    }

    /* ---------- Ligne d'étape (style des transactions de la banque) ---------- */
    function stepRow(icon, title, sub, st) {
        return `
            <div class="dmv-row">
                <div class="dmv-ico ${st.cls}">${svg(st.cls === 'ok' ? 'check' : icon)}</div>
                <div class="dmv-txt"><b>${esc(title)}</b><small>${esc(sub)}</small></div>
                <div class="dmv-st ${st.cls}">${esc(st.txt)}</div>
            </div>`;
    }

    function rulesBox() {
        const rules = [
            `${data.maxErrors} erreurs maximum pendant la conduite (chocs, excès de vitesse).`,
            data.maxSpeed ? `Vitesse limitée à ${data.maxSpeed} km/h pendant l'examen.` : null,
            'Ne quitte pas le véhicule : l\'examen serait annulé.',
            'Suis les points indiqués et reviens à l\'auto-école.',
        ].filter(Boolean);
        return `
            <div class="dmv-box">
                <div class="dmv-box-head"><span>Règles de l'examen</span></div>
                <div class="dmv-rules">${rules.map((r) => `<div>${svg('warn')}<span>${esc(r)}</span></div>`).join('')}</div>
            </div>`;
    }

    /* ---------- Page Accueil ---------- */
    function homePage() {
        return `
            <div class="dmv-page">
                <div class="dmv-left">
                    <div class="dmv-box dmv-grow">
                        <div class="dmv-box-head"><span>Mes permis</span></div>
                        <div class="dmv-list">
                            ${data.categories.map((c) => {
                                const t = c.theory.done ? 'Code ✓' : 'Code à passer';
                                const p = !c.practical.enabled ? '' : (c.practical.done ? ' · Conduite ✓' : ' · Conduite à passer');
                                const st = isDone(c) ? { cls: 'ok', txt: 'Obtenu' }
                                    : (c.nextExam ? { cls: 'price', txt: euro(c.nextExam.price) } : { cls: 'lock', txt: 'Indisponible' });
                                return `
                                    <button class="dmv-row click" data-page="${esc(c.key)}" type="button">
                                        <div class="dmv-ico ${isDone(c) ? 'ok' : ''}">${svg(c.icon)}</div>
                                        <div class="dmv-txt"><b>Permis ${esc(c.key)} · ${esc(c.label)}</b><small>${t}${p}</small></div>
                                        <div class="dmv-st ${st.cls}">${st.txt}</div>
                                    </button>`;
                            }).join('')}
                        </div>
                    </div>
                    <div class="dmv-box">
                        <div class="dmv-box-head"><span>Comment ça marche ?</span></div>
                        <div class="dmv-how">
                            <div><i>1</i><span>Choisis un permis dans la liste.</span></div>
                            <div><i>2</i><span>Passe le code de la route.</span></div>
                            <div><i>3</i><span>Passe la conduite avec l'examinateur.</span></div>
                        </div>
                    </div>
                </div>
                <div class="dmv-right">
                    ${rulesBox()}
                </div>
            </div>`;
    }

    /* ---------- Page d'un permis ---------- */
    function catPage(c) {
        const next = c.nextExam;
        let action;
        if (next) {
            const what = next.type === 'Theory' ? 'Examen du code' : 'Examen de conduite';
            const pay = data.bank
                ? `<button class="dmv-act blue" data-pay="bank" type="button">${svg('card')}Payer par carte</button>
                   <button class="dmv-act green" data-pay="cash" type="button">${svg('cash')}Payer en espèces</button>`
                : `<button class="dmv-act green" data-pay="cash" type="button">${svg('cash')}Payer en espèces</button>`;
            action = `
                <div class="dmv-next">Prochain examen</div>
                <div class="dmv-price">${esc(what)} : <b>${euro(next.price)}</b></div>
                ${pay}`;
        } else if (isDone(c)) {
            action = `<div class="dmv-price">Permis ${esc(c.key)} obtenu</div><div class="dmv-done">${svg('check')}Félicitations, tu as déjà ce permis.</div>`;
        } else {
            action = '<div class="dmv-price">Indisponible</div><div class="dmv-hint">Cet examen n\'est pas proposé pour le moment.</div>';
        }

        return `
            <div class="dmv-page">
                <div class="dmv-left">
                    <div class="dmv-box">
                        <div class="dmv-box-head"><span>Étapes du permis ${esc(c.key)}</span></div>
                        <div class="dmv-list">
                            ${stepRow('book', 'Code de la route', 'Questionnaire sur le code', status(c.theory, false))}
                            ${stepRow('wheel', 'Épreuve de conduite', 'Parcours avec l\'examinateur', status(c.practical, !c.theory.done))}
                        </div>
                    </div>
                    ${rulesBox()}
                </div>
                <div class="dmv-right">
                    <div class="dmv-box dmv-actions">${action}</div>
                </div>
            </div>`;
    }

    function render() {
        const c = page !== 'home' ? cat(page) : null;
        if (page !== 'home' && !c) page = 'home';
        root.innerHTML = `
            <div class="dmv-bank">
                <button class="dmv-x" data-close type="button" aria-label="Fermer">${svg('close')}</button>
                ${side()}
                <main class="dmv-main">
                    <header class="dmv-head">
                        <h1 id="dmvTitle">${c ? `Permis ${esc(c.key)} · ${esc(c.label)}` : 'Accueil'}</h1>
                    </header>
                    ${c ? catPage(c) : homePage()}
                </main>
            </div>`;
    }

    function close(notify = true) {
        if (root.classList.contains('hidden')) return;
        root.classList.add('hidden');
        if (notify) post('dmv_close');
    }

    root.addEventListener('click', (e) => {
        if (e.target.closest('[data-close]')) return close();

        const p = e.target.closest('[data-page]');
        if (p) { page = p.dataset.page; return render(); }

        const pay = e.target.closest('[data-pay]');
        if (pay) {
            const c = cat(page);
            if (!c || !c.nextExam) return;
            root.classList.add('hidden');
            post('dmv_buy', { category: c.key, type: c.nextExam.type, payment: pay.dataset.pay });
        }
    });

    document.addEventListener('keydown', (e) => {
        if (root.classList.contains('hidden')) return;
        if (e.key === 'Escape') {
            if (page !== 'home') { page = 'home'; render(); } else close();
        }
    });

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action) return;

        if (d.action === 'dmvMenuOpen') {
            data = d;
            page = 'home';
            render();
            root.classList.remove('hidden');
            window.focus();
        } else if (d.action === 'dmvMenuClose') {
            close(false);
        } else if (d.action === 'dmvPromptShow') {
            document.getElementById('dmvKey').innerText = d.key || 'E';
            document.getElementById('dmvPLabel').innerText = d.label || 'Auto-école';
            bubble.style.left = `${d.x * 100}%`;
            bubble.style.top = `${d.y * 100}%`;
            bubble.classList.remove('hidden');
        } else if (d.action === 'dmvPromptHide') {
            bubble.classList.add('hidden');
        }
    });
})();
