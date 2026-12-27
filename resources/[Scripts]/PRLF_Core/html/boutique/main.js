let vehicles = [];
let helicopters = [];
let weapons = [];
let money = [];
let tebex = [];
let cases = [];
let newItems = [];

let coins = 0;
let storeCode = 0;
let vipLabel = "Aucun";
let currentElement = null;
var caseOpeningSound = null;

function parseMessage(message) {
  const regexColor = /~([^h])~([^~]+)/g;
  const regexBold = /~([h])~([^~]+)/g;
  const regexStop = /~s~/g;
  const regexLine = /\n/g;
  message = message
    .replace(regexColor, "<span class='$1'>$2</span>")
    .replace(regexBold, "<span class='$1'>$2</span>")
    .replace(regexStop, "")
    .replace(regexLine, "<br />");
  return message;
}

document.addEventListener("DOMContentLoaded", function () {
  if (caseOpeningSound != null) {
    caseOpeningSound.pause();
  }
  caseOpeningSound = new Howl({ src: ["sounds/caseOpening.mp3"] });
  caseOpeningSound.volume(1.0);
});

function notify(label) {
  document.getElementById("notify").innerHTML = parseMessage(label);
  $("#notify").fadeIn(250);
  setTimeout(() => {
    $("#notify").fadeOut(250);
  }, 4500);
}

// La boutique tourne dans un cadre (iframe) de l'interface du core :
// on récupère le nom de la ressource et invokeNative depuis la page parente.
function resourceName() {
  if (typeof GetParentResourceName === "function") return GetParentResourceName();
  return window.parent.GetParentResourceName();
}

function openUrl(url) {
  if (window.parent && window.parent.invokeNative) {
    window.parent.invokeNative("openUrl", url);
  } else if (window.invokeNative) {
    window.invokeNative("openUrl", url);
  }
}

function post(name, data) {
  $.post(`https://${resourceName()}/${name}`, JSON.stringify(data));
}

function closeAll() {
  $("#vipDetailPage").hide();
  $("#menuBox").fadeOut(500);
  post("boutique:hide");
}

function refreshStats() {
  document.getElementById("storeCode").textContent = storeCode;
  document.getElementById("storeCoins").textContent = coins;
}

function refreshVip() {
  document.getElementById("storeVip").textContent = vipLabel;
  const heroTitle = document.getElementById("vipHeroTitle");
  if (heroTitle) {
    heroTitle.textContent =
      vipLabel && vipLabel !== "Aucun"
        ? "Tu es actuellement " + vipLabel
        : "Aucun abonnement VIP";
  }
}

// La sidebar (#homePage) reste affichée en permanence : on ne masque plus
// que les pages de contenu (productPage) entre elles.
function showCategoryPage(pageId) {
  $(".productPage").hide();
  $("#" + pageId).fadeIn(250);
}

$(".categorystyle").click(function () {
  $(".categorystyle").removeClass("active");
  $(this).addClass("active");
});

// ParislifeRP : le bouton retour ramène à l'accueil (tuiles)
function backToNew() {
  $(".categorystyle").removeClass("active");
  $("#homeBoxCat").addClass("active");
  showCategoryPage("HomeCatMenu");
}

$("#homeBoxCat").click(() => backToNew());

// Tuiles de l'accueil : même effet qu'un clic dans le menu de gauche
$(document).on("click", ".homeTile", function () {
  const target = $("#" + this.dataset.go);
  if (target.length) target.trigger("click");
});

$("#newBoxCat").click(() => {
  showCategoryPage("NewCatMenu");
});

$("#vehicleBoxCat").click(() => {
  showCategoryPage("VehiclesCatMenu");
});

$("#closeVehiclesCatMenu").click(() => {
  backToNew();
});

$("#helicopterBoxCat").click(() => {
  showCategoryPage("HelicoptersCatMenu");
});

$("#closeHelicoptersCatMenu").click(() => {
  backToNew();
});

$("#weaponBoxCat").click(() => {
  showCategoryPage("WeaponsCatMenu");
});

$("#moneyBoxCat").click(() => {
  showCategoryPage("MoneyCatMenu");
});

$("#manageBoxCat").click(() => {
  $("#manageMenuCat").fadeIn(250);
});

$("#vipBoxCat").click(() => {
  showCategoryPage("VipCatMenu");
});

$("#quickBuyCoins").click(() => {
  $("#manageMenuCat").fadeIn(250);
});

