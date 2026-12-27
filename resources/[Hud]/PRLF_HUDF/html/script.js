$(function () {
    function display(bool) {
        if (bool) {
            $("#container").show();
        } else {
            $("#container").hide();
        }
    }
    display(true)
    $("#box3").show();
    var isAlcoolShown = true;
    var isDrogueShown = true;

    $("#box3").show();

    function updateDate() {
        var date = new Date();
        var options = { day: 'numeric', month: 'short', year: 'numeric' };
        var dateStr = date.toLocaleDateString('fr-FR', options);
        var hours = date.getHours().toString().padStart(2, '0');
        var minutes = date.getMinutes().toString().padStart(2, '0');
        $("#hud-only-date").text(dateStr);
        $("#hud-only-time").text(hours + ":" + minutes);
    }
    setInterval(updateDate, 1000);
    updateDate();

    // ParislifeRP : anneaux de statut (vie / faim / soif)
    var RING_CIRC = 2 * Math.PI * 18;
    document.querySelectorAll(".status-ring .ring-fill").forEach(function (c) {
        c.style.strokeDasharray = RING_CIRC;
        c.style.strokeDashoffset = 0;
    });
    function setRing(id, value) {
        var ring = document.getElementById("ring-" + id);
        if (!ring || value === undefined || value === null) return;
        var v = Math.round(Math.max(0, Math.min(100, Number(value) || 0)));
        ring.querySelector(".ring-fill").style.strokeDashoffset = RING_CIRC * (1 - v / 100);
        ring.querySelector(".ring-value").textContent = v;
        ring.classList.toggle("low", v > 0 && v <= 20);
        ring.classList.toggle("empty", v === 0);
    }


    // ParislifeRP : panneau statuts (design seedproject)
    function plClamp(v) { return Math.max(0, Math.min(100, Number(v) || 0)); }
    function setPerk(id, value) {
        if (value === undefined || value === null) return;
        var el = document.getElementById("pl-" + id);
        if (!el) return;
        var v = plClamp(value);
        el.querySelector(".pl-perk-fill").style.transform = "translateY(" + (100 - v) + "%)";
        el.classList.toggle("low", v <= 20);
    }
    function setBar(id, value) {
        if (value === undefined || value === null) return;
        var el = document.getElementById("pl-" + id);
        if (el) el.style.width = plClamp(value) + "%";
    }

    window.addEventListener('message', function (event) {
        // ParislifeRP : masquer / afficher tout le HUD d'un coup
        if (event.data.action === "hudVisible") {
            document.body.style.visibility = event.data.value ? "visible" : "hidden";
            return;
        }
        if (event.data.action === "plIdentity") {
            document.getElementById("pl-name").textContent = event.data.name || "\u00a0";
            document.getElementById("pl-age").textContent = event.data.age || "\u00a0";
            return;
        }
        if (event.data.type === "ui") {
            if (event.data.status == true) {
                display(true)
            }
            else {
                display(false)
            }
        }
        else if (event.data.type === "update") {
            $("#hud-id-unified").text("#" + event.data.id);
            $("#hud-count-unified").text(event.data.playerCount);

            var date = new Date();
            setRing("health", event.data.health);
            setRing("hunger", event.data.food);
            setRing("thirst", event.data.water);
            setPerk("food", event.data.food);
            setPerk("water", event.data.water);
            setBar("health", event.data.health);
            setBar("armor", event.data.armor);

            if (event.data.alcool > 0) {
                if (!isAlcoolShown) {
                    $("#alcool-container").css({ opacity: 0 });
                    $("#alcool-container").show();
                    $("#alcool-container").animate({ opacity: 1 }, 500, function () {
                        $("#alcool-container").animate({ opacity: 1 }, 100)
                    });

                    isAlcoolShown = true;
                }
                document.getElementById("alcool").style.width = event.data.alcool + "%";
            }
            else if (event.data.alcool == 0) {
                if (isAlcoolShown) {
                    $("#alcool-container").css({ opacity: 1 });
                    $("#alcool-container").animate({ opacity: 0 }, 500, function () {
                        $("#alcool-container").animate({ opacity: 1 }, 100)
                        $("#alcool-container").hide();
                    });

                    isAlcoolShown = false;
                }
            }
            if (event.data.drogue > 0) {
                if (!isDrogueShown) {
                    $("#drogue-container").css({ opacity: 0 });
                    $("#drogue-container").show();
                    $("#drogue-container").animate({ opacity: 1 }, 500, function () {
                        $("#drogue-container").animate({ opacity: 1 }, 100)
                    });

                    isDrogueShown = true;
                }
                document.getElementById("drogue").style.width = event.data.drogue + "%";
            }
            else if (event.data.drogue == 0) {
                if (isDrogueShown) {
                    $("#drogue-container").css({ opacity: 1 });
                    $("#drogue-container").animate({ opacity: 0 }, 500, function () {
                        $("#drogue-container").animate({ opacity: 1 }, 100)
                        $("#drogue-container").hide();
                    });

                    isDrogueShown = false;
                }
            }

        }


    })
})

