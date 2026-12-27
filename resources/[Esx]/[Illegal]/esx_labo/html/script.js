const app = document.getElementById('app');

const viewHome = document.getElementById('view-home');
const viewProcessing = document.getElementById('view-processing');
const viewResult = document.getElementById('view-result');
const viewPolice = document.getElementById('view-police');
const viewPoliceProcessing = document.getElementById('view-police-processing');
const viewPoliceResult = document.getElementById('view-police-result');

const dirtyAmountEl = document.getElementById('dirty-amount');
const cleanAmountEl = document.getElementById('clean-amount');
const cutPercentEl = document.getElementById('cut-percent');
const requiredWarning = document.getElementById('required-warning');
const requiredAmountEl = document.getElementById('required-amount');
const balanceAmountEl = document.getElementById('balance-amount');
const amountSlider = document.getElementById('amount-slider');
const sliderMinEl = document.getElementById('slider-min');
const sliderMaxEl = document.getElementById('slider-max');
const btnStart = document.getElementById('btn-start');
const btnClose = document.getElementById('btn-close');
const btnCloseResult = document.getElementById('btn-close-result');

const progressFill = document.getElementById('progress-fill');
const processingLabel = document.getElementById('processing-label');

const resultDot = document.getElementById('result-dot');
const resultIcon = document.getElementById('result-icon');
const resultTitle = document.getElementById('result-title');
const resultMessage = document.getElementById('result-message');

const policePointLabelEl = document.getElementById('police-point-label');
const policeDurationEl = document.getElementById('police-duration');
const policeCountTextEl = document.getElementById('police-count-text');
const policeCountInfoEl = document.getElementById('police-count-text').parentElement;
const btnCancelDismantle = document.getElementById('btn-cancel-dismantle');
const btnConfirmDismantle = document.getElementById('btn-confirm-dismantle');
const btnClosePolice = document.getElementById('btn-close-police');
const btnClosePoliceResult = document.getElementById('btn-close-police-result');

const policeResultDot = document.getElementById('police-result-dot');
const policeResultIcon = document.getElementById('police-result-icon');
const policeResultTitle = document.getElementById('police-result-title');
const policeResultMessage = document.getElementById('police-result-message');

const policeProgressFill = document.getElementById('police-progress-fill');
const policeProcessingLabel = document.getElementById('police-processing-label');

let state = {
  requiredMoney: 0,
  percent: 0,
  balance: 0,
  chosenAmount: 0,
};

function fmt(n) {
  return Math.round(n).toLocaleString('fr-FR') + ' €';
}

function showView(view) {
  [viewHome, viewProcessing, viewResult, viewPolice, viewPoliceProcessing, viewPoliceResult].forEach(v => v.classList.add('hidden'));
  view.classList.remove('hidden');
}

function updateHomeView() {
  const canStart = state.balance >= state.requiredMoney;

  balanceAmountEl.textContent = fmt(state.balance);

  if (canStart) {
    amountSlider.disabled = false;
    amountSlider.min = state.requiredMoney;
    amountSlider.max = state.balance;
    amountSlider.step = Math.max(1, Math.min(1000, Math.floor(state.requiredMoney) || 1));

    // Garde la valeur choisie si elle reste valide, sinon repart du solde total
    if (state.chosenAmount < state.requiredMoney || state.chosenAmount > state.balance) {
      state.chosenAmount = state.balance;
    }
    amountSlider.value = state.chosenAmount;

    sliderMinEl.textContent = fmt(state.requiredMoney);
    sliderMaxEl.textContent = fmt(state.balance);

    requiredWarning.classList.add('hidden');
  } else {
    amountSlider.disabled = true;
    amountSlider.min = 0;
    amountSlider.max = 1;
    amountSlider.value = 0;
    state.chosenAmount = 0;

    sliderMinEl.textContent = '0 €';
    sliderMaxEl.textContent = '0 €';

    requiredAmountEl.textContent = fmt(state.requiredMoney);
    requiredWarning.classList.remove('hidden');
  }

  btnStart.disabled = !canStart;
  updateAmountDisplay();
}

function updateAmountDisplay() {
  const clean = state.chosenAmount * ((100 - state.percent) / 100);
  dirtyAmountEl.textContent = fmt(state.chosenAmount);
  cleanAmountEl.textContent = fmt(clean);
  cutPercentEl.textContent = state.percent + '%';
}

amountSlider.addEventListener('input', () => {
  state.chosenAmount = Number(amountSlider.value);
  updateAmountDisplay();
});

