import React, { useEffect } from 'react';
import Notifications from './features/notifications/NotificationWrapper';
import CircleProgressbar from './features/progress/CircleProgressbar';
import Progressbar from './features/progress/Progressbar';
import TextUI from './features/textui/TextUI';
import InputDialog from './features/dialog/InputDialog';
import ContextMenu from './features/menu/context/ContextMenu';
import { useNuiEvent } from './hooks/useNuiEvent';
import { setClipboard } from './utils/setClipboard';
import { fetchNui } from './utils/fetchNui';
import AlertDialog from './features/dialog/AlertDialog';
import ListMenu from './features/menu/list';
import Dev from './features/dev';
import { isEnvBrowser } from './utils/misc';
import SkillCheck from './features/skillcheck';
import RadialMenu from './features/menu/radial';
import Taskbar from './features/taskbar/Taskbar';
import Timer from './features/timer/Timer';
import Paper from './features/paper/Paper';
import { theme } from './theme';
import { MantineProvider } from '@mantine/core';
import { useConfig } from './providers/ConfigProvider';

const App: React.FC = () => {
  const { config } = useConfig();

  useNuiEvent('setClipboard', (data: string) => {
    setClipboard(data);
  });

  fetchNui('init');

  useEffect(() => {
    document.documentElement.style.backgroundColor = 'transparent';
    document.body.style.backgroundColor = 'transparent';
    document.getElementById('root')!.style.backgroundColor = 'transparent';
  }, []);

  return (
    <div style={{ width: '100%', height: '100%', backgroundColor: 'transparent' }}>
      <MantineProvider theme={{ ...theme, ...config }}>
        <Progressbar />
        <CircleProgressbar />
        <Notifications />
        <TextUI />
        <InputDialog />
        <AlertDialog />
        <ContextMenu />
        <ListMenu />
        <Timer />
        <Paper />
        <RadialMenu />
        <Taskbar />
        <SkillCheck />
        {isEnvBrowser() && <Dev />}
        {/* Dev component disabled mostly to prevent dev background leaks */}
      </MantineProvider>
    </div>
  );
};

export default App;
