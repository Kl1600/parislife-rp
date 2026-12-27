import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import './index.css';
import App from './App';
import { fas } from '@fortawesome/free-solid-svg-icons';
import { far } from '@fortawesome/free-regular-svg-icons';
import { fab } from '@fortawesome/free-brands-svg-icons';
import { library } from '@fortawesome/fontawesome-svg-core';
import { isEnvBrowser } from './utils/misc';
import LocaleProvider from './providers/LocaleProvider';
import ConfigProvider from './providers/ConfigProvider';
import ErrorBoundary from './providers/errorBoundary';

library.add(fas, far, fab);

if (isEnvBrowser()) {
  const root = document.getElementById('root');
  root!.style.setProperty('background-image', 'url("https://i.imgur.com/3pzRj9n.png")', 'important');
  root!.style.setProperty('background-size', 'cover', 'important');
  root!.style.setProperty('background-repeat', 'no-repeat', 'important');
  root!.style.setProperty('background-position', 'center', 'important');
}

const root = document.getElementById('root');

document.documentElement.style.backgroundColor = 'transparent';
document.body.style.backgroundColor = 'transparent';
if (root) root.style.backgroundColor = 'transparent';

createRoot(root!).render(
  <StrictMode>
    <LocaleProvider>
      <ConfigProvider>
        <ErrorBoundary>
          <App />
        </ErrorBoundary>
      </ConfigProvider>
    </LocaleProvider>
  </StrictMode>
);