function rgba(hex, opacity) {
    hex = hex.replace('#', '');
    redColor = parseInt(hex.substring(0, 2), 16);
    greenColor = parseInt(hex.substring(2, 4), 16);
    blueColor = parseInt(hex.substring(4, 6), 16);

    result = 'rgba(' + redColor + ',' + greenColor + ',' + blueColor + ',' + opacity / 100 + ')';
    return result;
}

var loadJS = function (url, implementationCode, location) {
    var scriptTag = document.createElement('script');
    scriptTag.src = url;

    scriptTag.onload = implementationCode;
    scriptTag.onreadystatechange = implementationCode;

    location.appendChild(scriptTag);
};



function ajaxio(method, url, type = null, data = null) {
    return new Promise((resolve, reject) => {
        const req = new XMLHttpRequest();
        req.open(method, url, true);

        if (method == 'POST') {
            if (type == 'json' && data != null) {
                req.setRequestHeader('Content-Type', 'application/json');
                var data = JSON.stringify(data);
            }
            else { req.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded'); }
        }

        req.onload = () => req.status === 200 ? resolve(req.response) : reject(Error(req.statusText));
        req.onerror = (e) => reject(Error(`Network Error: ${e}`));

        if (method == 'POST') { req.send(data); }
        else { req.send(); }
    });
}


// ParislifeRP : non énumérable, sinon jQuery .css({...}) / $.each plantent
Object.defineProperty(Object.prototype, "addMultiListener", { enumerable: false, configurable: true, writable: true, value: function (eventNames, listener) {
    var events = eventNames.split(' ');

    if (NodeList.prototype.isPrototypeOf(this) == true) {
        for (var x = 0, xLen = this.length; x < xLen; x++) {
            for (var i = 0, iLen = events.length; i < iLen; i++) { this[x].addEventListener(events[i], listener, false); }
        }
    }

    else if (HTMLElement.prototype.isPrototypeOf(this) == true) {
        for (var i = 0, iLen = events.length; i < iLen; i++) { this.addEventListener(events[i], listener, false); }
    }
} });


window.onload = function () {

    var eventCallback = {
        ui: function (data) {
            var config = data.config;

            // document.querySelector('.info.server').style.display = 'block';
            // document.querySelector('.info.player').style.top = '55px';

            if (config.showDate == true) { document.querySelector('#date').style.display = 'block'; }
            if (config.showLocation == true) { document.querySelector('#location').style.display = 'block'; }

            if (config.showVoice == true) { document.querySelector('#voice').style.display = 'block'; }
            else if (config.showVoice == false) { document.querySelector('.info.time-and-place').style.right = '25px'; }

            if (config.showWeapons == true) { document.querySelector('#weapon').style.display = 'block'; }

            if (config.showWalletMoney == true) { document.querySelector('#wallet').style.display = 'block'; }
            if (config.showBankMoney == true) { document.querySelector('#bank').style.display = 'block'; }
            if (config.showJob == true) { document.querySelector('#job').style.display = 'block'; }


        },
        element: function (data) {
            if (data.task == 'enable') { document.querySelector('#' + data.value).style.display = 'block'; }
            else if (data.task == 'disable') { document.querySelector('#' + data.value).style.display = 'none'; }
        },
        setText: function (data) {
            var key = document.querySelector('#' + data.id + ' span');
            var html = data.value;
            // ParislifeRP : groupe vide (ou « : » sans nom) -> « Aucun »
            if (data.id === 'gang' && (!html || !String(html).replace(/[\s:]/g, ''))) html = 'Aucun';
            saferInnerHTML(key, html);
        },
        setFont: function (data) {
            document.querySelector('#font').href = data.url;
            document.body.style.fontFamily = data.name;
        },

        setLogo: function (data) { document.querySelector('#server-logo-img').setAttribute('src', data.value); },

        // ParislifeRP : afficher / cacher la pastille entreprise
        showSociety: function (data) {
            var el = document.getElementById('society');
            if (el) el.style.display = data.value ? 'flex' : 'none';
        },

        setMoney: function (data) {
            // ParislifeRP : format français (48 230 €)
            data.value = Math.floor(Number(data.value) || 0).toLocaleString('fr-FR') + ' €';
            var oldValue = document.querySelector('#' + data.id + ' span').innerHTML;
            if (oldValue != data.value) {
                var el = document.querySelector('#' + data.id);
                el.classList.remove('pulse'); void el.offsetWidth; el.classList.add('pulse');
            }
            eventCallback['setText'](data);
        },


        updateVehicle: function (data) {
            updateFbSpeedo(data);

            var vehicleInfo = document.querySelector('.info.vehicle');
            var vehicleLights = document.querySelector('#lights');
            var vehicleSignals = document.querySelector('#signals');
            var vehicleFuel = document.querySelector('#fuel');
            var vehicleCruiser = document.querySelector('#vehicle-speed strong');
            var vehiclesCars = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 17, 18, 19, 20];

            if (data.status == true) {
                if (vehicleInfo.classList.contains('inactive')) {

                    vehicleLights.style.display = 'none';
                    vehicleSignals.style.display = 'none';
                    vehicleFuel.style.display = 'none';

                    if (vehiclesCars.indexOf(data.type) > -1) {
                        document.querySelector('#vehicle-others').style.display = 'none';
                        document.querySelector('#vehicle-gear').style.display = 'block';

                        vehicleLights.style.display = 'block';
                        vehicleSignals.style.display = 'block';
                        vehicleFuel.style.display = 'block';

                        document.querySelector('#vehicle-gear').style.display = 'block';
                    }

                    else {
                        document.querySelector('#vehicle-others').style.display = 'block';
                        document.querySelector('#vehicle-gear').style.display = 'none';
                        document.querySelector('#vehicle-others i').classList.remove('fa-biking', 'fa-helicopter', 'fa-ship');

                        if (data.type == 13) { document.querySelector('#vehicle-others i').classList.add('fa-biking'); }
                        else if (data.type == 14) { document.querySelector('#vehicle-others i').classList.add('fa-ship'); }
                        else if (data.type == 15) { document.querySelector('#vehicle-others i').classList.add('fa-helicopter'); }
                        else if (data.type == 16) { document.querySelector('#vehicle-others i').classList.add('fa-plane'); }
                        else if (data.type == 21) { document.querySelector('#vehicle-others i').classList.add('fa-train'); }
                    }

                    vehicleInfo.classList.remove('inactive');
                    vehicleInfo.classList.add('active', 'fadeIn');
                }

                if (vehicleInfo.classList.contains('updated') == false) {

                    var vehicleSpeedUnit = data.config.speedUnit.slice(0, 2) + '/' + data.config.speedUnit.slice(-1);
                    var vehicleAverageSpeed = Math.ceil(data.config.maxSpeed / 6);

                    vehicleInfo.classList.add('updated');
                    saferInnerHTML(vehicleCruiser, vehicleSpeedUnit);

                } var previousGear = document.querySelector('#vehicle-gear span').innerHTML;
                var currentGear = data.gear;
                if (previousGear != currentGear) { document.querySelector('#vehicle-gear').classList.add('pulse') }
                saferInnerHTML(document.querySelector('#vehicle-gear span'), data.gear);

                var speedometerCircle = document.querySelector('#progress-speed svg circle.speed');
                var speedPercentage = Math.floor(Math.floor(data.speed * 100) / data.config.maxSpeed);

                speedometerCircle.classList.remove('zero');
                speedometerCircle.classList.remove('twentyfive');
                speedometerCircle.classList.remove('fifty');
                speedometerCircle.classList.remove('seventyfive');

                if (speedPercentage >= 0 && speedPercentage <= 25) { speedometerCircle.classList.add('zero'); }
                else if (speedPercentage > 25 && speedPercentage <= 50) { speedometerCircle.classList.add('twentyfive'); }
                else if (speedPercentage > 50 && speedPercentage <= 75) { speedometerCircle.classList.add('fifty'); }
                else if (speedPercentage > 75) { speedometerCircle.classList.add('seventyfive'); }

                document.querySelector('#progress-speed svg circle.speed').style.strokeDashoffset = data.nail;
                saferInnerHTML(document.querySelector('#vehicle-speed span'), data.speed);

                if (vehicleCruiser.classList.contains(data.cruiser) == false) {
                    vehicleCruiser.classList.remove('on', 'off');
                    vehicleCruiser.classList.add(data.cruiser);
                } if (data.siren == true) { document.querySelector('#vehicle-gear').classList.add('pulsing'); }
                else { document.querySelector('#vehicle-gear').classList.remove('pulsing'); }

                if (vehicleLights.classList.contains(data.lights) == false) {
                    vehicleLights.classList.remove('normal', 'high', 'off');
                    vehicleLights.classList.add(data.lights);

                    if (data.lights == 'high') { vehicleLights.querySelector('i img').src = './img/vehicle-lights-high.png'; }
                    else { vehicleLights.querySelector('i img').src = './img/vehicle-lights.png'; }
                }
                if (vehicleSignals.classList.contains(data.signals) == false) {

                    vehicleSignals.querySelector('i').className = 'fa fa-arrows-alt-h';
                    vehicleSignals.classList.remove('left', 'right', 'both', 'off');

                    if ((data.signals == 'left') || (data.signals == 'right') || (data.signals == 'both')) {

                        var classSignal = 'fa-long-arrow-alt-' + data.signals;
                        if (data.signals == 'both') { classSignal = 'fa-arrows-alt-h'; }

                        vehicleSignals.querySelector('i').classList.add('fas', classSignal);
                        vehicleSignals.classList.add(data.signals, 'dying');
                    }

                    else if (data.signals == 'off') {
                        vehicleSignals.querySelector('i').classList.add('fas', 'fa-arrows-alt-h');
                        vehicleSignals.classList.remove('dying');
                        vehicleSignals.classList.add(data.signals);
                    }


                }
                vehicleFuel.querySelector('span').style.height = data.fuel + '%';

                if (data.fuel <= 35) {
                    if (vehicleFuel.classList.contains('dying') == false) { vehicleFuel.classList.add('dying'); }
                }
                else { vehicleFuel.classList.remove('dying'); }

            }
            else {
                if (vehicleInfo.classList.contains('active')) {
                    vehicleCruiser.classList.remove('on');

                    vehicleInfo.classList.remove('active');
                    vehicleInfo.classList.add('inactive', 'fadeOut');
                }

            }

        },

        toggleUi: function (data) {
            var uiID = document.querySelector('#ui');
            if (data.value == true) {
                uiID.style.display = 'block';
            }
            else {
                uiID.style.display = 'none';
            }
            // L'heure, la date et l'ID (déplacés près des barres) suivent le reste du HUD
            var infoLeft = document.querySelector('.hud-info-left');
            if (infoLeft) infoLeft.style.display = (data.value == true) ? 'flex' : 'none';
        },
    };

    document.querySelectorAll('.icon i').addMultiListener('webkitAnimationEnd mozAnimationEnd MSAnimationEnd oanimationend animationend', function () { this.parentElement.classList.remove('pulse'); this.parentElement.classList.remove('shooting'); });

    document.querySelectorAll('.info.vehicle').addMultiListener('webkitAnimationEnd mozAnimationEnd MSAnimationEnd oanimationend animationend', function () {
        this.classList.remove('fadeOut', 'fadeIn');
    });

    window.addEventListener('message', function (event) {
        if (event.data.action) {
            if (typeof eventCallback[event.data.action] === "function") eventCallback[event.data.action](event.data);
        }
    });
}

