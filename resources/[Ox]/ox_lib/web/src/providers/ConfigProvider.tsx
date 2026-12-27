import { Context, createContext, useContext, useEffect, useState } from 'react';
import { MantineColor } from '@mantine/core';
import { fetchNui } from '../utils/fetchNui';

interface Colors {
  primary: string;
  progress: {
    color: string;
    glow: string;
  };
  textUI: {
    border: string;
  };
  notifications: {
    success: {
      border: string;
      title: string;
      corners: string;
      background: string;
    };
    error: {
      border: string;
      title: string;
      corners: string;
      background: string;
    };
    warning: {
      border: string;
      title: string;
      corners: string;
      background: string;
    };
    inform: {
      border: string;
      title: string;
      corners: string;
      background: string;
    };
  };
  input: {
    focusBorder: string;
    focusGlow: string;
    focusBackground: string;
    activeLabel: string;
    confirmButton: string;
    confirmButtonHover: string;
    cancelButton: string;
    cancelButtonHover: string;
  };
  list: {
    activeBorder: string;
    activeBackground: string;
    activeHoverBackground: string;
    iconHoverBackground: string;
    iconHoverColor: string;
    subLabelActive: string;
    checkboxStroke: string;
    checkboxFill: string;
  };
  radial: {
    activeSegment: string;
    indicator: string;
  };
  skillCheck: {
    success: string;
    fail?: string;
  };
}

interface Config {
  primaryColor: MantineColor;
  primaryShade: 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9;
  uiColors?: Colors;
}

interface ConfigCtxValue {
  config: Config;
  setConfig: (config: Config) => void;
}

const ConfigCtx = createContext<{ config: Config; setConfig: (config: Config) => void } | null>(null);

const ConfigProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [config, setConfig] = useState<Config>({
    primaryColor: 'lime',
    primaryShade: 6,
  });

  useEffect(() => {
    fetchNui<Config>('getConfig').then((data) => {
      setConfig(data);
      if (data.uiColors) {
        const root = document.documentElement;
        root.style.setProperty('--ox-primary', data.uiColors.primary);

        // Progress
        if (data.uiColors.progress) {
          root.style.setProperty('--ox-progress-color', data.uiColors.progress.color);
          root.style.setProperty('--ox-progress-glow', data.uiColors.progress.glow);
        }

        // TextUI
        if (data.uiColors.textUI) {
          root.style.setProperty('--ox-textui-border', data.uiColors.textUI.border);
        }

        // Notifications
        if (data.uiColors.notifications) {
          if (data.uiColors.notifications.success) {
            root.style.setProperty('--ox-notify-success-bg', data.uiColors.notifications.success.background);
            root.style.setProperty('--ox-notify-success-border', data.uiColors.notifications.success.border);
            root.style.setProperty('--ox-notify-success-title', data.uiColors.notifications.success.title);
            root.style.setProperty('--ox-notify-success-corners', data.uiColors.notifications.success.corners);
          }
          if (data.uiColors.notifications.error) {
            root.style.setProperty('--ox-notify-error-bg', data.uiColors.notifications.error.background);
            root.style.setProperty('--ox-notify-error-border', data.uiColors.notifications.error.border);
            root.style.setProperty('--ox-notify-error-title', data.uiColors.notifications.error.title);
            root.style.setProperty('--ox-notify-error-corners', data.uiColors.notifications.error.corners);
          }
          if (data.uiColors.notifications.warning) {
            root.style.setProperty('--ox-notify-warning-bg', data.uiColors.notifications.warning.background);
            root.style.setProperty('--ox-notify-warning-border', data.uiColors.notifications.warning.border);
            root.style.setProperty('--ox-notify-warning-title', data.uiColors.notifications.warning.title);
            root.style.setProperty('--ox-notify-warning-corners', data.uiColors.notifications.warning.corners);
          }
          if (data.uiColors.notifications.inform) {
            root.style.setProperty('--ox-notify-inform-bg', data.uiColors.notifications.inform.background);
            root.style.setProperty('--ox-notify-inform-border', data.uiColors.notifications.inform.border);
            root.style.setProperty('--ox-notify-inform-title', data.uiColors.notifications.inform.title);
            root.style.setProperty('--ox-notify-inform-corners', data.uiColors.notifications.inform.corners);
          }
        }

        // Input
        if (data.uiColors.input) {
          root.style.setProperty('--ox-input-focus', data.uiColors.input.focusBorder);
          root.style.setProperty('--ox-input-focus-glow', data.uiColors.input.focusGlow);
          root.style.setProperty('--ox-input-focus-bg', data.uiColors.input.focusBackground);
          root.style.setProperty('--ox-input-active-label', data.uiColors.input.activeLabel);
          root.style.setProperty('--ox-button-confirm', data.uiColors.input.confirmButton);
          root.style.setProperty('--ox-button-confirm-hover', data.uiColors.input.confirmButtonHover);
          root.style.setProperty('--ox-button-cancel', data.uiColors.input.cancelButton);
          root.style.setProperty('--ox-button-cancel-hover', data.uiColors.input.cancelButtonHover);
        }

        // List Menu
        if (data.uiColors.list) {
          root.style.setProperty('--ox-list-active-border', data.uiColors.list.activeBorder);
          root.style.setProperty('--ox-list-active-bg', data.uiColors.list.activeBackground);
          root.style.setProperty('--ox-list-active-hover-bg', data.uiColors.list.activeHoverBackground);
          root.style.setProperty('--ox-list-icon-hover-bg', data.uiColors.list.iconHoverBackground);
          root.style.setProperty('--ox-list-icon-hover-color', data.uiColors.list.iconHoverColor);
          root.style.setProperty('--ox-list-sublabel-active', data.uiColors.list.subLabelActive);
          root.style.setProperty('--ox-list-checkbox-stroke', data.uiColors.list.checkboxStroke);
          root.style.setProperty('--ox-list-checkbox-fill', data.uiColors.list.checkboxFill);
        }

        // Radial
        if (data.uiColors.radial) {
          root.style.setProperty('--ox-radial-active', data.uiColors.radial.activeSegment);
        }

        // SkillCheck
        if (data.uiColors.skillCheck) {
          root.style.setProperty('--ox-skill-success', data.uiColors.skillCheck.success);
        }
      }
    });
  }, []);

  return <ConfigCtx.Provider value={{ config, setConfig }}>{children}</ConfigCtx.Provider>;
};

export default ConfigProvider;

export const useConfig = () => useContext<ConfigCtxValue>(ConfigCtx as Context<ConfigCtxValue>);
