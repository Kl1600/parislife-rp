var fireworksresourcename = "rtx_fireworks";

var soundhandler = {}

function closeMain() {
	$("body").css("display", "none");
}

function openMain() {
	$("body").css("display", "block");
}

window.addEventListener('message', function (event) {

	var item = event.data;
	
	if (item.message == "fireworksprogressbarshow") {
		document.getElementsByClassName("fireworksprogressbartext")[0].innerHTML = item.fireworksprogressbartext;
		$('.fireworksprogressbarmaincontainerdata').css("width", "0%")	
		$("#fireworkthrowshow").hide();
		$("#fireworksprogressbarshow").show();	
		openMain();
	}	

	if (item.message == "fireworkthrowshow") {
		$("#fireworksprogressbarshow").hide();	
		$("#fireworkthrowshow").show();	
		openMain();
	}			
		
	if (item.message == "updatefireworksprogressbar") {
		$('.fireworksprogressbarmaincontainerdata').css("width", item.progressbardata+"%")
	}	

	if (item.message == "playsound") {
		if (soundhandler[item.soundid] == undefined) {
			soundhandler[item.soundid] = new Howl({
			  src: item.soundsrc,
			  volume: 0.0,
			  loop: false,
			  html5: true,
			  onplay: function(){
				$.post('http://'+fireworksresourcename+'/soundstarted', JSON.stringify({
					soundid: item.soundid
				}));  
			  },				  
			  onend: function() {
				$.post('http://'+fireworksresourcename+'/soundend', JSON.stringify({
					soundid: item.soundid
				}));
			  }
			});	
			soundhandler[item.soundid].play();
		}	
	}	
	
	if (item.message == "updatesoundvolume") {
		if (soundhandler[item.soundid] == undefined) {
		} else {
			soundhandler[item.soundid].volume(item.soundvolume);
		}
	}			
	
	if (item.message == "hide") {
		closeMain();
	}
	
	if (item.message == "updateinterfacedata") {
		fireworksresourcename = item.fireworksresourcenamedata;
		let root = document.documentElement;
		root.style.setProperty('--color', item.interfacecolordata);	
	}	
});