$("#quickBuyVip").click(() => {
  $(".categorystyle").removeClass("active");
  $("#vipBoxCat").addClass("active");
  showCategoryPage("VipCatMenu");
});

$("#closeWeaponsCatMenu").click(() => {
  backToNew();
});

$("#closeMoneyCatMenu").click(() => {
  backToNew();
});

$("#casezBoxCat").click(() => {
  showCategoryPage("CaseCatMenu");
});

$("#closeCaseCatMenu").click(() => {
  backToNew();
});

$("#closeCasesCatMenu").click(() => {
  $("#CasesCatMenu").fadeOut(250);
});

$("#closeManage").click(() => {
  $("#manageMenuCat").fadeOut(250);
});

$("#productConfirmationCancelButton").click(() => {
  currentElement = null;
  $("#productConfirmationPage").fadeOut(250);
});

$("#productConfirmationBuyButton").click(() => {
  if (currentElement) {
    currentElement();
  }

  $("#productConfirmationPage").fadeOut(250);
});

$("#productConfirmationCancelButton2").click(() => {
  if (currentElement) {
    currentElement(true);
  }

  $("#productConfirmationPage2").fadeOut(250);
});

$("#productConfirmationBuyButton2").click(() => {
  if (currentElement) {
    currentElement(false);
  }
  $("#productConfirmationPage2").fadeOut(250);
});

function testVehicle(index) {
  const element = vehicles[index];
  post("boutique:testVehicle", element);
}

function testHelicopter(index) {
  const element = helicopters[index];
  post("boutique:testHelicopter", element);
}

function buyVehicle(index) {
  $("#productConfirmationPage").fadeIn(250);

  currentElement = function () {
    post("boutique:buyVehicle", { index: index + 1 });
  };
}

function buyHelicopter(index) {
  $("#productConfirmationPage").fadeIn(250);

  currentElement = function () {
    post("boutique:buyHelicopter", { index: index + 1 });
  };
}

function buyWeapon(index) {
  $("#productConfirmationPage").fadeIn(250);

  currentElement = function () {
    post("boutique:buyWeapon", { index: index + 1 });
  };
}

function buyMoney(index) {
  $("#productConfirmationPage").fadeIn(250);

  currentElement = function () {
    post("boutique:buyMoney", { index: index + 1 });
  };
}

function random(min, max) {
  return Math.floor(Math.random() * (max - min) + min);
}

function closeCasePrizeList2() {
  $("#caseOpeningPage").fadeOut(250);
}

function viewCase(index) {
  $("#CasesCatViewMenu").fadeOut(250);
  $("#caseOpeningPage").fadeIn(250);
  const element = cases[index];

  document.getElementById("caseGains").innerHTML = "";
  document.getElementById(
    "caseGains2"
  ).innerHTML = `<div class="exitBox" onclick="closeCasePrizeList2()"><svg class="svgIco" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M6 6l12 12M18 6 6 18"/></svg></div>`;

  for (let gain of element.gains) {
    $("#caseGains2").append(`
            <div class="casePrize">
                <h3 class="casePrizeName">
                    ${gain.label}
                    <p>${gain.typeLabel}</p>
                </h3>
                <img src="./img/${gain.img}.png" alt="" class="casePrizeImg" />
            </div>
        `);
  }
}

function buyCase(index) {
  $("#productConfirmationPage").fadeIn(250);

  currentElement = function () {
    const element = cases[index];

    $("#CasesCatViewMenu").fadeOut(250);

    if (coins >= element.coins) {
      post("boutique:buyCase", {
        caseIndex: index + 1
      });
    } else {
      notify("~r~Vous n'avez pas assez de crédits");
    }
  };
}

function closeViewVehicle() {
  $("#vehicleViewPage").fadeOut(250);
}

function closeViewHelicopter() {
  $("#helicopterViewPage").fadeOut(250);
}

function openLink(index) {
  openUrl(tebex[index].link);
}

function openDiscordLink(event) {
  event.preventDefault();
  openUrl("https://discord.gg/parislife");
}

function useCodeButtonPromo() {
  let code = document.getElementById("promoValue").value;
  post("boutique:useCodePromo", {
    code: code,
  });
  $("#promoPage").fadeOut(250);
}

