// ═══════════════════ By Sscript ═══════════════════
// By Sscript
const hud       = document.getElementById('hud');
const ammoBadge = document.getElementById('ammoBadge');
const cdBadge   = document.getElementById('cdBadge');
const cdTxt     = document.getElementById('cdTxt');

let maxShots = 8;

// By Sscript
function setAmmo(a) {
    ammoBadge.textContent = a;
    ammoBadge.style.color = (a <= 2) ? '#ff6b6b' : '#fff';
}

// By Sscript
function ready() {
    cdBadge.className = 'badge ready';
    cdTxt.textContent = 'Prêt';
    clearTimeout(window._cd);
}

// By Sscript
function startCooldown(ms) {
    cdBadge.className = 'badge cooldown';
    cdTxt.textContent = 'Pas prêt';
    clearTimeout(window._cd);
    window._cd = setTimeout(ready, ms);
}

// By Sscript
let mCtx = null, mBuffer = null, mSplit = 0, mStart = 0, mCurrent = null;

// By Sscript
(function loadMortar() {
    try {
        mCtx = new (window.AudioContext || window.webkitAudioContext)();
        fetch('mortar.mp3')
            .then(function (r) { return r.arrayBuffer(); })
            .then(function (a) { return mCtx.decodeAudioData(a); })
            .then(function (buf) {
                mBuffer = buf;
                mStart = detectOnset(buf);
                mSplit = detectExplosion(buf);
            })
            .catch(function () {});
    } catch (e) {}
})();

// By Sscript
function detectOnset(buf) {
    const data = buf.getChannelData(0);
    const sr = buf.sampleRate;
    for (let i = 0; i < data.length; i += 16) {
        if (Math.abs(data[i]) > 0.02) return Math.max(0, i / sr - 0.005);
    }
    return 0;
}

// By Sscript
function detectExplosion(buf) {
    const data = buf.getChannelData(0);
    const sr = buf.sampleRate;
    const win = Math.floor(sr * 0.05);
    const from = Math.floor(data.length * 0.30);
    let best = 0, bestI = from;
    for (let i = from; i < data.length - win; i += win) {
        let s = 0;
        for (let j = 0; j < win; j += 8) { const v = data[i + j]; s += v * v; }
        if (s > best) { best = s; bestI = i; }
    }
    return Math.max(0, bestI / sr - 0.08);
}

// By Sscript
function playSeg(from, to, overlap, vol) {
    if (!mBuffer || !mCtx) return;
    if (vol !== undefined && vol <= 0) return;
    try {
        if (mCtx.state === 'suspended') mCtx.resume();

        if (!overlap && mCurrent) { try { mCurrent.stop(); } catch (e) {} }
        const src = mCtx.createBufferSource();
        src.buffer = mBuffer;
        if (vol !== undefined && vol < 1) {
            const g = mCtx.createGain();
            g.gain.value = vol;
            src.connect(g).connect(mCtx.destination);
        } else {
            src.connect(mCtx.destination);
        }
        if (to && to > from) src.start(0, from, to - from);
        else src.start(0, from);
        if (!overlap) mCurrent = src;
    } catch (e) {}
}

// By Sscript
let bBuffer = null, bStart = 0, bLen = 0, bSrc = null;

// By Sscript
(function loadBarrage() {
    try {
        if (!mCtx) mCtx = new (window.AudioContext || window.webkitAudioContext)();
        loadB('barrage.mp4').catch(function () { return loadB('barrage.mp3'); }).catch(function () {});
    } catch (e) {}
})();

// By Sscript
function loadB(file) {
    return fetch(file)
        .then(function (r) { if (!r.ok) throw 0; return r.arrayBuffer(); })
        .then(function (a) { return mCtx.decodeAudioData(a); })
        .then(function (buf) {
            bBuffer = buf;
            bStart = detectFirstShot(buf);
            bLen = Math.max(0.5, buf.duration - bStart);
            bGain = null;
            sendLen();
        });
}

// By Sscript
function detectFirstShot(buf) {
    const data = buf.getChannelData(0);
    const sr = buf.sampleRate;
    let peak = 0;
    for (let i = 0; i < data.length; i += 64) { const v = Math.abs(data[i]); if (v > peak) peak = v; }
    const th = peak * 0.5;
    for (let i = 0; i < data.length; i += 16) {
        if (Math.abs(data[i]) >= th) return Math.max(0, i / sr - 0.05);
    }
    return 0;
}

