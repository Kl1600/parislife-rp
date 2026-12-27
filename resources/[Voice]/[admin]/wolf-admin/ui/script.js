window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        case 'update': {
            document.getElementById('stat-joueurs').textContent = data.joueurs ?? 0;
            document.getElementById('stat-staff').textContent = data.staff ?? 0;
            document.getElementById('stat-prise').textContent = data.prise ?? 0;
            document.getElementById('stat-cm').textContent = data.cm ?? 0;
            document.getElementById('stat-pn').textContent = data.pn ?? 0;
            document.getElementById('stat-pm').textContent = data.pm ?? 0;
            document.getElementById('stat-gn').textContent = data.gn ?? 0;
            document.getElementById('stat-bspp').textContent = data.bspp ?? 0;
            document.getElementById('stat-chu').textContent = data.chu ?? 0;
            document.getElementById('stat-illegal').textContent = data.illegal ?? 0;

            const actifEl = document.getElementById('stat-actif');
            const actif = data.actif ?? 0;
            actifEl.textContent = actif;
            actifEl.classList.toggle('alert', actif > 0);

            // Libellés au singulier / pluriel
            const staff = Number(data.staff ?? 0), joueurs = Number(data.joueurs ?? 0);
            document.getElementById('lbl-staff').textContent = staff > 1 ? 'STAFFS EN LIGNE' : 'STAFF EN LIGNE';
            document.getElementById('lbl-joueurs').textContent = joueurs > 1 ? 'JOUEURS EN LIGNE' : 'JOUEUR EN LIGNE';
            break;
        }

        case 'show':
            document.getElementById('hud').classList.remove('hidden');
            break;

        case 'hide':
            document.getElementById('hud').classList.add('hidden');
            break;

        case 'open': {
            const overlay = document.getElementById('video-overlay');
            const player = document.getElementById('video-player');
            player.src = data.url;
            overlay.classList.remove('hidden');
            break;
        }

        case 'close': {
            const overlay = document.getElementById('video-overlay');
            const player = document.getElementById('video-player');
            player.pause();
            player.src = '';
            overlay.classList.add('hidden');
            break;
        }

        case 'openInput': {
            const overlay = document.getElementById('input-overlay');
            const label = document.getElementById('input-label');
            const field = document.getElementById('input-field');
            label.textContent = data.label || 'Saisie';
            field.value = data.placeholder || '';
            field.maxLength = data.maxLength || 100;
            overlay.classList.remove('hidden');
            field.focus();
            field.select();
            break;
        }

        case 'closeInput': {
            document.getElementById('input-overlay').classList.add('hidden');
            break;
        }
    }
});

function sendInputResult(value) {
    document.getElementById('input-overlay').classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/inputResult`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ value: value })
    });
}

document.getElementById('input-confirm').addEventListener('click', () => {
    sendInputResult(document.getElementById('input-field').value);
});

document.getElementById('input-cancel').addEventListener('click', () => {
    sendInputResult(null);
});

document.getElementById('input-field').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
        sendInputResult(document.getElementById('input-field').value);
    } else if (e.key === 'Escape') {
        sendInputResult(null);
    }
    e.stopPropagation();
});

function closeVideo() {
    fetch(`https://${GetParentResourceName()}/closeNUI`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({})
    });
}

document.getElementById('video-close').addEventListener('click', closeVideo);

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        const overlay = document.getElementById('video-overlay');
        if (!overlay.classList.contains('hidden')) {
            closeVideo();
        }
    }
});

