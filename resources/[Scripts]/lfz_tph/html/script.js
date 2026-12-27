var settingPreset = false;
let speakerEnabled = true;

const sendNuiEvent = (name, data, callback) => {
	$.post(`https://lfz_tph/${name}`, JSON.stringify(data), callback);
}


// ParislifeRP : icône de l'en-tête selon la fréquence (nom affiché dans config.lua > CustomNameChannel)
const RL_ICONS = {
	radio:   '<svg viewBox="0 0 24 24"><path d="M17 3h-1V1h-2v2H7a2 2 0 0 0-2 2v15a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2zm-5 16a3 3 0 1 1 0-6 3 3 0 0 1 0 6zm4-9H8V6h8v4z"/></svg>',
	// écusson police
	police:  '<svg viewBox="0 0 24 24"><path d="M12 1 3 4.5v6.2c0 5.4 3.8 10.4 9 11.8 5.2-1.4 9-6.4 9-11.8V4.5L12 1zm0 5.2 1.5 3 3.3.5-2.4 2.3.6 3.3-3-1.6-3 1.6.6-3.3-2.4-2.3 3.3-.5L12 6.2z"/></svg>',
	// croix médicale
	medical: '<svg viewBox="0 0 24 24"><path d="M9 2h6v7h7v6h-7v7H9v-7H2V9h7V2z"/></svg>',
	// flamme
	fire:    '<svg viewBox="0 0 24 24"><path d="M13.5.7s.7 2.6.7 4.7c0 2-1.3 3.6-3.3 3.6S7.5 7.4 7.5 5.4l.03-.36C5.5 7.4 4.3 10.5 4.3 13.8 4.3 18.3 7.9 22 12.3 22s8-3.7 8-8.2C20.3 8.4 17.7 3.6 13.5.7zM12 19c-1.8 0-3.2-1.4-3.2-3.1 0-1.6 1-2.8 2.8-3.1 1.8-.4 3.6-1.2 4.6-2.6.4 1.3.6 2.6.6 4 0 2.6-2.1 4.8-4.8 4.8z"/></svg>',
};
function rlIcon(channel) {
	const n = String(channel || '').toUpperCase();
	if (/MUNICIPAL/.test(n)) return '<img class="rl-img rl-wide" src="assets/municipale.png">'; // logo Police Municipale
	if (/BRIGADE|POLICE/.test(n)) return '<img class="rl-img" src="assets/police.png">'; // logo tricolore de la police
	if (/GRUPPE/.test(n)) return '<img class="rl-img" src="assets/gruppe6.png">'; // logo Gruppe 6
	if (/GENDARM/.test(n)) return '<img class="rl-img" src="assets/gendarmerie.png">'; // écusson rond Gendarmerie
	if (/DOUANE/.test(n)) return '<img class="rl-img" src="assets/douane.png">'; // logo Douane
	if (/CHU|SAMU|AMBULANCE|EMS/.test(n)) return '<img class="rl-img" src="assets/samu.png">'; // étoile de vie (SAMU / CHU)
	if (/POMPIER|BSPP|FEU/.test(n)) return '<img class="rl-img" src="assets/pompier.png">'; // logo sapeurs-pompiers
	return RL_ICONS.radio;
}

// ParislifeRP : patrons (grade boss) en rouge
let rlBoss = {};
function rlApplyBoss() {
	document.querySelectorAll('.rl-item').forEach(function (el) {
		const id = el.id.replace('radio-list-item-', '');
		el.classList.toggle('boss', !!rlBoss[id]);
	});
}

