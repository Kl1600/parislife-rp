// =====================================================================
//  Bulle du guide
// =====================================================================
const guide = document.getElementById('guide');

// =====================================================================
//  Tuto d'arrivée : étapes avec une photo en fond
// =====================================================================
const welcome = document.getElementById('welcome');
const T = { steps: [], i: 0, name: '', button: 'Commencer à jouer', discord: '', gift: null };

function fill(txt) {
    const name = (T.name || '').trim();
    txt = txt || '';
    return name ? txt.replace('{name}', name) : txt.replace(/,?\s*\{name\}/, '');
}

// Voix de l'étape (facultative)
let voice = null;
function stopVoice() {
    if (voice) { voice.pause(); voice = null; }
}
function playVoice(src) {
    stopVoice();
    if (!src) return;
    voice = new Audio(src);
    voice.volume = Math.max(0, Math.min(1, T.voiceVolume));
    voice.play().catch(() => {}); // fichier absent : on ignore
}

function render(animate) {
    const st = T.steps[T.i] || {};
    playVoice(st.voice);
    const last = T.i === T.steps.length - 1;

    // photo de fond (fondu + zoom lent)
    const bg = document.getElementById('wBg');
    bg.classList.add('fade');
    setTimeout(() => {
        bg.style.backgroundImage = st.image ? `url("${st.image}")` : 'none';
        bg.classList.remove('zoom'); void bg.offsetWidth; bg.classList.add('zoom');
        bg.classList.remove('fade');
    }, animate ? 220 : 0);

    document.getElementById('wTag').textContent = st.tag || '';
    document.getElementById('wCount').textContent = `${T.i + 1} / ${T.steps.length}`;
    document.getElementById('wTitle').textContent = fill(st.title);
    document.getElementById('wText').textContent = fill(st.text);
    document.getElementById('wTipText').textContent = st.tip || '';
    document.getElementById('wTip').classList.toggle('empty', !st.tip);
    const gBox = document.getElementById('wGift');
    if (st.gift && T.gift) {
        const li = [];
        if (T.gift.moneyItem) li.push(`Entre ${(T.gift.moneyItem.min||0).toLocaleString('fr-FR')} € et ${(T.gift.moneyItem.max||0).toLocaleString('fr-FR')} € en liquide`);
        if (T.gift.money > 0) li.push(`${T.gift.money.toLocaleString('fr-FR')} € en liquide`);
        if (T.gift.bank > 0) li.push(`${T.gift.bank.toLocaleString('fr-FR')} € en banque`);
        (T.gift.items || []).forEach(it => li.push(`${it.count || 1} × ${it.label || it.name}`));
        document.getElementById('wGiftTitle').textContent = T.gift.title || 'Ton cadeau de bienvenue';
        document.getElementById('wGiftList').innerHTML = li.map(t => `<li>${t.replace(/</g, '&lt;')}</li>`).join('');
        gBox.classList.remove('hidden');
    } else gBox.classList.add('hidden');
    document.getElementById('wDiscord').textContent = last && T.discord ? `Rejoins-nous : ${T.discord}` : '';

    document.getElementById('wDots').innerHTML = T.steps
        .map((_, k) => `<span class="${k === T.i ? 'on' : k < T.i ? 'done' : ''}"></span>`).join('');

    document.getElementById('wPrev').disabled = T.i === 0;
    document.getElementById('wNext').textContent = last ? T.button : 'Suivant';
    document.getElementById('wSkip').classList.toggle('hide', last);

    if (animate) {
        const panel = document.getElementById('wPanel');
        panel.classList.remove('swap'); void panel.offsetWidth; panel.classList.add('swap');
    }
}

function go(delta) {
    const n = T.i + delta;
    if (n < 0) return;
    if (n >= T.steps.length) return closeWelcome();
    T.i = n;
    render(true);
}

function openWelcome(data) {
    T.steps = Array.isArray(data.steps) && data.steps.length ? data.steps : [{ title: 'Bienvenue sur Parislife, {name} !', text: '' }];
    T.i = 0;
    T.name = data.name || '';
    T.button = data.button || 'Commencer à jouer';
    T.discord = data.discord || '';
    T.gift = data.gift || null;
    T.voiceVolume = typeof data.voiceVolume === 'number' ? data.voiceVolume : 0.8;
    render(false);
    welcome.classList.remove('hidden');
    setTimeout(() => document.getElementById('wNext').focus(), 50);
}