// ============================================================
// AVIS STAFF (étoiles sur 5)
// ============================================================
(() => {
    const STAR_PATH = 'M12 2.6l2.9 5.9 6.5.95-4.7 4.6 1.1 6.5L12 17.5l-5.8 3.05 1.1-6.5-4.7-4.6 6.5-.95z';
    const VERDICTS = ['Choisissez une note (touches 1 à 5)', 'Très décevant', 'Décevant', 'Correct', 'Bien', 'Excellent'];

    const overlay = document.getElementById('rating-overlay');
    const form = document.getElementById('rating-form');
    const thanks = document.getElementById('rating-thanks');
    const thanksStars = document.getElementById('rating-thanks-stars');
    const starsBox = document.getElementById('rating-stars');
    const verdict = document.getElementById('rating-verdict');
    const staffEl = document.getElementById('rating-staff');
    const gradeEl = document.getElementById('rating-grade');
    const reasonEl = document.getElementById('rating-reason');
    const commentWrap = document.getElementById('rating-comment-wrap');
    const comment = document.getElementById('rating-comment');
    const count = document.getElementById('rating-count');
    const sendBtn = document.getElementById('rating-send');
    const laterBtn = document.getElementById('rating-later');
    const timerBar = document.getElementById('rating-timer-bar');

    let value = 0;
    let imageWebhook = null;
    let lastCapture = null;
    let isOpen = false;
    let busy = false;
    let timeoutHandle = null;
    let closeHandle = null;

    const starSvg = () =>
        `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${STAR_PATH}"/></svg>`;

    // Construction des 5 étoiles
    const stars = [];
    for (let i = 1; i <= 5; i++) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'rating-star';
        btn.setAttribute('role', 'radio');
        btn.setAttribute('aria-label', `${i} sur 5 : ${VERDICTS[i]}`);
        btn.innerHTML = starSvg();
        btn.addEventListener('mouseenter', () => paint(i, true));
        btn.addEventListener('click', () => select(i));
        starsBox.appendChild(btn);
        stars.push(btn);
    }
    starsBox.addEventListener('mouseleave', () => paint(value, false));

    function paint(n, isPreview) {
        stars.forEach((s, idx) => {
            const i = idx + 1;
            s.classList.toggle('on', i <= value && (!isPreview || i <= n));
            s.classList.toggle('preview', isPreview && i <= n && i > value);
            s.setAttribute('aria-checked', i === value ? 'true' : 'false');
        });
        const shown = isPreview ? n : value;
        verdict.textContent = VERDICTS[shown];
        verdict.classList.toggle('set', shown > 0);
    }

    function select(n) {
        value = n;
        paint(n, false);
        sendBtn.disabled = false;
        const s = stars[n - 1];
        s.classList.remove('pop');
        void s.offsetWidth; // relance l'animation
        s.classList.add('pop');
    }

    function post(name, body) {
        return fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(body || {})
        }).catch(() => {});
    }

    function startTimer(seconds) {
        timerBar.style.transition = 'none';
        timerBar.style.transform = 'scaleX(1)';
        void timerBar.offsetWidth;
        timerBar.style.transition = `transform ${seconds}s linear`;
        timerBar.style.transform = 'scaleX(0)';

        clearTimeout(timeoutHandle);
        timeoutHandle = setTimeout(() => { if (isOpen && !busy) skip(); }, seconds * 1000);
    }

    function stopTimer() {
        clearTimeout(timeoutHandle);
        const current = getComputedStyle(timerBar).transform;
        timerBar.style.transition = 'none';
        timerBar.style.transform = current;
    }

    function open(data) {
        clearTimeout(closeHandle);
        isOpen = true;
        busy = false;
        value = 0;

        imageWebhook = data.imageWebhook || null;
        staffEl.textContent = data.staffName || 'Staff';
        gradeEl.textContent = `(${data.staffGrade || 'Inconnu'})`;
        reasonEl.textContent = data.reason ? `« ${data.reason} »` : '';

        const maxLen = Number(data.commentMaxLength) || 0;
        comment.value = '';
        commentWrap.classList.toggle('hidden', maxLen <= 0);
        comment.maxLength = maxLen > 0 ? maxLen : 0;
        count.textContent = `0/${maxLen}`;

        sendBtn.disabled = true;
        form.classList.remove('hidden');
        thanks.classList.add('hidden');
        paint(0, false);

        overlay.classList.remove('hidden');
        startTimer(Number(data.timeout) || 90);
        if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
    }

    function hide() {
        isOpen = false;
        stopTimer();
        overlay.classList.add('hidden');
    }

    function skip() {
        if (!isOpen || busy) return;
        hide();
        post('ratingSkip');
    }

    // --------------------------------------------------------
    // Capture de la fenêtre au moment du clic sur « Envoyer l'avis »
    // screenshot-basic ne voit pas la NUI : on redessine donc la fenêtre
    // sur un canvas à partir des positions et styles réels des éléments.
    // --------------------------------------------------------
    const card = overlay.querySelector('.rating-card');

    function captureCard(skipLogo) {
        try {
            const SCALE = 2;      // netteté de l'image
            const MARGIN = 18;    // fond sombre autour de la fenêtre
            const cr = card.getBoundingClientRect();
            const W = Math.round(cr.width) + MARGIN * 2;
            const H = Math.round(cr.height) + MARGIN * 2;

            const cv = document.createElement('canvas');
            cv.width = W * SCALE;
            cv.height = H * SCALE;
            const ctx = cv.getContext('2d');
            ctx.scale(SCALE, SCALE);

            const rel = (el) => {
                const r = el.getBoundingClientRect();
                return { x: r.left - cr.left + MARGIN, y: r.top - cr.top + MARGIN, w: r.width, h: r.height };
            };
            const cs = (el) => getComputedStyle(el);
            const fontOf = (el, weight) => {
                const s = cs(el);
                return `${s.fontStyle} ${weight || s.fontWeight} ${s.fontSize} ${s.fontFamily}`;
            };
            const lineHeightOf = (el) => {
                const s = cs(el);
                const lh = parseFloat(s.lineHeight);
                return isNaN(lh) ? parseFloat(s.fontSize) * 1.25 : lh;
            };
            const roundRect = (x, y, w, h, r) => {
                const rr = typeof r === 'number' ? [r, r, r, r] : r;
                ctx.beginPath();
                ctx.moveTo(x + rr[0], y);
                ctx.lineTo(x + w - rr[1], y);
                ctx.quadraticCurveTo(x + w, y, x + w, y + rr[1]);
                ctx.lineTo(x + w, y + h - rr[2]);
                ctx.quadraticCurveTo(x + w, y + h, x + w - rr[2], y + h);
                ctx.lineTo(x + rr[3], y + h);
                ctx.quadraticCurveTo(x, y + h, x, y + h - rr[3]);
                ctx.lineTo(x, y + rr[0]);
                ctx.quadraticCurveTo(x, y, x + rr[0], y);
                ctx.closePath();
            };

            // Texte riche (plusieurs styles) avec retour à la ligne automatique
            const drawRich = (runs, box, lh, align) => {
                const words = [];
                runs.forEach(run => {
                    run.text.split(/(\s+)/).forEach(part => {
                        if (part === '') return;
                        words.push({ text: part, font: run.font, color: run.color, space: /^\s+$/.test(part) });
                    });
                });
                const lines = [[]];
                let lineW = 0;
                words.forEach(w => {
                    ctx.font = w.font;
                    const ww = ctx.measureText(w.text).width;
                    if (!w.space && lineW + ww > box.w && lines[lines.length - 1].length) {
                        lines.push([]);
                        lineW = 0;
                    }
                    if (w.space && lineW === 0) return;
                    lines[lines.length - 1].push({ ...w, width: ww });
                    lineW += ww;
                });
                ctx.textBaseline = 'middle';
                lines.forEach((line, i) => {
                    while (line.length && line[line.length - 1].space) line.pop();
                    const total = line.reduce((a, w) => a + w.width, 0);
                    let x = align === 'center' ? box.x + (box.w - total) / 2 : box.x;
                    const y = box.y + lh * i + lh / 2;
                    if (box.maxY && y > box.maxY) return;
                    line.forEach(w => {
                        ctx.font = w.font;
                        ctx.fillStyle = w.color;
                        ctx.fillText(w.text, x, y);
                        x += w.width;
                    });
                });
            };
            const drawEl = (el, text, opts = {}) => {
                const r = rel(el);
                const s = cs(el);
                const pl = parseFloat(s.paddingLeft) || 0, pr = parseFloat(s.paddingRight) || 0;
                const pt = parseFloat(s.paddingTop) || 0;
                drawRich([{ text, font: fontOf(el), color: opts.color || s.color }],
                    { x: r.x + pl, y: r.y + pt, w: r.w - pl - pr }, lineHeightOf(el), opts.align || s.textAlign);
            };

            // Fond
            ctx.fillStyle = '#161923';
            ctx.fillRect(0, 0, W, H);

            // Carte
            const cx = MARGIN, cy = MARGIN, cw = cr.width, ch = cr.height;
            const grad = ctx.createLinearGradient(0, cy, 0, cy + ch);
            grad.addColorStop(0, '#33394a');
            grad.addColorStop(1, '#24283a');
            roundRect(cx, cy, cw, ch, 12);
            ctx.fillStyle = grad;
            ctx.fill();
            ctx.save();
            ctx.clip();

            // Logo
            const logo = card.querySelector('.rating-logo');
            if (!skipLogo && logo && logo.complete && logo.naturalWidth) {
                const r = rel(logo);
                const k = Math.min(r.w / logo.naturalWidth, r.h / logo.naturalHeight);
                const lw = logo.naturalWidth * k, lh = logo.naturalHeight * k;
                ctx.drawImage(logo, r.x + (r.w - lw) / 2, r.y + (r.h - lh) / 2, lw, lh);
            }

            // Titre + sous-titre (avec le nom du staff en gras)
            drawEl(document.getElementById('rating-title'), document.getElementById('rating-title').textContent);
            const sub = form.querySelector('.rating-sub');
            const sr = rel(sub);
            const subColor = cs(sub).color;
            drawRich([
                { text: "Comment s'est passée la prise en charge par ", font: fontOf(sub), color: subColor },
                { text: staffEl.textContent, font: fontOf(staffEl), color: cs(staffEl).color },
                { text: gradeEl.textContent ? ' ' : '', font: fontOf(sub), color: subColor },
                { text: gradeEl.textContent, font: fontOf(gradeEl), color: cs(gradeEl).color },
                { text: ' ?', font: fontOf(sub), color: subColor },
            ], { x: sr.x, y: sr.y, w: sr.w + 1 }, lineHeightOf(sub));

            // Raison du report
            if (reasonEl.textContent) {
                const r = rel(reasonEl);
                roundRect(r.x, r.y, r.w, r.h, [0, 6, 6, 0]);
                ctx.fillStyle = 'rgba(0, 0, 0, 0.22)';
                ctx.fill();
                ctx.fillStyle = '#dc1e1e';
                ctx.fillRect(r.x, r.y, 3, r.h);
                const s = cs(reasonEl);
                ctx.font = fontOf(reasonEl);
                ctx.fillStyle = s.color;
                ctx.textBaseline = 'middle';
                const maxW = r.w - 12 - 12 - 3;
                let t = reasonEl.textContent;
                if (ctx.measureText(t).width > maxW) {
                    while (t.length && ctx.measureText(t + '…').width > maxW) t = t.slice(0, -1);
                    t += '…';
                }
                ctx.fillText(t, r.x + 3 + 12, r.y + r.h / 2);
            }

            // Étoiles
            const starPath = new Path2D(STAR_PATH);
            stars.forEach((btn, idx) => {
                const r = rel(btn);
                const size = r.w - 8;
                ctx.save();
                ctx.translate(r.x + 4, r.y + 4);
                ctx.scale(size / 24, size / 24);
                const on = idx + 1 <= value;
                ctx.fillStyle = on ? '#1f5fd6' : 'rgba(255, 255, 255, 0.07)';
                ctx.strokeStyle = on ? '#1f5fd6' : 'rgba(255, 255, 255, 0.28)';
                ctx.lineWidth = 1.4;
                ctx.lineJoin = 'round';
                ctx.fill(starPath);
                ctx.stroke(starPath);
                ctx.restore();
            });

            // Note en texte
            drawEl(verdict, VERDICTS[value], { align: 'center', color: value ? '#5b8ff0' : undefined });

            // Commentaire
            if (!commentWrap.classList.contains('hidden')) {
                const r = rel(comment);
                roundRect(r.x + 0.5, r.y + 0.5, r.w - 1, r.h - 1, 8);
                ctx.fillStyle = 'rgba(0, 0, 0, 0.3)';
                ctx.fill();
                ctx.strokeStyle = cs(comment).borderTopColor;
                ctx.lineWidth = 1;
                ctx.stroke();

                const lh = lineHeightOf(comment);
                const text = comment.value || comment.placeholder;
                const color = comment.value ? cs(comment).color : '#6f788a';
                ctx.save();
                roundRect(r.x, r.y, r.w, r.h, 8);
                ctx.clip();
                let lineIdx = 0;
                text.split('\n').forEach(par => {
                    const tmp = { x: r.x + 12, y: r.y + 10 + lh * lineIdx, w: r.w - 24 };
                    // compte les lignes produites pour décaler le paragraphe suivant
                    ctx.font = fontOf(comment);
                    let n = 1, lw = 0;
                    par.split(/(\s+)/).forEach(p => {
                        const ww = ctx.measureText(p).width;
                        if (!/^\s+$/.test(p) && lw + ww > tmp.w && lw > 0) { n++; lw = 0; }
                        lw += ww;
                    });
                    drawRich([{ text: par, font: fontOf(comment), color }], tmp, lh);
                    lineIdx += n;
                });
                ctx.restore();
                drawEl(count, count.textContent);
            }

            // Aide + boutons
            drawEl(form.querySelector('.rating-hint'), form.querySelector('.rating-hint').textContent);
            [laterBtn, sendBtn].forEach(btn => {
                const r = rel(btn);
                const s = cs(btn);
                roundRect(r.x, r.y, r.w, r.h, 7);
                ctx.globalAlpha = parseFloat(s.opacity) || 1;
                ctx.fillStyle = s.backgroundColor;
                ctx.fill();
                ctx.font = fontOf(btn);
                ctx.fillStyle = s.color;
                ctx.textBaseline = 'middle';
                ctx.textAlign = 'center';
                ctx.fillText(btn.textContent, r.x + r.w / 2, r.y + r.h / 2);
                ctx.textAlign = 'left';
                ctx.globalAlpha = 1;
            });

            // Minuteur (état exact au moment du clic)
            const timer = card.querySelector('.rating-timer');
            const tr = rel(timer);
            ctx.fillStyle = 'rgba(255, 255, 255, 0.05)';
            ctx.fillRect(tr.x, tr.y, tr.w, tr.h);
            const m = cs(timerBar).transform;
            let sx = 1;
            if (m && m.startsWith('matrix(')) sx = parseFloat(m.slice(7).split(',')[0]);
            ctx.globalAlpha = 0.9;
            ctx.fillStyle = '#1f5fd6';
            ctx.fillRect(tr.x, tr.y, tr.w * Math.max(0, Math.min(1, sx)), tr.h);
            ctx.globalAlpha = 1;

            ctx.restore();

            // Bordure de la carte
            roundRect(cx + 0.5, cy + 0.5, cw - 1, ch - 1, 12);
            ctx.strokeStyle = 'rgba(255, 255, 255, 0.09)';
            ctx.lineWidth = 1;
            ctx.stroke();

            return cv.toDataURL('image/png');
        } catch (err) {
            // Canvas bloqué par le navigateur à cause du logo : on recapture sans lui
            if (!skipLogo && err && err.name === 'SecurityError') return captureCard(true);
            console.error('[WolfAdmin] Capture avis impossible :', err);
            return null;
        }
    }

    // Dépose la capture sur le webhook de stockage et renvoie le lien au jeu
    async function uploadCapture(dataUrl, webhook) {
        if (!dataUrl) {
            post('ratingImage', { url: null, error: 'capture impossible' });
            return;
        }
        try {
            const blob = await (await fetch(dataUrl)).blob();
            const fd = new FormData();
            fd.append('files[0]', blob, 'avis-staff.png');
            const res = await fetch(webhook, { method: 'POST', body: fd });
            if (!res.ok) throw new Error(`HTTP ${res.status}`);
            const json = await res.json();
            const url = json && json.attachments && json.attachments[0] && json.attachments[0].url;
            if (!url) throw new Error('lien absent de la réponse Discord');
            post('ratingImage', { url });
        } catch (err) {
            post('ratingImage', { url: null, error: String(err && err.message || err) });
        }
    }

    // Mode 1 message : publie le texte préparé par le serveur + la capture en pièce jointe
    async function postFullMessage(data) {
        const capture = lastCapture;
        lastCapture = null;
        try {
            if (!capture) throw new Error('capture impossible');
            if (!data.webhook) throw new Error('webhook absent');

            const payload = {
                content: data.content || '',
                username: data.username || 'Avis Staff',
                allowed_mentions: { users: Array.isArray(data.pings) ? data.pings : [] },
            };
            if (data.avatar) payload.avatar_url = data.avatar;

            const blob = await (await fetch(capture)).blob();
            const fd = new FormData();
            fd.append('payload_json', JSON.stringify(payload));
            fd.append('files[0]', blob, 'avis-staff.png');

            const res = await fetch(data.webhook, { method: 'POST', body: fd });
            if (!res.ok) throw new Error(`HTTP ${res.status}`);
            post('ratingPosted', { ok: true });
        } catch (err) {
            post('ratingPosted', { ok: false, error: String(err && err.message || err) });
        }
    }

    function submit() {
        if (!isOpen || busy || value < 1) return;
        // Capture AVANT tout changement d'affichage (minuteur, écran de remerciement...)
        const image = captureCard();

        busy = true;
        stopTimer();

        lastCapture = image;
        post('ratingSubmit', { stars: value, comment: comment.value.trim() });
        if (imageWebhook) uploadCapture(image, imageWebhook);

        // Écran de remerciement
        thanksStars.innerHTML = '';
        for (let i = 1; i <= 5; i++) {
            const wrap = document.createElement('div');
            wrap.innerHTML = starSvg();
            const p = wrap.querySelector('path');
            p.style.fill = i <= value ? 'var(--rt-accent)' : 'rgba(255,255,255,0.07)';
            p.style.stroke = i <= value ? 'var(--rt-accent)' : 'rgba(255,255,255,0.28)';
            thanksStars.appendChild(wrap.firstChild);
        }
        form.classList.add('hidden');
        thanks.classList.remove('hidden');

        closeHandle = setTimeout(() => { hide(); busy = false; }, 1800);
    }

    comment.addEventListener('input', () => {
        count.textContent = `${comment.value.length}/${comment.maxLength}`;
    });

    sendBtn.addEventListener('click', submit);
    laterBtn.addEventListener('click', skip);

    document.addEventListener('keydown', (e) => {
        if (!isOpen || busy) return;

        if (e.key === 'Escape') {
            e.preventDefault();
            skip();
            return;
        }

        const typing = document.activeElement === comment;

        if (!typing && /^[1-5]$/.test(e.key)) {
            select(Number(e.key));
            return;
        }

        if (!typing && (e.key === 'ArrowRight' || e.key === 'ArrowLeft')) {
            const next = Math.min(5, Math.max(1, value + (e.key === 'ArrowRight' ? 1 : -1)));
            select(next);
            stars[next - 1].focus({ preventScroll: true });
            return;
        }

        // Entrée valide (Maj+Entrée pour un retour à la ligne dans le commentaire)
        if (e.key === 'Enter' && !e.shiftKey && value > 0) {
            e.preventDefault();
            submit();
        }
    });

    window.addEventListener('message', (event) => {
        const data = event.data || {};
        if (data.action === 'openRating') open(data);
        else if (data.action === 'postRating') postFullMessage(data);
        else if (data.action === 'closeRating') { if (!busy) hide(); }
    });
})();


