import { useCallback, useEffect, useState } from 'react';
import type { SkillCheckProps } from '../../typings';
import { useInterval } from '@mantine/hooks';
import { Box } from '@mantine/core';

interface Props {
  targetStart: number;
  targetWidth: number;
  speedMultiplier: number;
  skillCheck: SkillCheckProps;
  className: string;
  handleComplete: (success: boolean) => void;
}

const Indicator: React.FC<Props> = ({ targetStart, targetWidth, speedMultiplier, handleComplete, skillCheck, className }) => {
  const [progress, setProgress] = useState(0);
  const [keyPressed, setKeyPressed] = useState<false | string>(false);

  const interval = useInterval(
    () =>
      setProgress((prev) => {
        return prev + (0.2 * speedMultiplier);
      }),
    5
  );

  const keyHandler = useCallback(
    (e: KeyboardEvent) => {
      const capitalHetaCode = 880;
      const isNonLatin = e.key.charCodeAt(0) >= capitalHetaCode;
      var convKey = e.key.toLowerCase()
      if (isNonLatin) {
        if (e.code.indexOf('Key') === 0 && e.code.length === 4) {
          convKey = e.code.charAt(3);
        }
        if (e.code.indexOf('Digit') === 0 && e.code.length === 6) {
          convKey = e.code.charAt(5);
        }
      }
      setKeyPressed(convKey.toLowerCase());
    },
    [skillCheck]
  );

  useEffect(() => {
    setProgress(0);
    window.addEventListener('keydown', keyHandler);
    interval.start();
    return () => {
      interval.stop();
      window.removeEventListener('keydown', keyHandler);
    }
  }, [skillCheck]);

  useEffect(() => {
    if (progress >= 100) {
      interval.stop();
      handleComplete(false);
    }
  }, [progress]);

  useEffect(() => {
    if (!keyPressed) return;

    if (skillCheck.keys && !skillCheck.keys?.includes(keyPressed)) return;

    interval.stop();
    window.removeEventListener('keydown', keyHandler);

    if (keyPressed !== skillCheck.key || progress < targetStart || progress > targetStart + targetWidth) {
      handleComplete(false);
    } else {
      handleComplete(true);
    }

    setKeyPressed(false);
  }, [keyPressed]);

  return <Box className={className} style={{ left: `${progress}%` }} />;
};

export default Indicator;