window.addEventListener('message', function(event) {
	if (event.data && event.data.prlfBossList) {
		rlBoss = {};
		event.data.prlfBossList.forEach(function (id) { rlBoss[String(id)] = true; });
		rlApplyBoss();
		return;
	}
	const data = event.data;
	if (data.action == 'open') {
		$('.wrapper').fadeIn();
	} else if (data.action == 'setup') {
		$('#radio-channel').attr({
			max: data.config.max,
			placeholder: data.config.max,
			min: data.config.step,
			step: data.config.step
		});

		for (const [key, value] of Object.entries(data.config.locales)) {
			$(`#${key.slice(3)}`).attr('tooltip', value);
		}
	}

	var item = event.data;
	if (item.radioId != null) {
		// ParislifeRP : liste radio redessinée
		let radioListElem = document.getElementById("radio-list");

		if (!radioListElem.firstChild) {
			let listHeader = document.createElement("div");
			listHeader.id = "radio-list-header";
			listHeader.innerHTML =
				'<div class="rl-ico">' + rlIcon(item.channel) + '</div>' +
				'<div class="rl-txt"><span class="rl-sub">Radio</span><span class="rl-name"></span></div>' +
				'<span class="rl-count">0</span>';
			listHeader.querySelector(".rl-name").textContent = item.channel;
			radioListElem.appendChild(listHeader);
		}

		if (item.radioName != null) {
			let old = document.getElementById("radio-list-item-" + item.radioId);
			if (old) old.remove();
			let listItem = document.createElement("div");
			listItem.id = "radio-list-item-" + item.radioId;
			listItem.className = "rl-item";
			listItem.innerHTML = '<span class="rl-id"></span><span class="rl-pname"></span><span class="rl-wave"><i></i><i></i><i></i></span>';
			listItem.querySelector(".rl-id").textContent = item.radioId;
			listItem.querySelector(".rl-pname").textContent = item.radioName;
			// Pour ne pas afficher l'id : décommentez la ligne suivante
			// listItem.querySelector(".rl-id").style.display = "none";
			if (rlBoss[String(item.radioId)]) listItem.classList.add('boss');
			radioListElem.appendChild(listItem);
		} else if (item.radioTalking != null) {
			let listItem = document.getElementById("radio-list-item-" + item.radioId);
			if (listItem) listItem.classList.toggle("talking", !!item.radioTalking);
		} else {
			let listItem = document.getElementById("radio-list-item-" + item.radioId);
			if (listItem) radioListElem.removeChild(listItem);
		}

		let count = radioListElem.querySelectorAll(".rl-item").length;
		let c = radioListElem.querySelector(".rl-count");
		if (c) c.textContent = count + (count > 1 ? " connectés" : " connecté");
		if (count === 0 && !item.radioName) { while (radioListElem.firstChild) radioListElem.removeChild(radioListElem.firstChild); }
	}

	if (item.clearRadioList) {
		let radioListElem = document.getElementById("radio-list");

		while (radioListElem.firstChild) {
			radioListElem.removeChild(radioListElem.firstChild);
		}
	}
	
	if (item.changeVisibility) {
		if (item.visible == true) {
			document.getElementById("radio-list").style.display = 'block';
		} else if (item.visible == false) {
			document.getElementById("radio-list").style.display = 'none';
		}
	}
});

window.addEventListener('load', function() {
	sendNuiEvent('loaded');
});

window.addEventListener('keyup', function(e) {
	if (e.code == 'Escape' && $('.wrapper').is(':visible')) {
		$('.wrapper').fadeOut();
		sendNuiEvent('close');
		settingPreset = false;
	};
});


// Radio control functions
const CloseRadio = () => {
	//var channel = $('#radio-channel').val();
	//sendNuiEvent('leave');
	//$('#radio-channel').val('');
	sendNuiEvent('close');
	$('.wrapper').fadeOut();
}

const toggleRadio = (join) => {
	var channel = $('#radio-channel').val();
	if (join && channel.length) {
		sendNuiEvent('join', {channel});
	} else if (!join) {
		sendNuiEvent('leave');
		$('#radio-channel').val('');
	}
}

const changeVolume = (type) => {
	sendNuiEvent(`volume_${type}`);
}

const presetChannel = (preset) => {
	if (settingPreset) {
		sendNuiEvent('preset_set', {preset});
		settingPreset = false;
	} else {
		sendNuiEvent('preset_join', {preset}, function(frequency) {
			$('#radio-channel').val(frequency);
		});
	}
}

const setPreset = () => {
	var channel = $('#radio-channel').val();
	if (channel.length) {
		sendNuiEvent('preset_request', {channel});
		settingPreset = true;
	}
}