const PROCESS_DURATION_MS = 120000; // 2 minutes minimum, doit matcher le délai serveur

let progressTimer = null;
let progressStartedAt = 0;
let resultPending = null;
let isProcessing = false;

function startProcessingAnimation() {
  isProcessing = true;
  progressStartedAt = Date.now();
  progressFill.style.width = '0%';
  processingLabel.textContent = 'Transfert des fonds...';
  resultPending = null;

  const labels = [
    'Transfert des fonds...',
    'Nettoyage des transactions...',
    'Effacement des traces...',
    'Finalisation...',
  ];
  let labelIndex = 0;

  progressTimer = setInterval(() => {
    const elapsed = Date.now() - progressStartedAt;
    // Avance sur la vraie durée (2 min), plafonné à 92% tant que le serveur
    // n'a pas confirmé, pour ne jamais afficher 100% avant que ce soit fait.
    const ratio = Math.min(92, (elapsed / PROCESS_DURATION_MS) * 100);
    progressFill.style.width = ratio + '%';

    const newLabelIndex = Math.min(labels.length - 1, Math.floor(ratio / 25));
    if (newLabelIndex !== labelIndex) {
      labelIndex = newLabelIndex;
      processingLabel.textContent = labels[labelIndex];
    }

    if (ratio >= 92 && resultPending) {
      finishProcessing(resultPending);
    }
  }, 200);
}

function finishProcessing(result) {
  clearInterval(progressTimer);
  isProcessing = false;

  if (result.success) {
    progressFill.style.width = '100%';
    processingLabel.textContent = 'Terminé !';
    setTimeout(() => showResult(result), 350);
  } else {
    // Échec : on n'affiche pas une barre à 100%, on passe direct au résultat.
    showResult(result);
  }
}

function showResult(result) {
  if (result.success) {
    resultDot.className = 'dot success';
    resultIcon.textContent = '✅';
    resultTitle.textContent = 'Blanchiment réussi';
    resultMessage.textContent = `Vous avez reçu ${fmt(result.amount || 0)} d'argent propre.`;
  } else {
    resultDot.className = 'dot fail';
    resultIcon.textContent = '❌';
    resultTitle.textContent = 'Échec du blanchiment';
    resultMessage.textContent = result.message || "Une erreur est survenue.";
  }
  showView(viewResult);
}

btnStart.addEventListener('click', () => {
  if (btnStart.disabled) return;
  showView(viewProcessing);
  startProcessingAnimation();
  fetch(`https://${GetParentResourceName()}/start`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({ amount: state.chosenAmount }),
  });
});

function closeMenu() {
  if (isProcessing) return; // impossible de fermer pendant le blanchiment
  fetch(`https://${GetParentResourceName()}/close`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({}),
  });
  app.classList.add('hidden');
}

btnClose.addEventListener('click', closeMenu);
btnCloseResult.addEventListener('click', closeMenu);

document.addEventListener('keyup', (e) => {
  if (e.key === 'Escape' && !app.classList.contains('hidden') && !isProcessing && !isProcessingPolice) {
    closeMenu();
  }
});

function closePoliceMenu() {
  if (isProcessingPolice) return; // impossible de fermer pendant le démantèlement
  fetch(`https://${GetParentResourceName()}/close`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({}),
  });
  app.classList.add('hidden');
}

btnCancelDismantle.addEventListener('click', closePoliceMenu);
btnClosePolice.addEventListener('click', closePoliceMenu);
btnClosePoliceResult.addEventListener('click', closePoliceMenu);

const jobLabels = {
  police: 'Police',
  gn: 'GN',
  municipale: 'Municipale',
  douane: 'Douane',
};

function updatePoliceCountDisplay(counts, required, jobsList, total, requiredTotal) {
  const parts = jobsList.map(job => {
    const count = counts[job] || 0;
    const ok = count >= required;
    const label = jobLabels[job] || job;
    return `<span class="${ok ? 'job-ok' : 'job-missing'}">${label} ${count}/${required}</span>`;
  });

  const totalOk = total >= requiredTotal;
  parts.push(`<span class="${totalOk ? 'job-ok' : 'job-missing'}">Total ${total}/${requiredTotal}</span>`);

  policeCountTextEl.innerHTML = parts.join(' &nbsp;·&nbsp; ');

  const allOk = jobsList.every(job => (counts[job] || 0) >= required) && totalOk;
  policeCountInfoEl.classList.toggle('ok', allOk);
  policeCountInfoEl.classList.toggle('insufficient', !allOk);
}

