// PRLF_Arrivee - interface de la quête de bienvenue
(() => {
const $ = (id) => document.getElementById(id);
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'PRLF_Arrivee';

function post(name, data) {
    return fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {}),
    }).catch(() => {});
}

function esc(s) {
    return String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function show(el, on) { el.classList.toggle('hidden', !on); }

// ---------- Panneau ----------
let panelOn = false;
function setPanel(d) {
    panelOn = d.visible !== false;
    $('pTitle').textContent = d.title || 'Quête';
    $('pCount').textContent = `${d.index} / ${d.total}`;
    $('pFill').style.width = `${Math.round(((d.index - 1) / d.total) * 100)}%`;
    $('pStep').textContent = d.stepTitle || '';
    $('pObj').textContent = d.objective || '';
    $('pHint').textContent = d.hint || '';
    $('pReward').innerHTML = d.reward ? `Récompense : <b>${esc(d.reward)}</b>` : '';
    if (d.progress === false) $('pProg').textContent = '';
    const foot = [`<kbd>${esc(d.key || 'K')}</kbd> cacher`];
    if (d.skip) foot.push('/passerquete pour abandonner');
    $('pFoot').innerHTML = foot.join(' · ');
    show($('qPanel'), panelOn);
}

function setDistance(m) {
    if (m === false || m === null || m === undefined) { $('pDist').textContent = ''; return; }
    $('pDist').textContent = m >= 1000 ? `${(m / 1000).toFixed(1).replace('.', ',')} km` : `${m} m`;
}

// ---------- Dialogue (effet machine à écrire) ----------
let typeTimer = null, hideTimer = null;
function dialogue(d) {
    clearInterval(typeTimer); clearTimeout(hideTimer);
    $('dName').textContent = d.name || 'Guide';
    $('dRole').textContent = d.role || '';
    $('dAvatar').textContent = (d.name || 'G').charAt(0).toUpperCase();
    const text = d.text || '';
    const el = $('dText');
    el.textContent = '';
    show($('qDialogue'), true);
    let i = 0;
    typeTimer = setInterval(() => {
        i += 2;
        el.textContent = text.slice(0, i);
        if (i >= text.length) {
            clearInterval(typeTimer);
            // reste affiché le temps de lire (~ 60 ms par caractère, entre 6 et 16 s)
            hideTimer = setTimeout(() => show($('qDialogue'), false), Math.min(16000, Math.max(6000, text.length * 60)));
        }
    }, 30);
}

// ---------- Étape réussie ----------
let toastTimer = null;
function toast(d) {
    clearTimeout(toastTimer);
    $('tSub').textContent = d.reward ? `+ ${d.reward}` : (d.title || '');
    show($('qToast'), true);
    toastTimer = setTimeout(() => show($('qToast'), false), 3500);
}

// ---------- Choix ----------
function openChoice(d) {
    $('cTitle').textContent = d.title || 'Choisis ton camp';
    $('cText').textContent = d.text || '';
    $('cList').innerHTML = (d.choices || []).map((c) => `
        <button class="choice-btn ${esc(c.id)}" data-id="${esc(c.id)}">
            <span class="choice-label">${esc(c.label)}</span>
            <span class="choice-text">${esc(c.text)}</span>
        </button>`).join('');
    $('cList').querySelectorAll('.choice-btn').forEach((b) => {
        b.addEventListener('click', () => {
            $('cList').querySelectorAll('.choice-btn').forEach((x) => (x.disabled = true));
            post('queteChoice', { id: b.dataset.id });
        });
    });
    show($('qChoice'), true);
}

// ---------- Fin ----------
function finished(d) {
    show($('qPanel'), false);
    show($('qChoice'), false);
    show($('qDialogue'), false);
    $('fText').textContent = d.text || '';
    show($('qFinish'), true);
    setTimeout(() => show($('qFinish'), false), 9000);
}

window.addEventListener('message', (e) => {
    const d = e.data || {};
    switch (d.action) {
        case 'quete_panel': setPanel(d); break;
        case 'quete_distance': setDistance(d.meters); break;
        case 'quete_progress': $('pProg').textContent = d.text || ''; break;
        case 'quete_dialogue': dialogue(d); break;
        case 'quete_stepDone': toast(d); break;
        case 'quete_choice': openChoice(d); break;
        case 'quete_closeChoice': show($('qChoice'), false); break;
        case 'quete_finished': finished(d); break;
        case 'quete_hide':
            ['qPanel', 'qDialogue', 'qToast', 'qChoice', 'qFinish'].forEach((id) => show($(id), false));
            break;
    }
});

})();
