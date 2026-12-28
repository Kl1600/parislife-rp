let MENUS = {
  main: {
    title: "ParisLife RP",
    subtitle: "MENU PRINCIPAL",
    banner: null,
    items: [],
  },
};

const DEFAULTS = JSON.parse(JSON.stringify(MENUS));

const THEMES = [{ name: "Violet (défaut)", accent: "#31a59b" }];

function contrastColor(hex) {
  const c = hex.replace("#", "");
  const r = parseInt(c.substring(0, 2), 16),
    g = parseInt(c.substring(2, 4), 16),
    b = parseInt(c.substring(4, 6), 16);
  const luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255;
  return luminance > 0.62 ? "#15121e" : "#ffffff";
}

function darken(hex, amount) {
  const c = hex.replace("#", "");
  const r = Math.max(0, parseInt(c.substring(0, 2), 16) * (1 - amount));
  const g = Math.max(0, parseInt(c.substring(2, 4), 16) * (1 - amount));
  const b = Math.max(0, parseInt(c.substring(4, 6), 16) * (1 - amount));
  const toHex = (v) => Math.round(v).toString(16).padStart(2, "0");
  return "#" + toHex(r) + toHex(g) + toHex(b);
}

function hexToRgba(hex, alpha) {
  const c = hex.replace("#", "");
  const r = parseInt(c.substring(0, 2), 16),
    g = parseInt(c.substring(2, 4), 16),
    b = parseInt(c.substring(4, 6), 16);
  return `rgba(${r}, ${g}, ${b}, ${alpha})`;
}

function applyTheme(hex) {
  document.documentElement.style.setProperty("--ui-accent", hex);
  document.documentElement.style.setProperty("--ui-accent-dark", darken(hex, 0.35));
  document.documentElement.style.setProperty("--ui-accent-text", contrastColor(hex));
  document.documentElement.style.setProperty("--ui-accent-glow", hexToRgba(hex, 0.55));
  document.documentElement.style.setProperty("--ui-accent-translucent", hexToRgba(hex, 0.3));
}

const EMOJI_REGEX =
  /(\p{Extended_Pictographic}(\u200d\p{Extended_Pictographic})*|\p{Emoji_Presentation})/gu;
function renderTextWithEmoji(text) {
  if (text == null) return "";
  const frag = document.createDocumentFragment();
  const str = String(text);
  let lastIndex = 0;
  str.replace(EMOJI_REGEX, (match, _g1, _g2, offset) => {
    if (offset > lastIndex) {
      frag.appendChild(document.createTextNode(str.slice(lastIndex, offset)));
    }
    const span = document.createElement("span");
    span.className = "ui-emoji";
    span.textContent = match;
    frag.appendChild(span);
    lastIndex = offset + match.length;
    return match;
  });
  if (lastIndex < str.length) {
    frag.appendChild(document.createTextNode(str.slice(lastIndex)));
  }
  return frag;
}

const SETTINGS = {
  startMenu: "main",
  soundEnabled: true,
  closeOnSelectButton: false,
  keys: {
    up: ["ArrowUp"],
    down: ["ArrowDown"],
    left: ["ArrowLeft"],
    right: ["ArrowRight"],
    select: ["Enter"],
    back: ["Backspace"],
    close: ["Escape"],
    toggle: ["F1"],
  },
};

const state = { stack: [], current: null, index: 0, open: false };
let lastRenderedMenu = null;
let hasOpenedOnce = false;

const el = {
  root: document.getElementById("rageui"),
  title: document.getElementById("ui-title"),
  subtitle: document.getElementById("ui-infobar-left"),
  banner: document.getElementById("ui-banner"),
  count: document.getElementById("ui-infobar-count"),
  listInner: document.getElementById("ui-list-inner"),
  footer: document.getElementById("ui-footer"),
};

function selectableItems(menuKey) {
  return MENUS[menuKey].items.filter((i) => i.type !== "separator");
}