function viewVehicle(index) {
  const element = vehicles[index];

  document.getElementById("vehicleViewPage").innerHTML = "";
  document.getElementById("vehicleViewPage").insertAdjacentHTML(
    "beforeend",
    `
        <div class="vehicleViewBox">
            <div class="vehicleViewLeftSide">
                <h2 class="vehicleViewName">
                    ${element.label}
                    <p>Véhicule</p>
                </h2>
                <img src="./img/${element.img
    }.png" alt="" class="vehicleViewImg" />
                <h3 class="vehicleViewPriceBox">
                    Prix
                    <div><img src="./img/coins.png" style="width: 20px;"></i> ${element.coins
    }</div>
                </h3>
            </div>
            <div class="vehicleViewRightSide">
                <div class="vehicleInformationBox">
                    <div class="vehicleInformation">
                        <div class="vehicleInfoTitle">
                            Vitesse maximum
                            <p>${element.speed}</p>
                        </div>
                        <div class="vehicleInfoLine">
                            <div class="vehicleInfoLines"style="width: ${element.speed <= 100 ? element.speed : 100
    }%"></div>
                        </div>
                    </div>
                    <div class="vehicleInformation">
                        <div class="vehicleInfoTitle">
                            Nombre de sièges
                            <p>${element.seat}</p>
                        </div>
                        <div class="vehicleInfoLine">
                            <div class="vehicleInfoLines"style="width: ${(element.seat / 6) * 100 <= 100
      ? (element.seat / 6) * 100
      : 100
    }%"></div>
                        </div>
                    </div>
                </div>
                <div class="vehicleViewButtonBox">
                    <div class="testButton" onclick="testVehicle(${index})">Tester</div>
                    <div class="vehicleBuyButton" onclick="buyVehicle(${index})">Acheter maintenant</div>
                </div>
            </div>
            <div class="exitBox" onclick="closeViewVehicle()"><svg class="svgIco" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M6 6l12 12M18 6 6 18"/></svg></div>
        </div>
  `
  );

  $("#vehicleViewPage").fadeIn(250);
}

function viewHelicopter(index) {
  const element = helicopters[index];

  document.getElementById("helicopterViewPage").innerHTML = "";
  document.getElementById("helicopterViewPage").insertAdjacentHTML(
    "beforeend",
    `
        <div class="vehicleViewBox">
            <div class="vehicleViewLeftSide">
                <h2 class="vehicleViewName">
                    ${element.label}
                    <p>Hélicoptère</p>
                </h2>
                <img src="./img/${element.img
    }.png" alt="" class="vehicleViewImg" />
                <h3 class="vehicleViewPriceBox">
                    Prix
                    <div><img src="./img/coins.png" style="width: 20px;"></i> ${element.coins
    }</div>
                </h3>
            </div>
            <div class="vehicleViewRightSide">
                <div class="vehicleInformationBox">
                    <div class="vehicleInformation">
                        <div class="vehicleInfoTitle">
                            Vitesse maximum
                            <p>${element.speed}</p>
                        </div>
                        <div class="vehicleInfoLine">
                            <div class="vehicleInfoLines" style="width: ${element.speed <= 100 ? element.speed : 100
    }%"></div>
                        </div>
                    </div>
                    <div class="vehicleInformation">
                        <div class="vehicleInfoTitle">
                            Nombre de sièges
                            <p>${element.seat}</p>
                        </div>
                        <div class="vehicleInfoLine">
                            <div class="vehicleInfoLines" style="width: ${(element.seat / 6) * 100 <= 100
      ? (element.seat / 6) * 100
      : 100
    }%"></div>
                        </div>
                    </div>
                </div>
                <div class="vehicleViewButtonBox">
                    <div class="vehicleBuyButton" onclick="buyHelicopter(${index})">Acheter maintenant</div>
                </div>
            </div>
            <div class="exitBox" onclick="closeViewHelicopter()"><svg class="svgIco" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M6 6l12 12M18 6 6 18"/></svg></div>
        </div>
  `
  );

  $("#helicopterViewPage").fadeIn(250);
}

// ParislifeRP : onglets « Véhicules » / « Motos », triés du plus cher au moins cher
let vehicleKind = "voiture";

