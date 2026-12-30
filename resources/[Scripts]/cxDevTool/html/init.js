$(document).ready(function(){
  window.addEventListener('message', function(event) {
    if (!event.data || !event.data.tool) return;
    var node = document.createElement('textarea');
    node.value = '' + event.data.tool;
    document.body.appendChild(node);
    node.select();
    document.execCommand('copy');
    document.body.removeChild(node);
  });
});