// =====================================================================
//  2e barre : compteurs métiers (CM, PN, PM, GN, BSPP, CHU, ILLÉ)
// =====================================================================
window.addEventListener('message', (event) => {
    const d = event.data || {};
    const bar = document.getElementById('hud-jobs');
    if (d.action === 'jobsShow') bar.classList.remove('hidden');
    else if (d.action === 'jobsHide') bar.classList.add('hidden');
    else if (d.action === 'jobsUpdate') {
        ['cm', 'pn', 'pm', 'gn', 'bspp', 'chu', 'illegal'].forEach((k) => {
            document.getElementById('job-' + k).textContent = d[k] ?? 0;
        });
    }
});

// =====================================================================
//  Barres staff déplaçables (/deplacerhud) — chaque barre se déplace
//  séparément, positions enregistrées par joueur
// =====================================================================
(() => {
    const bars = {
        report: { el: document.getElementById('hud'),      def: { x: 50, y: 5.1 } },
        jobs:   { el: document.getElementById('hud-jobs'), def: { x: 50, y: 9.0 } },
    };
    for (const k in bars) bars[k].pos = Object.assign({}, bars[k].def);

    let editing = false, drag = null;

    function apply(k) {
        const b = bars[k];
        b.el.style.left = b.pos.x + '%';
        b.el.style.top = b.pos.y + '%';
    }
    Object.keys(bars).forEach(apply);

    function post(name, body) {
        fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}),
        }).catch(() => {});
    }

    function stopEdit(save) {
        if (!editing) return;
        editing = false;
        for (const k in bars) {
            const b = bars[k];
            b.el.classList.remove('editing');
            if (!save && b.before) { b.pos = b.before; apply(k); }
            if (b.wasHidden) b.el.classList.add('hidden');
        }
        post(save ? 'wolfHudSave' : 'wolfHudCancel', save ? { report: bars.report.pos, jobs: bars.jobs.pos } : {});
    }

    for (const k in bars) {
        bars[k].el.addEventListener('mousedown', (e) => {
            if (!editing) return;
            const r = bars[k].el.getBoundingClientRect();
            drag = { key: k, dx: e.clientX - (r.left + r.width / 2), dy: e.clientY - r.top };
            e.preventDefault();
        });
    }

    document.addEventListener('mousemove', (e) => {
        if (!editing || !drag) return;
        const b = bars[drag.key];
        const w = window.innerWidth, h = window.innerHeight;
        b.pos.x = Math.min(100, Math.max(0, ((e.clientX - drag.dx) / w) * 100));
        b.pos.y = Math.min(97, Math.max(0, ((e.clientY - drag.dy) / h) * 100));
        apply(drag.key);
    });

    document.addEventListener('mouseup', () => { drag = null; });

    document.addEventListener('keydown', (e) => {
        if (!editing) return;
        if (e.key === 'Enter') stopEdit(true);
        else if (e.key === 'Escape') stopEdit(false);
        else if (e.key === 'r' || e.key === 'R') {
            for (const k in bars) { bars[k].pos = Object.assign({}, bars[k].def); apply(k); }
        }
    });

    function setPos(k, d) {
        if (typeof d.x === 'number' && typeof d.y === 'number') bars[k].pos = { x: d.x, y: d.y };
        else bars[k].pos = Object.assign({}, bars[k].def);
        apply(k);
    }

    window.addEventListener('message', (event) => {
        const d = event.data || {};
        if (d.action === 'hudPos') setPos('report', d);
        else if (d.action === 'jobsPos') setPos('jobs', d);
        else if (d.action === 'hudEdit') {
            editing = true;
            for (const k in bars) {
                const b = bars[k];
                b.before = Object.assign({}, b.pos);
                b.wasHidden = b.el.classList.contains('hidden');
                b.el.classList.remove('hidden');
                b.el.classList.add('editing');
            }
        }
    });
})();