function setVehicles() {
  const list = document.getElementById("vehicleListData");
  list.innerHTML = "";

  const counts = { voiture: 0, moto: 0 };
  const items = [];
  for (let [index, element] of vehicles.entries()) {
    const kind = element.kind === "moto" ? "moto" : "voiture";
    counts[kind]++;
    if (kind === vehicleKind) items.push({ index, element });
  }
  document.getElementById("vehCountCar").textContent = counts.voiture;
  document.getElementById("vehCountMoto").textContent = counts.moto;
  document.querySelectorAll("#vehicleTabs .subTab").forEach((tab) => {
    tab.classList.toggle("active", tab.dataset.kind === vehicleKind);
  });

  items.sort((a, b) => (b.element.coins || 0) - (a.element.coins || 0)
    || String(a.element.label).localeCompare(String(b.element.label), "fr"));

  for (const { index, element } of items) {
    list.insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>${vehicleKind === "moto" ? "Moto" : "Véhicule"}</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">
                    ${element.coins}
                </div>

                <div class="productButton" onclick="viewVehicle(${index})">Voir</div>
            </div>
        `
    );
  }
  list.scrollTop = 0;
}

$(document).on("click", "#vehicleTabs .subTab", function () {
  vehicleKind = this.dataset.kind;
  setVehicles();
});

function setHelicopters() {
  document.getElementById("helicopterListData").innerHTML = "";

  for (let [index, element] of helicopters.entries()) {
    document.getElementById("helicopterListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>Hélicoptère</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">
                    ${element.coins}
                </div>

                <div class="productButton" onclick="viewHelicopter(${index})">Voir</div>
            </div>
        `
    );
  }
}

// ParislifeRP : vitrine des armes permanentes VIP (en rouge), pour donner envie
let vipWeapons = [];

function openVipByLabel(label) {
  const index = tebex.findIndex((t) => t.label === label);
  if (index >= 0) openVipDetail(index);
}

function setWeapons() {
  document.getElementById("weaponListData").innerHTML = "";

  if (vipWeapons.length) {
    document.getElementById("weaponListData").insertAdjacentHTML(
      "beforeend",
      `<div class="productSection vipSection">👑 Exclusivités VIP <span>armes permanentes</span></div>`
    );
    for (const element of vipWeapons) {
      const vip = escapeText(element.vip);
      document.getElementById("weaponListData").insertAdjacentHTML(
        "beforeend",
        `
            <div class="productBox vipWeapon" onclick="openVipByLabel('${vip.replace(/'/g, "\\'")}')">
                <div class="vipBadge2">${vip}</div>
                <h4 class="productName"><span class="permTag">PERMANENTE</span>${escapeText(element.label)}<p>${escapeText(element.note || "Arme exclusive VIP")}</p></h4>
                <img src="./img/${element.img}.png" onerror="this.onerror=null;this.src='./img/weapons/item.png'" alt="" class="productimg" />
                <div class="productButton vipWeaponBtn">Obtenir le VIP</div>
            </div>
        `
      );
    }
    document.getElementById("weaponListData").insertAdjacentHTML(
      "beforeend",
      `<div class="productSection">🔫 Armes <span>${weapons.length}</span></div>`
    );
  }

  for (let [index, element] of weapons.entries()) {
    document.getElementById("weaponListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>Arme</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">
                    ${element.coins}
                </div>

                <div class="productButton" onclick="buyWeapon(${index})">Acheter maintenant</div>
            </div>
        `
    );
  }
}

function setMoney() {
  document.getElementById("moneyListData").innerHTML = "";

  for (let [index, element] of money.entries()) {
    document.getElementById("moneyListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>Argent</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">
                    ${element.coins}
                </div>

                <div class="productButton" onclick="buyMoney(${index})">Acheter maintenant</div>
            </div>
        `
    );
  }
}