// ParislifeRP : compteur de vitesse (style fb_speedometer)
var FB_R = 18, FB_C = FB_R * 2 * Math.PI, FB_MAX = 280;
// Couleurs Parislife : bleu foncé (au lieu du vert)
var FB_BLUE = "#163180";
function fbColor(p) {
    return FB_BLUE;
}
// Essence : bleu foncé, orange quand il reste peu, rouge presque vide
function fbFuelColor(f) {
    if (f <= 10) return "#e3262e";
    if (f <= 25) return "#f5a623";
    return FB_BLUE;
}
function updateFbSpeedo(data) {
    var box = document.getElementById("fb-speedo");
    if (!box) return;
    if (!data.status) { box.style.display = "none"; return; }
    box.style.display = "block";

    var speed = Math.max(0, Number(data.speed) || 0);
    var capped = Math.min(speed, FB_MAX);
    var sp = document.getElementById("fb-speed-progress");
    sp.style.strokeDasharray = FB_C + ", " + FB_C;
    sp.style.strokeDashoffset = FB_C - (capped / (FB_MAX * (15 / 11))) * FB_C;
    var col = fbColor((speed / 150) * 100);
    document.getElementById("fb-stop-1").setAttribute("stop-color", col);
    document.getElementById("fb-stop-2").setAttribute("stop-color", col);
    document.getElementById("fb-speed").textContent = speed;
    if (data.config && data.config.speedUnit) {
        document.getElementById("fb-unit").textContent = data.config.speedUnit == "MPH" ? "mph" : "km/h";
    }

    var fuelBox = document.getElementById("fb-fuel");
    if (data.fuelPct === undefined || data.fuelPct === null) {
        fuelBox.style.display = "none";
    } else {
        fuelBox.style.display = "";
        var f = Math.max(0, Math.min(100, data.fuelPct));
        var fp = document.getElementById("fb-fuel-progress");
        fp.style.strokeDasharray = FB_C + ", " + FB_C;
        fp.style.strokeDashoffset = FB_C - (f / (100 * (15 / 11))) * FB_C;
        fp.setAttribute("stroke", fbFuelColor(f));
    }

}
