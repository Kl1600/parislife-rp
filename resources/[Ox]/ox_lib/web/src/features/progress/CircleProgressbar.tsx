import React, { useEffect, useRef, useState } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import type { CircleProgressbarProps } from '../../typings';
import './index-circle.css';

const CircleProgressbar: React.FC = () => {
  const [visible, setVisible] = useState(false);
  // Use refs to keep track of interval and values without triggering re-renders for every tick
  // if we went the pure React route, but the user requested SPECIFIC DOM manipulation code.
  const intervalRef = useRef<NodeJS.Timeout | null>(null);
  const valueRef = useRef(0);

  const hideProgress = (completed: boolean) => {
    const wrapper = document.querySelector('.wrapper-progressCircle');
    if (!wrapper) return;

    fetchNui('progressComplete');

    if (completed) {
      // @ts-expect-error
      wrapper.style.animation = 'fly-out-progressbar 1s forwards';
      setTimeout(() => {
        if (wrapper && wrapper.parentNode) wrapper.remove();
        setVisible(false);
      }, 1000);
      return;
    }

    if (intervalRef.current) cancelAnimationFrame(intervalRef.current as any);

    const progress = document.querySelector('.progress-progressCircle');
    if (progress) {
      // @ts-expect-error
      progress.style.filter = 'drop-shadow(0 0 5px #dc2626)';
    }

    const text = document.querySelector('.progress-text-progressCircle');
    if (text) {
      // @ts-expect-error
      text.style.color = '#dc2626';
      // @ts-expect-error
      text.style.background = '#450a0a';
    }

    setTimeout(() => {
      // @ts-expect-error
      wrapper.style.animation = 'fly-out-progressbar 1s forwards';
      setTimeout(() => {
        if (wrapper && wrapper.parentNode) wrapper.remove();
        setVisible(false);
      }, 1000);
    }, 50);
  };

  useNuiEvent<CircleProgressbarProps>('circleProgress', (data) => {
    const container = document.querySelector('.container-progressCircle');
    if (!container) return;

    setVisible(true);
    container.innerHTML = '';
    valueRef.current = 0;

    const wrapper = document.createElement('div');
    wrapper.className = 'wrapper-progressCircle';

    const progressText = document.createElement('p');
    progressText.className = 'title-progressCircle';
    progressText.textContent = data.label || '';

    const progressValue = document.createElement('p');
    progressValue.className = 'progress-text-progressCircle';
    progressValue.textContent = `0%`;

    const progressBar = document.createElement('div');
    progressBar.className = 'progress-bar-progressCircle';

    const progress = document.createElement('div');
    progress.className = 'progress-progressCircle';

    progressBar.append(progress, progressValue);
    wrapper.append(progressText, progressBar);
    container.appendChild(wrapper);

    wrapper.style.animation = 'fly-in-progressbar 1s forwards';

    progress.style.setProperty('--percent', valueRef.current + '%');

    if (intervalRef.current) clearInterval(intervalRef.current);

    const startTime = Date.now();
    const duration = data.duration || 1000;

    const animate = () => {
      const now = Date.now();
      const elapsed = now - startTime;
      const percentage = Math.min((elapsed / duration) * 100, 100);

      valueRef.current = percentage;

      progressValue.textContent = Math.floor(percentage) + '%';
      progress.style.setProperty('--percent', percentage + '%');

      if (percentage < 100) {
        intervalRef.current = requestAnimationFrame(animate) as any;
      } else {
        hideProgress(true);
      }
    };

    // Start animation
    // @ts-ignore
    intervalRef.current = requestAnimationFrame(animate) as any;
  });

  useNuiEvent('progressCancel', () => {
    if (intervalRef.current) cancelAnimationFrame(intervalRef.current as any);
    hideProgress(false);
  });

  return (
    <div className="container-progressCircle" style={{ pointerEvents: 'none' }}></div>
  );
};

export default CircleProgressbar;