function render() {
  const menu = MENUS[state.current];
  const isNewMenu = state.current !== lastRenderedMenu;
  lastRenderedMenu = state.current;

  el.title.textContent = menu.title;
  el.subtitle.textContent = (menu.subtitle || "").toUpperCase();
  el.banner.style.setProperty("--ui-banner-img", menu.banner || "none");

  const items = selectableItems(state.current);
  const total = items.length;
  const cur = items[state.index];
  el.count.textContent = total ? state.index + 1 + " / " + total : "0 / 0";
  el.footer.textContent = cur ? cur.desc || "" : "";

  el.listInner.innerHTML = "";
  let staggerIndex = 0;
  menu.items.forEach((item) => {
    const row = document.createElement("div");
    row.className = "ui-item" + (item.type === "separator" ? " ui-separator" : "");
    if (item.disabled) row.classList.add("disabled");
    if (item.danger) row.classList.add("ui-danger");

    if (isNewMenu) {
      row.classList.add("ui-item-enter");
      row.style.animationDelay = staggerIndex * 35 + "ms";
    }
    staggerIndex++;

    const isSelected = item === cur;
    if (isSelected) row.classList.add("selected");

    if (item.color) {
      row.style.setProperty("--item-accent", item.color);
      row.style.setProperty("--item-accent-dark", darken(item.color, 0.35));
      row.style.setProperty("--item-accent-text", contrastColor(item.color));
      row.style.setProperty("--item-accent-glow", hexToRgba(item.color, 0.55));
      row.style.setProperty("--item-accent-translucent", hexToRgba(item.color, 0.3));
    }

    if (item.icon) {
      const icon = document.createElement("div");
      icon.className = "ui-item-icon";
      icon.appendChild(renderTextWithEmoji(item.icon));
      if (item.emojiSize) icon.style.setProperty("--ui-emoji-size", item.emojiSize);
      row.appendChild(icon);
    }

    const label = document.createElement("div");
    label.className = "ui-item-label";
    label.appendChild(renderTextWithEmoji(item.label));
    if (item.emojiSize) label.style.setProperty("--ui-emoji-size", item.emojiSize);
    row.appendChild(label);

    const right = document.createElement("div");
    right.className = "ui-item-right";

    if (item.badge) {
      const badge = document.createElement("span");
      badge.className = "ui-badge";
      badge.textContent = item.badge;
      right.appendChild(badge);
    }

    if (item.type === "checkbox") {
      const box = document.createElement("div");
      box.className = "ui-checkbox" + (item.value ? " checked" : "");
      right.appendChild(box);
    } else if (item.type === "list") {
      const wrap = document.createElement("div");
      wrap.className = "ui-cycle";
      wrap.innerHTML =
        '<span class="ui-cycle-arrow">←</span>' +
        '<span class="ui-cycle-value">' +
        (item.options[item.value] ?? "") +
        "</span>" +
        '<span class="ui-cycle-arrow">→</span>';
      right.appendChild(wrap);
    } else if (item.type === "slider") {
      const pct = Math.round(((item.value - item.min) / (item.max - item.min)) * 100);
      const wrap = document.createElement("div");
      wrap.className = "ui-slider-wrap";
      wrap.innerHTML =
        '<span class="ui-cycle-arrow"></span>' +
        '<div class="ui-slider-track"><div class="ui-slider-fill" style="width:' +
        pct +
        '%"></div></div>' +
        '<span class="ui-cycle-arrow"></span>' +
        '<span class="ui-cycle-value">' +
        item.value +
        (item.suffix || "") +
        "</span>";
      right.appendChild(wrap);
    } else if (item.type === "submenu") {
      right.innerHTML += '<span class="ui-arrow-right">>>></span>';
    }

    if (item.rightLabel) {
      const rl = document.createElement("span");
      rl.className = "ui-right-label";
      rl.textContent = item.rightLabel;
      right.insertBefore(rl, right.firstChild);
    }

    row.appendChild(right);

    if (item.type !== "separator") {
      row.addEventListener("click", () => {
        const idx = items.indexOf(item);
        state.index = idx;
        activate(item);
      });
      row.addEventListener("mouseenter", () => {
        const newIndex = items.indexOf(item);
        if (newIndex !== state.index) {
          state.index = newIndex;
          playSound("nav");
          render();
        }
      });
    }

    el.listInner.appendChild(row);
  });

  const maxVisible =
    parseInt(getComputedStyle(document.documentElement).getPropertyValue("--ui-max-visible")) || 8;
  const itemH =
    parseInt(getComputedStyle(document.documentElement).getPropertyValue("--ui-item-h")) || 46;
  const total_rows = menu.items.length;
  if (total_rows > maxVisible) {
    const selectedRowIndex = menu.items.indexOf(cur);
    let firstVisible = Math.max(0, selectedRowIndex - Math.floor(maxVisible / 2));
    firstVisible = Math.min(firstVisible, total_rows - maxVisible);
    el.listInner.style.transform = "translateY(-" + firstVisible * itemH + "px)";
  } else {
    el.listInner.style.transform = "translateY(0)";
  }
}