function setTebex() {
  document.getElementById("tebexListData").innerHTML = "";

  for (let [index, element] of tebex.entries()) {
    if (element.label.toUpperCase().includes("VIP")) continue; // les packs VIP ont leur propre onglet

    document.getElementById("tebexListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="creditsBox">
                <h4 class="creditsName">
                ${element.label}
            </h4>
            <img src="./img/${element.img}.png" alt="" class="creditsImg" />
            <div class="creditsBuyButton" onclick="openLink(${index})">${element.price}€</div>
        </div>
        `
    );
  }
}

// ParislifeRP : VIP du plus cher au moins cher, clic sur la carte = détail des avantages
function setVipOffers() {
  const list = document.getElementById("vipListData");
  list.innerHTML = "";

  const items = [];
  for (let [index, element] of tebex.entries()) {
    if (!element.label.toUpperCase().includes("VIP")) continue; // seuls les paliers VIP ici
    items.push({ index, element });
  }
  items.sort((a, b) => (b.element.price || 0) - (a.element.price || 0));

  for (const { index, element } of items) {
    const perks = Array.isArray(element.description) ? element.description : [];
    list.insertAdjacentHTML(
      "beforeend",
      `
            <div class="packCard">
                <img src="./img/${element.img}.png" alt="" class="packIcon" onclick="openVipDetail(${index})" />
                <h4 class="packName" onclick="openVipDetail(${index})">${escapeText(element.label)}</h4>
                <div class="packPerks">
                  ${perks.length
                    ? perks.map((p) => `<div class="packPerk"><span>•</span><span>${escapeText(p).replace(/PERMANENTE?S?/g, (m) => `<b class="permWord">${m}</b>`)}</span></div>`).join("")
                    : `<div class="packPerk muted">Avantages bientôt disponibles.</div>`}
                </div>
                <div class="packPrice">${element.price} €</div>
                <div class="packBuy" onclick="openLink(${index})"><i class="fa-solid fa-cart-shopping"></i> Acheter</div>
            </div>
        `
    );
  }
}

function escapeText(s) {
  return String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
}

function openVipDetail(index) {
  const vip = tebex[index];
  if (!vip) return;
  const perks = Array.isArray(vip.description) ? vip.description : [];
  const notes = Array.isArray(vip.notes) ? vip.notes : [];

  const page = document.getElementById("vipDetailPage");
  page.innerHTML = `
    <div class="vipDetailBox">
      <div class="vipDetailHead">
        <img src="./img/${vip.img}.png" alt="" />
        <div>
          <h2>${escapeText(vip.label)}</h2>
          <p>${escapeText(vip.duration || "")}</p>
        </div>
        <div class="vipDetailPrice">${vip.price}€</div>
      </div>
      <div class="vipDetailList">
        ${perks.length
          ? perks.map((p) => `<div class="vipPerk"><span>✔️</span><span>${escapeText(p).replace(/PERMANENTE?S?/g, (m) => `<b class="permWord">${m}</b>`)}</span></div>`).join("")
          : `<div class="vipEmpty">Le détail de ce VIP sera bientôt disponible.</div>`}
      </div>
      ${notes.length ? `<div class="vipNotes">${notes.map((n) => `* ${escapeText(n)}`).join("<br>")}</div>` : ""}
      <div class="vipDetailActions">
        <div class="vipBtn ghost" onclick="closeVipDetail()">Retour</div>
        <div class="vipBtn primary" onclick="openLink(${index})">Acheter sur Tebex · ${vip.price}€</div>
      </div>
    </div>`;
  $("#vipDetailPage").fadeIn(200);
}

function closeVipDetail() {
  $("#vipDetailPage").fadeOut(200);
}

function setCases() {
  document.getElementById("caseListData").innerHTML = "";

  for (let [index, element] of cases.entries()) {
    document.getElementById("caseListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>Caisse</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">    
                    ${element.coins}
                </div>

                <div class="productButton" onclick="viewCase(${index})">Voir</div>
                <div class="productButton" onclick="buyCase(${index})">Acheter et ouvrir</div>
            </div>
        `
    );
  }
}

// Onglet NOUVEAUTÉS : chaque élément doit préciser son "type" d'origine
// (vehicle, helicopter, weapon, money, case) et son "index" dans le tableau
// correspondant, afin de réutiliser les bonnes actions (voir/acheter).
// Exemple d'élément attendu depuis Lua :
// { type: "vehicle", index: 0, label: "Zentorno", img: "zentorno", coins: 18500 }
const newItemTypeLabels = {
  vehicle: "Véhicule",
  helicopter: "Hélicoptère",
  weapon: "Arme",
  money: "Argent",
  case: "Caisse",
};

const newItemActions = {
  vehicle: (index) => `viewVehicle(${index})`,
  helicopter: (index) => `viewHelicopter(${index})`,
  weapon: (index) => `buyWeapon(${index})`,
  money: (index) => `buyMoney(${index})`,
  case: (index) => `viewCase(${index})`,
};

const newItemButtonLabels = {
  vehicle: "Voir",
  helicopter: "Voir",
  weapon: "Acheter maintenant",
  money: "Acheter maintenant",
  case: "Voir",
};

