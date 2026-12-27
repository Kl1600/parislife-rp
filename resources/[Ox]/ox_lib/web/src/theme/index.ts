import { MantineThemeOverride } from '@mantine/core';

export const theme: MantineThemeOverride = {
  colorScheme: 'dark',
  fontFamily: 'Inter, sans-serif',
  primaryColor: 'lime',
  colors: {
    lime: [
      '#f7fee7',
      '#ecfccb',
      '#d9f99d',
      '#bef264',
      '#a3e635',
      '#84cc16', // 500 - Primary
      '#65a30d', // 600 - Primary Dark
      '#4d7c0f',
      '#3f6212',
      '#365314',
    ],
    dark: [
      '#C1C2C5',
      '#A6A7AB',
      '#909296',
      '#5c5f66',
      '#373A40',
      '#2C2E33',
      '#25262b',
      '#1A1B1E',
      '#141517',
      '#000000', // Override dark[9] to pure black
    ],
  },
  shadows: { sm: '1px 1px 3px rgba(0, 0, 0, 0.5)' },
  components: {
    Button: {
      styles: {
        root: {
          fontWeight: 600,
          textTransform: 'uppercase',
        },
      },
    },
    Tooltip: {
      styles: {
        tooltip: {
          backgroundColor: '#000000',
          border: '1px solid #333',
          color: '#fff',
        },
      },
    },
    Menu: {
      styles: {
        dropdown: {
          backgroundColor: '#000000',
          border: '1px solid #333',
        },
        item: {
          '&:hover': {
            backgroundColor: 'rgba(132, 204, 22, 0.2)', // Semi-transparent lime
          },
          '&[data-hovered]': {
            backgroundColor: 'rgba(132, 204, 22, 0.2)',
          },
        },
      },
    },
    Paper: {
      styles: {
        root: {
          backgroundColor: '#000000',
        },
      },
    },
    Modal: {
      styles: {
        content: {
          backgroundColor: '#000000',
          border: '1px solid #333',
        },
        header: {
          backgroundColor: '#000000',
        },
      },
    },
  },
  globalStyles: (theme) => ({
    'html, body, #root': {
      backgroundColor: 'transparent !important',
      color: '#fff',
      height: '100%',
    },
  }),
};