function open(menuKey, resetStack = true) {
  if (!MENUS[menuKey]) return console.warn("[RageUI] menu introuvable:", menuKey);
  if (resetStack) state.stack = [];
  state.current = menuKey;
  state.index = 0;
  state.open = true;

  if (!hasOpenedOnce) {
    el.root.classList.add("first-open");
    hasOpenedOnce = true;
  } else {
    el.root.classList.remove("first-open");
  }

  el.root.classList.add("visible");
  render();
  nuiFocus(true);
}

function close() {
  if (!state.open) return;

  state.open = false;
  el.root.classList.remove("visible");
  nuiFocus(false);
  emit("closeMenu", {});
}

const itemH = getComputedStyle(document.documentElement)
  .getPropertyValue('--ui-item-h').trim();
const itemHeight = parseFloat(itemH);

const maxVisible = parseInt(
  getComputedStyle(document.documentElement)
    .getPropertyValue('--ui-max-visible').trim()
);

function goBack() {
  if (!state.stack.length) return close();
  const parent = state.stack.pop();
  state.current = parent;
  state.index = 0;
  render();
  playSound("back");
  emit("goBack", { target: parent });
}

function move(dir) {
  const items = selectableItems(state.current);
  if (!items.length) return;
  state.index = (state.index + dir + items.length) % items.length;
  render();
  playSound("nav");
}

function activate(item) {
  switch (item.type) {
    case "button":
      if (item.id === "reset") {
        resetAll();
        break;
      }
      emit("itemSelect", { id: item.id, menu: state.current });
      playSound("select");
      if (SETTINGS.closeOnSelectButton) close();
      break;
    case "checkbox":
      item.value = !item.value;
      if (item.id === "sound") SETTINGS.soundEnabled = item.value;
      emit("checkboxChange", { id: item.id, menu: state.current, value: item.value });
      playSound("select");
      render();
      break;
    case "list":
      cycle(item, 1);
      break;
    case "slider":
      break;
    case "submenu":
      if (!MENUS[item.target]) {
        console.warn("[RageUI] submenu introuvable:", item.target, "— clés disponibles:", Object.keys(MENUS));
        break;
      }
      state.stack.push(state.current);
      state.current = item.target;
      state.index = 0;
      emit("submenuOpen", { id: item.id, target: item.target });
      playSound("select");
      render();
      break;
  }
}



function cycle(item, dir) {
  if (item.type === "list") {
    const n = item.options.length;
    item.value = (item.value + dir + n) % n;
    if (item.id === "theme") applyTheme(THEMES[item.value].accent);
    emit("listChange", { id: item.id, menu: state.current, value: item.value, label: item.options[item.value] });
    playSound("nav");
    render();
  } else if (item.type === "slider") {
    item.value = Math.min(item.max, Math.max(item.min, item.value + dir * item.step));
    emit("sliderChange", { id: item.id, menu: state.current, value: item.value });
    playSound("nav");
    render();
  }
}

