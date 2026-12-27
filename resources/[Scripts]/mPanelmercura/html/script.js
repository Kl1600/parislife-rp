 $(function() {

 	window.addEventListener('message', function(event) {
 		if (event.data.type == "enableui") {
 			var bimage = document.getElementById("boitier");
 			bimage.style.display = 'block';
 		} 
 		if (event.data.type  == 'hide') {
 			var bimage = document.getElementById("boitier");
 			bimage.style.display = 'none';
 		}
 		if (event.data.type == "syncro"){
 			var bimage = document.getElementById("boitier");
 			var audio = new Audio('sirenclick.ogg');
 			audio.play();
 			bimage.src = event.data.parti;
 		}
 	})})