// By Sscript
function sendLen() {
    const res = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Sscript-mortier';
    try {
        fetch('https://' + res + '/barrageInfo', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ len: Math.floor(bLen * 1000) })
        }).catch(function () {});
    } catch (e) {}
}

// By Sscript
let oBuffer = null, oSplit = 0, oGain = null;

// By Sscript
(function loadOld() {
    try {
        if (!mCtx) mCtx = new (window.AudioContext || window.webkitAudioContext)();
        fetch('barrage.mp3')
            .then(function (r) { return r.arrayBuffer(); })
            .then(function (a) { return mCtx.decodeAudioData(a); })
            .then(function (buf) { oBuffer = buf; oSplit = detectExplosion(buf) + 0.10; })
            .catch(function () {});
    } catch (e) {}
})();

// By Sscript
function playOldBoom(vol) {
    if (!oBuffer || !mCtx) return;
    if (vol !== undefined && vol <= 0) return;
    try {
        if (mCtx.state === 'suspended') mCtx.resume();
        if (oGain === null && mBuffer) {
            const t = rmsOf(mBuffer, mSplit), c = rmsOf(oBuffer, oSplit);
            oGain = (c > 0.0001) ? (t / c) : 1.0;
        }
        const src = mCtx.createBufferSource();
        src.buffer = oBuffer;
        const g = mCtx.createGain();
        g.gain.value = (oGain || 1.0) * (vol === undefined ? 1.0 : vol);
        src.connect(g).connect(mCtx.destination);
        src.start(0, oSplit);
    } catch (e) {}
}

// By Sscript
function rmsOf(buf, fromSec) {
    const data = buf.getChannelData(0);
    const start = Math.floor((fromSec || 0) * buf.sampleRate);
    let sum = 0, n = 0;
    for (let i = start; i < data.length; i += 8) { const v = data[i]; sum += v * v; n++; }
    return n > 0 ? Math.sqrt(sum / n) : 0.0001;
}

// By Sscript
let bGain = null;

// By Sscript
function computeBarrageGain() {
    if (bGain !== null) return bGain;
    if (!mBuffer || !bBuffer) return 1.0;
    const target = rmsOf(mBuffer, mSplit);
    const cur = rmsOf(bBuffer, bStart);
    let g = (cur > 0.0001) ? (target / cur) : 1.0;
    bGain = Math.min(3.0, Math.max(0.3, g));
    return bGain;
}

// By Sscript
function startBarrageSound(vol) {
    if (!bBuffer || !mCtx) return;
    if (vol !== undefined && vol <= 0) return;
    stopBarrage();
    try {
        if (mCtx.state === 'suspended') mCtx.resume();
        const src = mCtx.createBufferSource();
        src.buffer = bBuffer;
        const g = mCtx.createGain();
        g.gain.value = computeBarrageGain() * (vol === undefined ? 1.0 : vol);
        src.connect(g).connect(mCtx.destination);
        src.start(0, bStart);
        bSrc = src;
        src.onended = function () { if (bSrc === src) bSrc = null; };
    } catch (e) {}
}

// By Sscript
function stopBarrage() {
    if (bSrc) { try { bSrc.stop(); } catch (e) {} bSrc = null; }
}

// By Sscript
window.addEventListener('message', (e) => {
    const d = e.data || {};
    switch (d.action) {
        case 'fireSound':    playSeg(mStart, mSplit, d.overlap, d.vol); return;
        case 'explodeSound': playSeg(mSplit, null, d.overlap, d.vol);  return;
        case 'barrageSound': startBarrageSound(d.vol);                 return;
        case 'oldBoom':      playOldBoom(d.vol);                       return;
        case 'stopBarrage':  stopBarrage();                            return;
        case 'needLen':      if (bLen > 0) sendLen();           return;
        case 'show':
            maxShots = d.max;
            setAmmo(d.ammo);
            ready();
            hud.classList.remove('hidden');
            break;
        case 'hide':
            hud.classList.add('hidden');
            break;
        case 'ammo':
            setAmmo(d.ammo);
            break;
        case 'cooldown':
            startCooldown(d.duration);
            break;
    }
});
// ═══════════════════ By Sscript ═══════════════════
