import { useRef, useState } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import Indicator from './indicator';
import { fetchNui } from '../../utils/fetchNui';
import { Box, createStyles, Text, keyframes } from '@mantine/core';
import type { GameDifficulty, SkillCheckProps } from '../../typings';

const difficultyWidths = {
  easy: 25,
  medium: 15,
  hard: 10,
};

const getRandomPosition = (width: number) => {
  const min = 5;
  const max = 95 - width;
  return Math.floor(Math.random() * (max - min + 1)) + min;
};

const scanline = keyframes({
  '0%': { backgroundPosition: '0 0' },
  '100%': { backgroundPosition: '0 20px' },
});

const pulse = keyframes({
  '0%, 100%': { opacity: 0.8, boxShadow: '0 0 15px var(--ox-progress-glow, rgba(132, 204, 22, 0.3))' },
  '50%': { opacity: 1, boxShadow: '0 0 25px var(--ox-progress-glow, rgba(132, 204, 22, 0.6))' },
});

const useStyles = createStyles((theme) => ({
  wrapper: {
    position: 'absolute',
    top: '60%',
    left: '50%',
    transform: 'translate(-50%, -50%)',
    width: '100%',
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    gap: 16,
  },
  scannerContainer: {
    width: 400,
    height: 36,
    position: 'relative',
    clipPath: 'polygon(10px 0, 100% 0, 100% calc(100% - 10px), calc(100% - 10px) 100%, 0 100%, 0 10px)',
    backgroundColor: 'rgba(10, 10, 12, 0.95)',
    border: '1px solid rgba(255, 255, 255, 0.1)',
    boxShadow: '0 10px 40px rgba(0,0,0,0.6)',
    display: 'flex',
    alignItems: 'center',
    overflow: 'hidden',
    '&::before': {
      content: '""',
      position: 'absolute',
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      backgroundImage: 'linear-gradient(rgba(18, 18, 20, 0) 50%, rgba(0, 0, 0, 0.25) 50%), linear-gradient(90deg, rgba(255,0,0,0.06), rgba(0,255,0,0.02), rgba(0,0,255,0.06))',
      backgroundSize: '100% 4px, 6px 100%',
      zIndex: 0,
      pointerEvents: 'none',
    }
  },
  trackBase: {
    position: 'absolute',
    top: 4,
    bottom: 4,
    left: 4,
    right: 4,
    clipPath: 'polygon(8px 0, 100% 0, 100% calc(100% - 8px), calc(100% - 8px) 100%, 0 100%, 0 8px)',
    backgroundColor: 'rgba(0, 0, 0, 0.4)',
    border: '1px solid rgba(255, 255, 255, 0.05)',
  },
  targetZone: {
    position: 'absolute',
    top: 0,
    bottom: 0,
    backgroundColor: 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.15))',
    borderLeft: '2px solid var(--ox-skill-success, #84cc16)',
    borderRight: '2px solid var(--ox-skill-success, #84cc16)',
    zIndex: 2,
    backgroundImage: 'repeating-linear-gradient(45deg, transparent, transparent 5px, var(--ox-list-active-bg, rgba(132, 204, 22, 0.1)) 5px, var(--ox-list-active-bg, rgba(132, 204, 22, 0.1)) 10px)',
    animation: `${pulse} 1.5s infinite ease-in-out`,
  },
  indicator: {
    position: 'absolute',
    top: -10,
    bottom: -10,
    width: 2,
    backgroundColor: '#ffffff',
    zIndex: 10,
    boxShadow: '0 0 4px #fff, 0 0 8px #fff, 0 0 15px var(--ox-skill-success, #84cc16)', // Glowing beam
    '&::after': {
      content: '""',
      position: 'absolute',
      top: '50%',
      left: '50%',
      transform: 'translate(-50%, -50%)',
      width: 4,
      height: '120%',
      background: 'linear-gradient(to bottom, transparent, var(--ox-skill-success, #84cc16), transparent)',
      opacity: 0.5,
    }
  },
  ticks: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    width: '100%',
    height: 6,
    display: 'flex',
    justifyContent: 'space-between',
    padding: '0 10px',
    zIndex: 1,
    opacity: 0.3,
  },
  tick: {
    width: 1,
    height: '100%',
    backgroundColor: 'white',
  },
  keyPrompt: {
    fontFamily: 'Oswald, sans-serif',
    fontSize: 16,
    fontWeight: 500,
    color: 'var(--ox-skill-success, #84cc16)',
    textTransform: 'uppercase',
    letterSpacing: '0.15em',
    textShadow: '0 0 10px var(--ox-progress-glow, rgba(132, 204, 22, 0.4))',
    backgroundColor: 'rgba(10, 10, 12, 0.8)',
    padding: '4px 12px',
    borderRadius: 2,
    border: '1px solid var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3))',
    boxShadow: '0 4px 12px rgba(0,0,0,0.4)',
    // Chamfer small
    clipPath: 'polygon(4px 0, 100% 0, 100% calc(100% - 4px), calc(100% - 4px) 100%, 0 100%, 0 4px)',
  }
}));

