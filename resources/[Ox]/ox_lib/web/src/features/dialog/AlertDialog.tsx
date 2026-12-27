import parseMarkdown from '../../utils/parseMarkdown';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import type { AlertProps } from '../../typings';
import { useEffect, useRef, useState } from 'react';
import React from 'react';

let currentTypeInterval: any = null;

// Coerce any incoming value into a safe string for markdown parsing / replace()
const toStr = (v: any) => (v == null ? '' : String(v));

function typeText(element: HTMLElement, text: string, speed: number = 30) {
  if (currentTypeInterval) {
    clearTimeout(currentTypeInterval);
    currentTypeInterval = null;
  }

  element.innerHTML = '';
  element.classList.add('typing-alert');

  // Parse markdown first, then do our custom BR token replacement
  const processedText = parseMarkdown(toStr(text)).replace(/  \n /g, '[[BR]]');
  const characters = processedText.split('');

  let i = 0;
  function type() {
    if (i < characters.length) {
      if (processedText.substring(i, i + 6) === '[[BR]]') {
        element.innerHTML += '<br />';
        i += 6;
      } else {
        element.innerHTML += characters[i];
        i++;
      }
      currentTypeInterval = setTimeout(type, speed);
    } else {
      element.classList.remove('typing-alert');
    }
  }

  type();
}

const sizeMap: Record<string, number> = {
  xs: 320,
  sm: 380,
  md: 445,
  lg: 600,
  xl: 800,
};

const AlertDialog: React.FC = () => {
  const descriptionRef = useRef<HTMLParagraphElement>(null);
  const [opened, setOpened] = useState(false);

  const [dialogData, setDialogData] = useState<AlertProps>({
    header: '',
    content: '',
  });

  const closeAlert = (button?: string) => {
    const container = document.querySelector('.container-alert') as HTMLDivElement;
    if (container === null) return;

    container.style.animation = 'flyOut-alert 250ms forwards';
    setTimeout(() => setOpened(false), 250);

    if (button) fetchNui('closeAlert', button);
  };

  useNuiEvent('sendAlert', (data: AlertProps) => {
    setDialogData({
      ...data,
      header: toStr((data as any)?.header),
      content: toStr((data as any)?.content),
    });
    setOpened(true);
  });

  useNuiEvent('closeAlertDialog', () => closeAlert());

  useEffect(() => {
    if (descriptionRef.current && dialogData.typing) {
      typeText(descriptionRef.current, toStr(dialogData.content));
    }
  }, [opened, dialogData]);

  const width = sizeMap[dialogData.size || 'md'] ?? sizeMap.md;

  return opened ? (
    <div
      className="container-alert holographic-card"
      style={{
        width: width,
      }}
    >
      <div className="input-corners">
        <div className="corner corner-tl" />
        <div className="corner corner-tr" />
        <div className="corner corner-bl" />
        <div className="corner corner-br" />
      </div>

      <div className="wrapper-alert">
        <p
          className="title"
          dangerouslySetInnerHTML={{ __html: parseMarkdown(toStr(dialogData.header)) }}
        />

        <div className="notification-body">
          <div
            className="description"
            ref={dialogData.typing ? descriptionRef : null}
            dangerouslySetInnerHTML={
              dialogData.typing ? undefined : { __html: parseMarkdown(toStr(dialogData.content)) }
            }
          />
        </div>

        <div className="buttons-alert">
          {dialogData.cancel !== false && (
            <button onClick={() => closeAlert('cancel')} className="cancel">
              {dialogData?.labels?.cancel || 'Cancel'}
            </button>
          )}

          <button onClick={() => closeAlert('confirm')} className="confirm">
            {dialogData?.labels?.confirm || 'Confirm'}
          </button>
        </div>
      </div>
    </div>
  ) : (
    <></>
  );
};

export default AlertDialog;
