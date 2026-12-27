let translationStrings = {};
let currentColor = '231,67,79';
let isDispatchedLocal = false;
let canRespawnLocal = false;

const el = {
  container: document.getElementById('container'),
  timerLabel: document.getElementById('ds-timer-label'),
  timer: document.getElementById('ds-timer'),
  headlineStatus: document.getElementById('ds-headline-status'),
  emsStatus: document.getElementById('ds-ems-status'),
  ecgPanel: document.getElementById('ds-ecg-panel'),
  ecgMode: document.getElementById('ds-ecg-mode'),
  ecgLine: document.getElementById('ecg-line'),
  ecgLine2: document.getElementById('ecg-line2'),
  ecgScroll: document.getElementById('ecg-scroll'),
  btnCallEms: document.getElementById('ds-btn-call-ems'),
  btnCallEmsLabel: document.getElementById('ds-btn-call-ems-label'),
  btnGoHospital: document.getElementById('ds-btn-go-hospital'),
  deathReason: document.getElementById('ds-death-reason'),
  deathKiller: document.getElementById('ds-death-killer'),
};

// ---------- Résolution de couleur (hex, nom CSS, rgb...) en "r,g,b" ----------
const colorProbe = document.createElement('div');
colorProbe.style.display = 'none';
document.body.appendChild(colorProbe);

function resolveColorToRGB(color) {
  if (!color) return '231,67,79';
  colorProbe.style.color = '';
  colorProbe.style.color = color;
  const computed = getComputedStyle(colorProbe).color; // "rgb(r, g, b)"
  const match = computed.match(/(\d+),\s*(\d+),\s*(\d+)/);
  return match ? `${match[1]},${match[2]},${match[3]}` : '231,67,79';
}

function applyAccentColor(color) {
  currentColor = resolveColorToRGB(color);
  const [r, g, b] = currentColor.split(',');
  document.documentElement.style.setProperty('--accent-r', r);
  document.documentElement.style.setProperty('--accent-g', g);
  document.documentElement.style.setProperty('--accent-b', b);
}

// ---------- Timer ----------
function updateTimerDisplay(seconds) {
  const s = Math.max(0, seconds || 0);
  const minutes = Math.floor(s / 60).toString().padStart(2, '0');
  const secs = (s % 60).toString().padStart(2, '0');
  el.timer.textContent = `${minutes}:${secs}`;
}

// ---------- ECG ----------
const WAVE_ALIVE = '0,55 24,55 34,40 42,68 50,15 58,72 66,55 90,55 114,55 124,42 132,64 140,20 148,68 156,55 180,55 204,55 214,40 222,68 230,15 238,72 246,55 270,55 294,55 304,42 312,64 320,20 328,68 336,55 340,55';
const WAVE_CRITICAL = '0,55 40,55 48,48 56,60 64,55 100,55 140,55 148,48 156,60 164,55 200,55 240,55 248,48 256,60 264,55 300,55 340,55';

function setEcgState(critical) {
  const points = critical ? WAVE_CRITICAL : WAVE_ALIVE;
  const points2 = points.split(' ').map(p => {
    const [x, y] = p.split(',');
    return `${Number(x) + 340},${y}`;
  }).join(' ');

  el.ecgLine.setAttribute('points', points);
  el.ecgLine2.setAttribute('points', points2);
  el.ecgLine.classList.toggle('flatline', critical);
  el.ecgLine2.classList.toggle('flatline', critical);
  el.ecgScroll.style.animationDuration = critical ? '3.6s' : '2.2s';
  el.ecgMode.textContent = critical ? 'CRITIQUE' : 'STABLE';
}

// ---------- Rendu principal ----------
function renderDeathScreen(data) {
  translationStrings = data.translationStrings || translationStrings;
  isDispatchedLocal = !!data.dispatched;
  canRespawnLocal = !!data.canRespawn;
  applyAccentColor(data.color);

  updateTimerDisplay(data.counter);
  el.timerLabel.textContent = canRespawnLocal ? 'RESPAWN' : 'CRITIQUE';

  // Titre principal
  if (canRespawnLocal) {
    el.headlineStatus.innerHTML = translationStrings.player_passed || 'VOUS ÊTES DÉCÉDÉ';
  } else {
    el.headlineStatus.innerHTML = (translationStrings.player_dying || 'VOUS ÊTES MOURANT').toUpperCase();
  }

  // Statut EMS
  if ((data.emsOnline || 0) < 1) {
    el.emsStatus.innerHTML = translationStrings.ems_offline || 'AUCUN SECOURS EN LIGNE';
    el.emsStatus.style.color = 'rgba(195, 7, 63, 1)';
  } else if (isDispatchedLocal) {
    el.emsStatus.innerHTML = translationStrings.ems_on_the_way || 'LES SECOURS SONT EN ROUTE';
    el.emsStatus.style.color = '#2ecc71';
  } else {
    el.emsStatus.innerHTML = translationStrings.ems_online || 'SECOURS EN LIGNE';
    el.emsStatus.style.color = `rgb(${currentColor})`;
  }

  // Bouton "Appeler les secours"
  if (isDispatchedLocal) {
    el.btnCallEms.classList.add('dispatched');
    el.btnCallEmsLabel.textContent = 'SECOURS PRÉVENUS';
  } else {
    el.btnCallEms.classList.remove('dispatched');
    el.btnCallEmsLabel.textContent = 'APPELER LES SECOURS';
  }

  // Bouton "Aller à l'hôpital" : seulement actif une fois en phase critique
  el.btnGoHospital.disabled = !canRespawnLocal;

  // ECG : bat normalement, s'affaiblit une fois en phase critique
  setEcgState(canRespawnLocal);

  el.container.style.display = 'flex';
}

// ---------- Actions boutons ----------
el.btnCallEms.addEventListener('click', () => {
  if (isDispatchedLocal) return;
  fetch(`https://${GetParentResourceName()}/deathscreen:callEms`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({}),
  });
  isDispatchedLocal = true;
  el.btnCallEms.classList.add('dispatched');
  el.btnCallEmsLabel.textContent = 'SECOURS PRÉVENUS';
});

el.btnGoHospital.addEventListener('click', () => {
  if (el.btnGoHospital.disabled) return;
  fetch(`https://${GetParentResourceName()}/deathscreen:goToHospital`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({}),
  });
});

// ---------- Messages NUI ----------
window.addEventListener('message', (event) => {
  const data = event.data;

  if (data.action === 'displayDeathScreen') {
    el.deathReason.textContent = data.reason || 'Inconnue';
    el.deathKiller.textContent = data.killerId || 'Aucun';
  }

  if (data.action === 'displayDeathScreen' || data.action === 'updateDeathScreen') {
    renderDeathScreen(data);
  }

  if (data.action === 'hideDeathScreen') {
    el.container.style.display = 'none';
  }
});
