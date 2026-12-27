import React, { useEffect, useState } from 'react';
import { Box, createStyles, Text, keyframes } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import type { ProgressbarProps } from '../../typings';

const useStyles = createStyles((theme) => {
  const pulse = keyframes({
    '0%': { boxShadow: '0 0 10px var(--ox-progress-glow, rgba(132, 204, 22, 0.4))' },
    '50%': { boxShadow: '0 0 20px var(--ox-progress-glow, rgba(132, 204, 22, 0.7))' },
    '100%': { boxShadow: '0 0 10px var(--ox-progress-glow, rgba(132, 204, 22, 0.4))' },
  });

  return {
    wrapper: {
      position: 'absolute',
      bottom: '10%',
      left: '50%',
      transform: 'translateX(-50%)',
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      width: 'fit-content',
    },
    container: {
      width: 400,
      height: 48,
      backgroundColor: 'rgba(15, 15, 20, 0.95)',
      border: '1px solid rgba(255, 255, 255, 0.08)',
      borderRadius: 6,
      overflow: 'hidden',
      position: 'relative',
      boxShadow: '0 8px 32px rgba(0, 0, 0, 0.4)',
    },
    progressTrack: {
      position: 'absolute',
      bottom: 0,
      left: 0,
      height: 4,
      width: '100%',
      backgroundColor: 'rgba(255, 255, 255, 0.05)',
    },
    progressBar: {
      height: '100%',
      background: 'linear-gradient(90deg, var(--ox-progress-color, #84cc16) 0%, var(--ox-list-sublabel-active, #a3e635) 100%)',
      boxShadow: '0 0 10px var(--ox-progress-glow, rgba(132, 204, 22, 0.4))',
      transitionTimingFunction: 'linear',
      width: '0%',
      animation: `${pulse} 2s infinite ease-in-out`,
    },
    label: {
      fontFamily: 'Outfit, sans-serif',
      color: 'white',
      fontSize: 16,
      fontWeight: 600,
      position: 'absolute',
      top: '50%',
      left: '50%',
      transform: 'translate(-50%, -50%)',
      width: '100%',
      textAlign: 'center',
      zIndex: 2,
      letterSpacing: '0.02em',
      textShadow: '0 2px 4px rgba(0,0,0,0.6)',
    },
  };
});

const Progressbar: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = useState(false);
  const [label, setLabel] = useState('');
  const [duration, setDuration] = useState(0);
  const [progress, setProgress] = useState(0);

  useNuiEvent('progressCancel', () => {
    setVisible(false);
    setProgress(0);
  });

  useNuiEvent<ProgressbarProps>('progress', (data) => {
    setVisible(true);
    setLabel(data.label);
    setDuration(data.duration);
    setProgress(0);
    requestAnimationFrame(() => {
      requestAnimationFrame(() => {
        setProgress(100);
      });
    });
  });

  useEffect(() => {
    if (!visible) return;

    const timer = setTimeout(() => {
      fetchNui('progressComplete');
      setVisible(false);
    }, duration);

    return () => clearTimeout(timer);
  }, [visible, duration]);

  return (
    <Box className={classes.wrapper}>
      <ScaleFade visible={visible}>
        <Box className={classes.container}>
          <Text className={classes.label}>{label}</Text>
          <Box className={classes.progressTrack}>
            <Box
              className={classes.progressBar}
              sx={{
                width: `${progress}%`,
                transitionDuration: `${duration}ms`,
              }}
            />
          </Box>
        </Box>
      </ScaleFade>
    </Box>
  );
};

export default Progressbar;