function setNewItems() {
  document.getElementById("newListData").innerHTML = "";

  for (let element of newItems) {
    const typeLabel = newItemTypeLabels[element.type] || "";
    const action = newItemActions[element.type]
      ? newItemActions[element.type](element.index)
      : "";
    const buttonLabel = newItemButtonLabels[element.type] || "Voir";
    const extraButton =
      element.type === "case"
        ? `<div class="productButton" onclick="buyCase(${element.index})">Acheter et ouvrir</div>`
        : "";

    document.getElementById("newListData").insertAdjacentHTML(
      "beforeend",
      `
            <div class="productBox">
                <h4 class="productName">${element.label}<p>${typeLabel}</p></h4>
                <img src="./img/${element.img}.png" alt="" class="productimg" />

                <div class="productPrice">
                    <img src="./img/coins.png" style="
                        width: 20px;
                    ">
                    ${element.coins}
                </div>

                <div class="productButton" onclick="${action}">${buttonLabel}</div>
                ${extraButton}
            </div>
        `
    );
  }
}

function useCodePromo() {
  $("#promoPage").fadeIn(250);
}

function closePromoCode() {
  $("#promoPage").fadeOut(250);
}
document.addEventListener("keydown", function (event) {
  if (event.key === "Escape" && $("#vipDetailPage").is(":visible")) {
    closeVipDetail();
  } else if (event.key === "Escape" && $("#menuBox").is(":visible")) {
    closeAll();
  }
});

window.addEventListener("message", function (e) {
  let event = e.data;

  if (event.type === "setVehicles") {
    vehicles = event.vehicles;
    setVehicles();
  } else if (event.type === "setHelicopters") {
    helicopters = event.helicopters;
    setHelicopters();
  } else if (event.type === "setWeapons") {
    weapons = event.weapons;
    vipWeapons = event.vipWeapons || [];
    setWeapons();
  } else if (event.type === "setMoney") {
    money = event.money;
    setMoney();
  } else if (event.type === "setTebex") {
    tebex = event.tebex;
    setTebex();
    setVipOffers();
  } else if (event.type === "setCases") {
    cases = event.cases;
    setCases();
  } else if (event.type === "setNewItems") {
    newItems = event.newItems;
    setNewItems();
  } else if (event.type === "setCoins") {
    coins = event.coins;
    refreshStats();
  } else if (event.type === "setStoreCode") {
    storeCode = event.storeCode;
    refreshStats();
  } else if (event.type === "setVip") {
    vipLabel = event.vip;
    refreshVip();
  } else if (event.type === "toggleState") {
    if (event.state) {
      backToNew(); // ouvre toujours sur l'accueil
      $("#menuBox").fadeIn(500);
    } else {
      $("#menuBox").fadeOut(500);
    }
  } else if (event.type === "notify") {
    notify(event.notif);
  } else if (event.type === "setBoutiqueName") {
    this.document.getElementById("boutiqueName").textContent = event.name;
  } else if (event.type === "startCaseSpin") {
    let element = cases[event.caseIndex - 1]; // LUA indexes are 1-based, JS are 0-based
    let winIndex = event.winIndex - 1; // 1-based to 0-based

    caseOpeningSound.play();
    $("#caseOpeningPage").fadeIn(250);

    document.getElementById("caseGains").innerHTML = "";
    document.getElementById("caseGains2").innerHTML = "";

    for (let i = 0; i < 210; i++) {
      let index = random(0, element.gains.length);
      if (i === 40) {
        index = winIndex;
      }
      let gain = element.gains[index];

      $("#caseGains").append(`
          <div class="casePrize" id="itemNumber${i}" data-rarity="${index}">
              <h3 class="casePrizeName">
                  ${gain.label}
                  <p>${gain.typeLabel}</p>
              </h3>
              <img src="./img/${gain.img}.png" alt="" class="casePrizeImg" />
          </div>
      `);
    }

    $(".casePrize").first().css("margin-left", 0);

    let childNumber = 40;

    $(".casePrize")
      .first()
      .animate(
        {
          marginLeft: -(
            $("#itemNumber" + childNumber).position().left -
            screen.width / 4
          ),
        },
        5000,
        function () {
          $("#itemNumber" + childNumber).css("background-color", "green");
          let win = element.gains[parseInt($("#itemNumber" + childNumber).attr("data-rarity"))];

          $("#productConfirmationPage2").fadeIn(250);

          currentElement = function () {
            post("boutique:winCase", {
              sell: false
            });

            setTimeout(() => {
              $("#caseOpeningPage").fadeOut(250);
            }, 3500);
          };
        }
      );
  }
});

$("#menuBox").hide(0);


// =====================================================================
//  RÉCOMPENSE DU JOUR : roue gratuite (1 tour par jour, décidé par le serveur)
// =====================================================================
const Daily = { status: null, rotation: 0, spinning: false, timer: null };

