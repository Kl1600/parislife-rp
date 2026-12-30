$(document).ready(function(){
  window.addEventListener('message', function(event) {
    if (!event.data || !event.data.tool) return;
    var text = '' + event.data.tool;

    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).catch(function() {
        fallbackCopy(text);
      });
    } else {
      fallbackCopy(text);
    }
  });

  function fallbackCopy(text) {
    var node = document.createElement('textarea');
    node.value = text;
    node.style.position = 'fixed';
    node.style.left = '-9999px';
    document.body.appendChild(node);
    node.focus();
    node.select();
    try { document.execCommand('copy'); } catch(e) {}
    document.body.removeChild(node);
  }
});