function closeWelcome() {
    if (welcome.classList.contains('hidden')) return;
    welcome.classList.add('hidden');
    stopVoice();
    fetch(`https://${GetParentResourceName()}/closeWelcome`, { method: 'POST', body: '{}' }).catch(() => {});
}

document.getElementById('wNext').addEventListener('click', () => go(1));
document.getElementById('wPrev').addEventListener('click', () => go(-1));
document.getElementById('wSkip').addEventListener('click', closeWelcome);
document.addEventListener('keydown', (e) => {
    if (welcome.classList.contains('hidden')) return;
    if (e.key === 'ArrowRight' || e.key === 'Enter') { e.preventDefault(); go(1); }
    else if (e.key === 'ArrowLeft') { e.preventDefault(); go(-1); }
    else if (e.key === 'Escape') closeWelcome();
});

// =====================================================================
//  Vidéo d'intro : plein écran, impossible à passer, sous-titres
// =====================================================================
const intro = document.getElementById('intro');
const introVideo = document.getElementById('introVideo');
const introSub = document.getElementById('introSub');
let introSubs = [], introDone = true, introTimers = [], introFallback = null;

function finishIntro() {
    if (introDone) return;
    introDone = true;
    introTimers.forEach(clearTimeout); introTimers = [];
    introSub.classList.remove('on');
    intro.classList.add('hidden');
    setTimeout(() => { introVideo.pause(); introVideo.removeAttribute('src'); introVideo.load(); }, 700);
    fetch(`https://${GetParentResourceName()}/closeWelcome`, { method: 'POST', body: '{}' }).catch(() => {});
}

function openIntro(data) {
    introDone = false;
    introSubs = Array.isArray(data.subtitles) ? data.subtitles : [];
    introSub.textContent = ''; introSub.classList.remove('on');
    introVideo.volume = Math.max(0, Math.min(1, typeof data.volume === 'number' ? data.volume : 0.8));
    introFallback = data.fallback || null;
    introVideo.src = data.file;
    intro.classList.remove('hidden');
    introVideo.play().catch(() => {});
    // sécurités : si la vidéo ne se lance pas ou bloque, le joueur n'est jamais coincé
    introTimers.push(setTimeout(() => { if (introVideo.currentTime < 0.1) finishIntro(); }, 12000));
    introTimers.push(setTimeout(finishIntro, (data.maxSeconds || 180) * 1000));
}

introVideo.addEventListener('loadedmetadata', () => {
    if (isFinite(introVideo.duration)) introTimers.push(setTimeout(finishIntro, (introVideo.duration + 8) * 1000));
});
introVideo.addEventListener('ended', finishIntro);
introVideo.addEventListener('error', () => {
    // .mp4 illisible : on essaie la copie .webm avant d'abandonner
    if (introFallback && !introDone) {
        const f = introFallback; introFallback = null;
        introVideo.src = f;
        introVideo.play().catch(() => {});
        return;
    }
    finishIntro();
});
introVideo.addEventListener('timeupdate', () => {
    const t = introVideo.currentTime;
    const cur = introSubs.find((s) => t >= s.from && t < s.to);
    if (cur) {
        if (introSub.textContent !== cur.text) introSub.textContent = cur.text;
        introSub.classList.add('on');
    } else introSub.classList.remove('on');
});
// aucune touche ne permet de passer la vidéo
document.addEventListener('keydown', (e) => { if (!introDone) { e.preventDefault(); e.stopPropagation(); } }, true);

// =====================================================================
//  Messages Lua
// =====================================================================
window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'showGuide') {
        if (data.title) document.getElementById('guideTitle').innerText = data.title;
        if (data.subtitle) document.getElementById('guideSub').innerText = data.subtitle;
        document.getElementById('guideDist').innerText = `${data.distance} m`;

        guide.style.left = `${data.x * 100}%`;
        guide.style.top = `${data.y * 100}%`;
        guide.classList.remove('hidden');
    } else if (data.action === 'hideGuide') {
        guide.classList.add('hidden');
    } else if (data.action === 'openIntro') {
        openIntro(data);
    } else if (data.action === 'openWelcome') {
        openWelcome(data);
    } else if (data.action === 'closeWelcome') {
        welcome.classList.add('hidden');
    stopVoice();
    }
});