function horizontal(dir) {
  const items = selectableItems(state.current);
  const cur = items[state.index];
  if (!cur) return;
  if (cur.type === "list" || cur.type === "slider") {
    cycle(cur, dir);
  } else if (cur.type === "submenu" && dir === 1) {
    activate(cur);
  }
}

function resetAll() {
  MENUS = JSON.parse(JSON.stringify(DEFAULTS));
  applyTheme(THEMES[0].accent);
  SETTINGS.soundEnabled = true;
  state.index = 0;
  render();
  playSound("select");
  emit("resetAll", {});
}

let audioCtx;
let audioUnlocked = false;

function getAudioCtx() {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
  }
  return audioCtx;
}

function unlockAudio() {
  if (audioUnlocked) return;
  try {
    const ctx = getAudioCtx();
    if (ctx.state === "suspended") ctx.resume();
    const o = ctx.createOscillator();
    const g = ctx.createGain();
    g.gain.value = 0;
    o.connect(g);
    g.connect(ctx.destination);
    o.start();
    o.stop(ctx.currentTime + 0.01);
    audioUnlocked = true;
  } catch (e) { }
}
document.addEventListener("keydown", unlockAudio, { once: true, capture: true });
document.addEventListener("mousedown", unlockAudio, { once: true, capture: true });

function playSound(kind) {
  if (!SETTINGS.soundEnabled) return;
  try {
    const ctx = getAudioCtx();
    if (ctx.state === "suspended") ctx.resume();
    const o = ctx.createOscillator();
    const g = ctx.createGain();
    o.connect(g);
    g.connect(ctx.destination);
    const freqs = { nav: 520, select: 720, back: 340 };
    o.frequency.value = freqs[kind] || 500;
    g.gain.value = 0.05;
    o.start();
    g.gain.exponentialRampToValueAtTime(0.0001, ctx.currentTime + 0.08);
    o.stop(ctx.currentTime + 0.09);
  } catch (e) { }
}

document.addEventListener("keydown", (e) => {
  const k = SETTINGS.keys;

  if (k.toggle.includes(e.key) && !isFiveM()) {
    e.preventDefault();
    state.open ? close() : open(SETTINGS.startMenu);
    return;
  }

  if (!state.open) return;
  if (k.up.includes(e.key)) {
    move(-1);
    e.preventDefault();
  } else if (k.down.includes(e.key)) {
    move(1);
    e.preventDefault();
  } else if (k.left.includes(e.key)) {
    horizontal(-1);
    e.preventDefault();
  } else if (k.right.includes(e.key)) {
    horizontal(1);
    e.preventDefault();
  } else if (k.select.includes(e.key)) {
    const items = selectableItems(state.current);
    const cur = items[state.index];
    if (cur) activate(cur);
    e.preventDefault();
  } else if (k.back.includes(e.key)) {
    goBack();
    e.preventDefault();
  } else if (k.close.includes(e.key)) {
    close();
    e.preventDefault();
  }
});

function isFiveM() {
  return typeof GetParentResourceName === "function";
}

function nuiFocus(hasFocus) {
  if (!isFiveM()) return;
  fetch(`https://${GetParentResourceName()}/setFocus`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ focus: hasFocus }),
  }).catch(() => { });
}

function emit(action, payload) {
  if (isFiveM()) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    }).catch(() => { });
  } else {
    console.log("[RageUI DEMO]", action, payload);
  }
}

window.addEventListener("message", (event) => {
  const data = event.data || {};
  switch (data.action) {
    case "openMenu":
      if (data.menus) Object.assign(MENUS, data.menus);
      open(data.menu || SETTINGS.startMenu);
      break;
    case "closeMenu":
      close();
      break;
    case "setMenus":
      Object.assign(MENUS, data.menus || {});
      if (state.open) render();
      break;
    case "setTheme":
      if (data.color) applyTheme(data.color);
      break;
  }
});

applyTheme(THEMES[0].accent);