btnConfirmDismantle.addEventListener('click', () => {
  btnConfirmDismantle.disabled = true;
  fetch(`https://${GetParentResourceName()}/confirmDismantle`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({}),
  });
});

const POLICE_PROCESS_DURATION_MS = 300000; // 5 minutes, doit matcher le délai serveur

let policeProgressTimer = null;
let policeProgressStartedAt = 0;
let policeResultPending = null;
let isProcessingPolice = false;

function startPoliceProcessingAnimation() {
  isProcessingPolice = true;
  policeProgressStartedAt = Date.now();
  policeProgressFill.style.width = '0%';
  policeProcessingLabel.textContent = 'Sécurisation de la zone...';
  policeResultPending = null;

  const labels = [
    'Sécurisation de la zone...',
    'Saisie des preuves...',
    'Rédaction du rapport...',
    'Finalisation...',
  ];
  let labelIndex = 0;

  policeProgressTimer = setInterval(() => {
    const elapsed = Date.now() - policeProgressStartedAt;
    const ratio = Math.min(92, (elapsed / POLICE_PROCESS_DURATION_MS) * 100);
    policeProgressFill.style.width = ratio + '%';

    const newLabelIndex = Math.min(labels.length - 1, Math.floor(ratio / 25));
    if (newLabelIndex !== labelIndex) {
      labelIndex = newLabelIndex;
      policeProcessingLabel.textContent = labels[labelIndex];
    }

    if (ratio >= 92 && policeResultPending) {
      finishPoliceProcessing(policeResultPending);
    }
  }, 200);
}

function finishPoliceProcessing(result) {
  clearInterval(policeProgressTimer);
  isProcessingPolice = false;

  if (result.success) {
    policeProgressFill.style.width = '100%';
    policeProcessingLabel.textContent = 'Terminé !';
    setTimeout(() => showPoliceResult(result), 350);
  } else {
    showPoliceResult(result);
  }
}

function showPoliceResult(result) {
  btnConfirmDismantle.disabled = false;
  if (result.success) {
    policeResultDot.className = 'dot success';
    policeResultIcon.textContent = '🚧';
    policeResultTitle.textContent = 'Point démantelé';
    policeResultMessage.textContent = `Ce point est inaccessible pendant ${result.durationHours || 5}h.`;
  } else {
    policeResultDot.className = 'dot fail';
    policeResultIcon.textContent = '❌';
    policeResultTitle.textContent = 'Échec';
    policeResultMessage.textContent = result.message || "Une erreur est survenue.";
  }
  showView(viewPoliceResult);
}

window.addEventListener('message', (event) => {
  const data = event.data;

  switch (data.action) {
    case 'open':
      state.requiredMoney = data.requiredMoney || 0;
      state.percent = data.percent || 0;
      state.balance = data.balance || 0;
      updateHomeView();
      showView(viewHome);
      app.classList.remove('hidden');
      break;

    case 'openPolice':
      policePointLabelEl.textContent = data.label || 'Point de blanchiment';
      policeDurationEl.textContent = (data.durationHours || 5) + 'h';
      showView(viewPolice);
      app.classList.remove('hidden');
      break;

    case 'policeCount':
      updatePoliceCountDisplay(data.counts || {}, data.required || 1, data.jobsList || [], data.total || 0, data.requiredTotal || 10);
      break;

    case 'dismantleStarted':
      showView(viewPoliceProcessing);
      startPoliceProcessingAnimation();
      break;

    case 'policeResult':
      if (!data.success) {
        // Un échec (refus immédiat, avant même le début du traitement de 5min)
        // doit s'afficher tout de suite.
        finishPoliceProcessing(data);
      } else {
        const elapsed = Date.now() - policeProgressStartedAt;
        const ratio = Math.min(92, (elapsed / POLICE_PROCESS_DURATION_MS) * 100);
        if (ratio >= 92) {
          finishPoliceProcessing(data);
        } else {
          policeResultPending = data;
        }
      }
      break;

    case 'balance':
      state.balance = data.amount || 0;
      updateHomeView();
      break;

    case 'result':
      if (!data.success) {
        // Un échec (refus, erreur) doit s'afficher immédiatement, jamais
        // attendre la fin des 2 minutes de simulation.
        finishProcessing(data);
      } else {
        const elapsed = Date.now() - progressStartedAt;
        const ratio = Math.min(92, (elapsed / PROCESS_DURATION_MS) * 100);
        if (ratio >= 92) {
          finishProcessing(data);
        } else {
          resultPending = data;
        }
      }
      break;

    case 'close':
      app.classList.add('hidden');
      break;
  }
});