function dailyPost(name) {
  return new Promise((resolve) => {
    $.post(`https://${resourceName()}/${name}`, JSON.stringify({}))
      .done((d) => resolve(typeof d === "string" ? JSON.parse(d) : d))
      .fail(() => resolve(null));
  });
}

function formatDuration(s) {
  s = Math.max(0, Math.floor(s));
  const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
  return `${String(h).padStart(2, "0")}:${String(m).padStart(2, "0")}:${String(sec).padStart(2, "0")}`;
}

// Sons de la roue (mêmes fichiers que les caisses)
let dailySound = null;
function playDailySound(src, volume) {
  try {
    if (typeof Howl === "function") {
      dailySound = new Howl({ src: [src], volume: volume || 1.0 });
      dailySound.play();
    } else {
      dailySound = new Audio(src);
      dailySound.volume = volume || 1.0;
      dailySound.play().catch(() => {});
    }
  } catch (e) {}
}
function stopDailySound() {
  try {
    if (dailySound && dailySound.stop) dailySound.stop();
    else if (dailySound && dailySound.pause) dailySound.pause();
  } catch (e) {}
}

// Bande horizontale façon ouverture de caisse
const REEL_LEN = 60;       // nombre de cases dans la bande
const REEL_WIN = 50;       // position de la case gagnante

function pickVisual(segments) {
  // tirage visuel pondéré (le jackpot apparaît rarement, pour le suspense)
  const pool = segments.map((s) => (s.chance ? 1.2 : (s.weight || 1)));
  const total = pool.reduce((a, b) => a + b, 0);
  let r = Math.random() * total;
  for (let i = 0; i < segments.length; i++) { r -= pool[i]; if (r <= 0) return i; }
  return 0;
}

function reelCard(s) {
  const rarity = s.vip ? "vip" : (s.coins >= 100 ? "gold" : s.coins >= 25 ? "rare" : "common");
  return `<div class="reelCard ${rarity}" style="--c:${s.color || "#3b3f4a"}">
      ${s.vip
        ? `<img src="./img/${s.img || "vipsecrett"}.png" alt=""><b>VIP SECRET+</b>`
        : `<img src="./img/coins.png" alt=""><b>${s.coins}</b><small>GoldCoins</small>`}
    </div>`;
}

function buildReel(segments, winIndex) {
  const track = document.getElementById("dailyTrack");
  if (!segments || !segments.length) { track.innerHTML = ""; return; }
  const cards = [];
  for (let i = 0; i < REEL_LEN; i++) {
    const idx = (i === REEL_WIN && winIndex != null) ? winIndex : pickVisual(segments);
    cards.push(reelCard(segments[idx]));
  }
  track.style.transition = "none";
  track.style.transform = "translateX(0px)";
  track.innerHTML = cards.join("");
}

function drawDailyWheel(segments) {
  if (!Daily.spinning) buildReel(segments, null);
}

function renderDailyStreak(st) {
  const days = st.streakDays || 7;
  let html = "";
  for (let d = 1; d <= days; d++) {
    const done = d <= (st.streak || 0);
    const last = d === days;
    html += `<div class="dailyDay ${done ? "done" : ""} ${last ? "last" : ""}">
      <small>Jour ${d}</small><b>${last ? "x" + (st.multiplier || 2) : done ? "✔" : "•"}</b></div>`;
  }
  document.getElementById("dailyStreak").innerHTML = html;
  document.getElementById("dailyMult").textContent = "x" + (st.multiplier || 2);
}

function updateDailyButton() {
  const st = Daily.status;
  const btn = document.getElementById("dailySpinBtn");
  const next = document.getElementById("dailyNext");
  clearInterval(Daily.timer);
  document.getElementById("dailyDot").style.display = st && st.canSpin ? "inline-flex" : "none";
  const sub = document.getElementById("dailyCatSub");
  if (sub) sub.textContent = st && st.canSpin ? "Disponible !" : "Reviens demain";
  // onglet mis en avant (clignote davantage quand le tirage est disponible)
  const tab = document.getElementById("dailyBoxCat");
  if (tab) tab.classList.toggle("ready", !!(st && st.canSpin));
  if (!st || !st.enabled) {
    btn.classList.add("disabled");
    btn.textContent = "Indisponible";
    next.textContent = "";
    return;
  }
  if (st.canSpin) {
    btn.classList.remove("disabled");
    btn.textContent = "Lancer le tirage";
    next.textContent = "Ton tirage gratuit est disponible !";
    return;
  }
  btn.classList.add("disabled");
  btn.textContent = "Tirage déjà fait aujourd'hui";
  let remaining = st.nextIn || 0;
  const tick = () => {
    next.textContent = `Prochain tirage dans ${formatDuration(remaining)}`;
    if (remaining <= 0) { clearInterval(Daily.timer); loadDaily(); }
    remaining--;
  };
  tick();
  Daily.timer = setInterval(tick, 1000);
}

