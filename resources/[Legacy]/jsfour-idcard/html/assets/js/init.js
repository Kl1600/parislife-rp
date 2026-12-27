$(document).ready(function(){
  // LUA listener
  window.addEventListener('message', function( event ) {
    if (event.data.action == 'open') {
      var type        = event.data.type;
      var userData    = event.data.array['user'][0];
      var licenseData = event.data.array['licenses'];
      var sex         = userData.sex;
      var fecha       = userData.dateofbirth;
      var trabajo     = userData.job;
      var mes         = fecha.substr(3,2);
      var dia         = fecha.substr(0,2);
      var año         = fecha.substr(6,9);
      var mes2;
      var trabajo2;


      if ( mes == '01') {
        mes2 = 'JAN'; //bike
      } else if ( mes == '02' ) {
        mes2 = 'FEV';
      } else if ( mes == '03' ) {
        mes2 = 'MAR'; //car
      } else if ( mes == '04' ) {
        mes2 = 'AVR'; //car
      } else if ( mes == '05' ) {
        mes2 = 'MAI'; //car
      } else if ( mes == '06' ) {
        mes2 = 'JUIN'; //car
      } else if ( mes == '07' ) {
        mes2 = 'JUIL'; //car
      } else if ( mes == '08' ) {
        mes2 = 'AOÛT'; //car
      } else if ( mes == '09' ) {
        mes2 = 'SEP'; //car
      } else if ( mes == '10' ) {
        mes2 = 'OCT'; //car
      } else if ( mes == '11' ) {
        mes2 = 'NOV'; //car
      } else if ( mes == '12' ) {
        mes2 = 'DEC'; //car
      }

      if ( trabajo == 'unemployed') {
        trabajo2 = 'CHÔMAGE'; //bike
      } else if ( trabajo == 'police' ) {
        trabajo2 = 'POLICE';
      } else if ( trabajo == 'gendarmerie' ) {
        trabajo2 = 'GENDARMERIE';
      }else if ( trabajo == 'ambulance' ) {
        trabajo2 = 'SAPEURS POMPIERS';
      }else if ( trabajo == 'fisherman' ) {
        trabajo2 = 'PÊCHEUR';
      }else if ( trabajo == 'fueler' ) {
        trabajo2 = 'RAFFINEUR';
      }else if ( trabajo == 'lumberjack' ) {
        trabajo2 = 'BÛCHERON';
      }else if ( trabajo == 'miner' ) {
        trabajo2 = 'MINEUR';
      }else if ( trabajo == 'slaughterer' ) {
        trabajo2 = 'ABATTEUR';
      }else if ( trabajo == 'tailor' ) {
        trabajo2 = 'COUTURIER';
      }else if ( trabajo == 'reporter' ) {
        trabajo2 = 'JOURNALISTE';
      }else if ( trabajo == 'taxi' ) {
        trabajo2 = 'TAXI';
      }else if ( trabajo == 'cardealer' ) {
        trabajo2 = 'CONCESSIONNAIRE';
      }else if ( trabajo == 'vigne' ) {
        trabajo2 = 'VIGNERON';
      }
      //ADD JOBS HERE 

      if(type == null) {

        $('#name2').text('');
        $('#surname2').text('');
        $('#dob2').text('');
        $('#height').text('');
        $('#signature2').text('');
        $('#sex2').text('');
        $('#id-card').hide();
        $('#licenses').html('');
  

        $('#ocupation').hide();

        $('img').show();
        $('#name').css('color', '#282828');
        $('#surname').css('color', '#282828');

       // $('#name2').css('color', '#282828');
       // $('#surname2').css('color', '#282828');


        if ( sex.toLowerCase() == 'm' ) {
          $('img').attr('src', 'assets/images/male.png');
          //$('img').attr('src', link);
          $('#sex').text('M'); // male
        } else {
          $('img').attr('src', 'assets/images/female.png');
         // $('img').attr('src', link);
          $('#sex').text('F'); //female
        }

       // $('#name2').text(userData.firstname);
       // $('#surname2').text(userData.lastname);

        $('#name').text(userData.firstname);
        $('#surname').text(userData.lastname);

        
        //$('#dob').text(userData.dateofbirth);
        $('#dob').text(dia + '\xa0' + mes2 + '\xa0' + año);
        //$('#height').text(userData.height);
        $('#ocupation').text(trabajo2);
        $('#signature').text(userData.lastname); //$('#signature').text(userData.firstname + ' ' + userData.lastname)
        
        $('#id-card').css('background', 'url(assets/images/idcard.png)');
        

      }

      else if ( type == 'driver') {
        $('#name').text('');
        $('#name2').text('');
        $('#surname').text('');
        $('#surname2').text('');
        $('#dob').text('');
        $('#height').text('');
        $('#signature').text('');
        $('#sex').text('');
        $('#id-card').hide();
        $('#licenses').html('');
  
        $('img').show();
       // $('#name').css('color', '#282828');
       // $('#surname').css('color', '#282828');

        $('#name2').css('color', '#282828');
        $('#surname2').css('color', '#282828');


        if ( sex.toLowerCase() == 'm' ) {
          $('img').attr('src', 'assets/images/male.png');
          //$('img').attr('src', link);
          $('#sex2').text('M'); // male
        } else {
          $('img').attr('src', 'assets/images/female.png');
         // $('img').attr('src', link);
          $('#sex2').text('F'); //female
        }

        $('#name2').text(userData.firstname);
        $('#surname2').text(userData.lastname);

       // $('#name').text(userData.firstname);
       // $('#surname').text(userData.lastname);

        
        //$('#dob').text(userData.dateofbirth);
        $('#dob2').text(dia + '\xa0' + mes2 + '\xa0' + año);
        //$('#height').text(userData.height);
        $('#ocupation').text(trabajo2);
        $('#signature2').text(userData.lastname); //$('#signature').text(userData.firstname + ' ' + userData.lastname);

        $('#ocupation').show();
        $('#id-card').css('background', 'url(assets/images/idcard.png)');


        if ( type == 'driver' ) {
          if ( licenseData != null ) {
            Object.keys(licenseData).forEach(function(key) {
              var type = licenseData[key].type;

              if ( type == 'drive_bike') {
                type = 'Moto'; //bike
              } else if ( type == 'drive_truck' ) {
                type = 'Poid lourd'; //truck
              } else if ( type == 'drive' ) {
                type = 'Voiture'; //car
              }

              if ( type == 'Moto' || type == 'Poid lourd' || type == 'Voiture' ) { // if ( type == 'bike' || type == 'truck' || type == 'car' ) {
                $('#licenses').append('<p>'+ type +'</p>');
                //$('p').css('font-size', '14px'); //BORRAR SI ARRUINA EL NAME
              }
            });
          }
          $('#ocupation').hide();
          $('#id-card').css('background', 'url(assets/images/license.png)');
        } 
      } else if ( type == 'weapon' ) {
        //$('img').hide();
        //$('#name').css('color', '#d9d9d9');
        //
        $('#ocupation').hide();
        if ( sex.toLowerCase() == 'm' ) {
          $('img').attr('src', 'assets/images/male.png');
          $('#sex').text('M'); // male
        } else {
          $('img').attr('src', 'assets/images/female.png');
          $('#sex').text('F'); //female
        }
        //
        $('#name').text(userData.firstname);
        $('#surname').text(userData.lastname);
        //$('#dob').text(userData.dateofbirth);
        $('#dob').text(dia + '\xa0' + mes2 + '\xa0' + año);
        $('#signature').text(userData.lastname); //$('#signature').text(userData.firstname + ' ' + userData.lastname);

        $('#id-card').css('background', 'url(assets/images/firearm.png)');
      }

      $('#id-card').show();
    } else if (event.data.action == 'close') {
      $('#name').text('');
      $('#name2').text('');
      $('#surname').text('');
      $('#surname2').text('');
      $('#dob').text('');
      $('#height').text('');
      $('#signature').text('');
      $('#sex').text('');
      $('#id-card').hide();
      $('#licenses').html('');
    }
  });
});
