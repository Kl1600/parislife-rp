
export default function parseMarkdown(text: string): string {
    let html = text
        .replace(/^### (.*$)/gim, '<h3>$1</h3>')
        .replace(/^## (.*$)/gim, '<h2>$1</h2>')
        .replace(/^# (.*$)/gim, '<h1>$1</h1>')
        .replace(/\*\*(.*)\*\*/gim, '<b>$1</b>')
        .replace(/\*(.*)\*/gim, '<i>$1</i>')
        .replace(/__(.*)__/gim, '<u>$1</u>')
        .replace(/~~(.*)~~/gim, '<del>$1</del>')
        .replace(/`(.*)`/gim, '<code>$1</code>')
        .replace(/!\[(.*?)\]\((.*?)\)/gim, '<img src="$2" alt="$1" style="max-width:100%"/>')
        .replace(/\[(.*?)\]\((.*?)\)/gim, '<a href="$2" target="_blank">$1</a>')
        .replace(/\n$/gim, '<br />');

    html = html.replace(/^\> (.*$)/gim, '<blockquote>$1</blockquote>');

    html = html.replace(/^\s*-\s+(.*)$/gim, '<li>$1</li>');
    html = html.replace(/(<li>.*<\/li>)/gim, '<ul>$1</ul>');

    html = html.replace(/<\/ul>\s*<ul>/gim, '');

    html = html.replace(/\n/gim, '<br />');

    html = html.replace(/<ul><br \/>/gim, '<ul>');
    html = html.replace(/<\/li><br \/>/gim, '</li>');
    html = html.replace(/<\/blockquote><br \/>/gim, '</blockquote>');

    return html;
}