// =====================================================================
//  ParislifeRP : menu Jail (sanctions prédéfinies + catégorie « Autre »)
// =====================================================================
(() => {
    const $ = (id) => document.getElementById(id);
    const overlay = $('jail-overlay'), list = $('jail-list'), other = $('jail-other');
    const reasonIn = $('jail-reason'), minutesIn = $('jail-minutes'), go = $('jail-go');
    let sanctions = [], sel = null, open = false;
    const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const post = (name, body) => fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}),
    }).catch(() => {});

    function render() {
        list.innerHTML = sanctions.map((s, i) =>
            `<div class="jail-item ${sel === i ? 'sel' : ''}" data-i="${i}" role="option"><span>${esc(s.label)}</span><span class="jail-time">${s.minutes} min</span></div>`
        ).join('') + `<div class="jail-item other ${sel === 'other' ? 'sel' : ''}" data-i="other" role="option"><span>Autre (raison et temps libres)</span><span class="jail-time">…</span></div>`;
        other.classList.toggle('hidden', sel !== 'other');
        if (sel === null) { go.disabled = true; go.textContent = 'Choisis une sanction'; }
        else if (sel === 'other') { go.disabled = false; go.textContent = 'Appliquer le jail'; }
        else { go.disabled = false; go.textContent = `Jail ${sanctions[sel].minutes} min`; }
    }

    function current() {
        if (sel === null) return null;
        if (sel !== 'other') return { reason: sanctions[sel].label, minutes: sanctions[sel].minutes };
        const reason = reasonIn.value.trim(), minutes = parseInt(minutesIn.value, 10);
        reasonIn.classList.toggle('bad', reason.length < 2);
        minutesIn.classList.toggle('bad', !(minutes > 0 && minutes <= 1440));
        if (reason.length < 2) { reasonIn.focus(); return null; }
        if (!(minutes > 0 && minutes <= 1440)) { minutesIn.focus(); return null; }
        return { reason, minutes };
    }

    function apply() {
        const c = current();
        if (!c) return;
        post('jailConfirm', c);
        hide(false);
    }

    function hide(notify = true) {
        if (!open) return;
        open = false;
        overlay.classList.add('hidden');
        if (notify) post('jailClose');
    }

    list.addEventListener('click', (e) => {
        const it = e.target.closest('.jail-item');
        if (!it) return;
        sel = it.dataset.i === 'other' ? 'other' : Number(it.dataset.i);
        render();
        if (sel === 'other') setTimeout(() => { list.scrollTop = list.scrollHeight; reasonIn.focus(); }, 0);
    });
    list.addEventListener('dblclick', (e) => {
        const it = e.target.closest('.jail-item');
        if (it && it.dataset.i !== 'other') apply();
    });
    go.addEventListener('click', apply);
    $('jail-x').addEventListener('click', () => hide());
    [reasonIn, minutesIn].forEach((el) => el.addEventListener('input', () => el.classList.remove('bad')));

    document.addEventListener('keydown', (e) => {
        if (!open) return;
        if (e.key === 'Escape') { e.preventDefault(); hide(); }
        else if (e.key === 'Enter' && sel !== null) { e.preventDefault(); apply(); }
    });

    window.addEventListener('message', (event) => {
        const d = event.data || {};
        if (d.action === 'openJail') {
            sanctions = Array.isArray(d.sanctions) ? d.sanctions : [];
            sel = null; reasonIn.value = ''; minutesIn.value = '';
            $('jail-target').innerHTML = `Joueur : <b>${esc(d.name || 'Inconnu')}</b> · ID ${esc(d.id)}`;
            render();
            open = true;
            overlay.classList.remove('hidden');
        } else if (d.action === 'closeJail') {
            hide(false);
        }
    });
})();