async function loadDaily() {
  const st = await dailyPost("boutique:dailyStatus");
  Daily.status = st;
  if (!st) return updateDailyButton();
  drawDailyWheel(st.segments || []);
  renderDailyStreak(st);
  updateDailyButton();
}

async function spinDaily() {
  const st = Daily.status;
  if (Daily.spinning || !st || !st.canSpin) return;
  Daily.spinning = true;
  document.getElementById("dailySpinBtn").classList.add("disabled");
  document.getElementById("dailyResult").textContent = "";

  const res = await dailyPost("boutique:dailySpin");
  if (!res || !res.ok) {
    Daily.spinning = false;
    document.getElementById("dailyResult").textContent =
      res && res.reason === "already" ? "Tu as déjà fait ton tirage aujourd'hui." : "Impossible de lancer le tirage pour le moment.";
    return loadDaily();
  }

  // Bande : la case gagnante (position REEL_WIN) s'arrête sous le repère central
  buildReel(st.segments || [], res.index - 1);
  const track = document.getElementById("dailyTrack");
  const reel = document.getElementById("dailyReel");
  void track.offsetWidth; // applique la position de départ avant l'animation
  const card = track.children[REEL_WIN];
  const cardW = card.offsetWidth;
  const jitter = (Math.random() - 0.5) * cardW * 0.7;
  const target = card.offsetLeft + cardW / 2 - reel.clientWidth / 2 + jitter;
  playDailySound("sounds/caseOpening.mp3", 0.6);
  track.style.transition = "transform 5s cubic-bezier(0.12, 0.8, 0.18, 1)";
  track.style.transform = `translateX(${-target}px)`;

  setTimeout(() => {
    Daily.spinning = false;
    stopDailySound();
    playDailySound("sounds/collected.mp3", 0.8);
    const won = document.getElementById("dailyTrack").children[REEL_WIN];
    if (won) won.classList.add("won");
    if (res.vip) {
      document.getElementById("dailyResult").innerHTML = `🏆 <b>JACKPOT !</b> Tu gagnes le <b class="dailyVipWin">${res.vip}</b> (${res.days} jours) !`
        + (res.given ? "" : `<br><small>Un membre du staff va te l'attribuer très vite.</small>`);
    } else {
      const bonus = res.bonus ? ` <span class="dailyBonus">Bonus de série x${st.multiplier || 2} !</span>` : "";
      document.getElementById("dailyResult").innerHTML = `🎉 Tu gagnes <b>${res.coins} GoldCoins</b> !${bonus}`;
    }
    Daily.status = Object.assign({}, st, { canSpin: false, nextIn: res.nextIn, streak: res.streak });
    renderDailyStreak(Daily.status);
    updateDailyButton();
  }, 5200);
}

$("#dailyBoxCat").click(() => {
  showCategoryPage("DailyCatMenu");
  loadDaily();
});

$(document).on("click", "#dailySpinBtn", spinDaily);

// Pastille « tour disponible » dès l'ouverture de la boutique
window.addEventListener("message", (e) => {
  if (e.data && e.data.type === "toggleState" && e.data.state) loadDaily();
});

// =====================================================================
// Molette de la souris : fait défiler la zone sous le curseur
// (le navigateur de FiveM ne le fait pas toujours tout seul)
// =====================================================================
document.addEventListener("wheel", function (e) {
  let el = e.target;
  while (el && el !== document.body) {
    const style = getComputedStyle(el);
    const canScroll = /(auto|scroll)/.test(style.overflowY) && el.scrollHeight > el.clientHeight + 1;
    if (canScroll) {
      const step = e.deltaMode === 1 ? e.deltaY * 40 : e.deltaMode === 2 ? e.deltaY * el.clientHeight : e.deltaY;
      el.style.scrollBehavior = "auto";
      el.scrollTop += step;
      e.preventDefault();
      return;
    }
    el = el.parentElement;
  }
}, { passive: false });