const SkillCheck: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = useState(false);
  const dataRef = useRef<{ difficulty: GameDifficulty | GameDifficulty[]; inputs?: string[] } | null>(null);
  const dataIndexRef = useRef<number>(0);
  const [skillCheck, setSkillCheck] = useState<SkillCheckProps>({
    targetStart: 0,
    targetWidth: 20,
    difficulty: 'easy',
    key: 'e',
  });

  useNuiEvent('startSkillCheck', (data: { difficulty: GameDifficulty | GameDifficulty[]; inputs?: string[] }) => {
    dataRef.current = data;
    dataIndexRef.current = 0;
    const gameData = Array.isArray(data.difficulty) ? data.difficulty[0] : data.difficulty;
    const width = typeof gameData === 'object' ? gameData.areaSize : difficultyWidths[gameData];
    const randomKey = data.inputs ? data.inputs[Math.floor(Math.random() * data.inputs.length)] : 'e';

    setSkillCheck({
      targetStart: getRandomPosition(width),
      targetWidth: width,
      difficulty: gameData,
      keys: data.inputs?.map((input) => input.toLowerCase()),
      key: randomKey.toLowerCase(),
    });

    setVisible(true);
  });

  useNuiEvent('skillCheckCancel', () => {
    setVisible(false);
    fetchNui('skillCheckOver', false);
  });

  const handleComplete = (success: boolean) => {
    if (!dataRef.current) return;
    if (!success || !Array.isArray(dataRef.current.difficulty)) {
      setVisible(false);
      return fetchNui('skillCheckOver', success);
    }

    if (dataIndexRef.current >= dataRef.current.difficulty.length - 1) {
      setVisible(false);
      return fetchNui('skillCheckOver', success);
    }

    dataIndexRef.current++;
    const data = dataRef.current.difficulty[dataIndexRef.current];
    const key = dataRef.current.inputs
      ? dataRef.current.inputs[Math.floor(Math.random() * dataRef.current.inputs.length)]
      : 'e';
    const width = typeof data === 'object' ? data.areaSize : difficultyWidths[data];

    setSkillCheck((prev) => ({
      ...prev,
      targetStart: getRandomPosition(width),
      targetWidth: width,
      difficulty: data,
      key: key.toLowerCase(),
    }));
  };

  return (
    <>
      {visible && (
        <Box className={classes.wrapper}>
          <Text className={classes.keyPrompt}>INITIATE [{skillCheck.key.toUpperCase()}]</Text>
          <Box className={classes.scannerContainer}>
            {/* Ruler Ticks Background */}
            <Box className={classes.ticks}>
              {[...Array(20)].map((_, i) => (
                <Box key={i} className={classes.tick} sx={{ height: i % 2 === 0 ? '100%' : '50%' }} />
              ))}
            </Box>

            <Box className={classes.trackBase}>
              <Box
                className={classes.targetZone}
                style={{
                  left: `${skillCheck.targetStart}%`,
                  width: `${skillCheck.targetWidth}%`
                }}
              />
            </Box>

            <Indicator
              targetStart={skillCheck.targetStart}
              targetWidth={skillCheck.targetWidth}
              speedMultiplier={
                skillCheck.difficulty === 'easy'
                  ? 1
                  : skillCheck.difficulty === 'medium'
                    ? 1.5
                    : skillCheck.difficulty === 'hard'
                      ? 2
                      : skillCheck.difficulty.speedMultiplier
              }
              handleComplete={handleComplete}
              className={classes.indicator}
              skillCheck={skillCheck}
            />
          </Box>
        </Box>
      )}
    </>
  );
};

export default SkillCheck;
