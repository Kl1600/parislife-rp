import parseMarkdown from '../../utils/parseMarkdown';
import React from 'react';
import type { NotificationProps } from '../../typings';
import { useNuiEvent } from '../../hooks/useNuiEvent';

const Config: any = {
  success: {
    background: 'var(--ox-notify-success-bg, rgba(20, 25, 10, 0.95))',
    border: 'var(--ox-notify-success-border, rgba(132, 204, 22, 0.3))',
    title: 'var(--ox-notify-success-title, #d9f99d)',
    corners: 'var(--ox-notify-success-corners, #84cc16)'
  },
  error: {
    background: 'var(--ox-notify-error-bg, rgba(25, 10, 15, 0.95))',
    border: 'var(--ox-notify-error-border, rgba(251, 113, 133, 0.3))',
    title: 'var(--ox-notify-error-title, #ffe4e6)',
    corners: 'var(--ox-notify-error-corners, #fb7185)'
  },
  inform: {
    background: 'var(--ox-notify-inform-bg, rgba(6, 20, 25, 0.95))',
    border: 'var(--ox-notify-inform-border, rgba(45, 212, 191, 0.3))',
    title: 'var(--ox-notify-inform-title, #ccfbf1)',
    corners: 'var(--ox-notify-inform-corners, #2dd4bf)'
  },
  warning: {
    background: 'var(--ox-notify-warning-bg, rgba(30, 30, 10, 0.95))',
    border: 'var(--ox-notify-warning-border, rgba(251, 191, 36, 0.3))',
    title: 'var(--ox-notify-warning-title, #fde68a)',
    corners: 'var(--ox-notify-warning-corners, #fbbf24)'
  }
};

function createCorner(type: string, data: { corners: string; }, parent: HTMLElement) {
  const corner = document.createElement('div');
  corner.className = `corner corner-${type}`;
  corner.style.borderColor = data.corners;

  parent.appendChild(corner);
}

const Notifications: React.FC = () => {
  useNuiEvent<NotificationProps>('notify', (data) => {
    if (!data.title && !data.description) return;

    const position = data.position || 'top-right';
    const containerName = position === 'top-right' ? 'container' : `notifications-${position}`;

    const container = document.querySelector(`.notifications-${position}`);

    if (container === null) return;

    const config = Config[data.type || 'inform'] || Config.inform;
    if (!config) return;

    const wrapper = document.createElement('div');
    wrapper.className = 'wrapper holographic-card';
    wrapper.style.backgroundColor = config.background;
    wrapper.style.borderColor = config.border;

    const corners = document.createElement('div');
    corners.className = 'input-corners';

    const types = ['tl', 'tr', 'bl', 'br'];
    types.map((type) => createCorner(type, config, corners))

    if (data.title) {
      const title = document.createElement('p');
      title.className = 'title';
      title.style.color = config.title;
      title.innerHTML = parseMarkdown(data.title);

      wrapper.appendChild(title);
    }

    const description = document.createElement('div');
    description.className = 'description notification-body';
    description.innerHTML = parseMarkdown(data.description || '');

    wrapper.append(corners, description);
    container.appendChild(wrapper);

    let inAnim = 'fly-in-right';
    let outAnim = 'fly-out-right';

    if (position.includes('left')) {
      inAnim = 'fly-in-left';
      outAnim = 'fly-out-left';
    } else if (position === 'top') {
      inAnim = 'fly-in-top';
      outAnim = 'fly-out-top';
    } else if (position === 'bottom') {
      inAnim = 'fly-in-bottom';
      outAnim = 'fly-out-bottom';
    }

    wrapper.style.animation = `${inAnim} 0.5s forwards`;

    setTimeout(() => {
      wrapper.style.animation = `${outAnim} 0.5s forwards`;

      setTimeout(() => wrapper.remove(), 500)
    }, data.duration || 5000)
  });

  return (
    <>
      <div className='notifications-container notifications-top-right'></div>
      <div className='notifications-container notifications-top-left'></div>
      <div className='notifications-container notifications-top'></div>
      <div className='notifications-container notifications-center-right'></div>
      <div className='notifications-container notifications-center-left'></div>
      <div className='notifications-container notifications-bottom-right'></div>
      <div className='notifications-container notifications-bottom-left'></div>
      <div className='notifications-container notifications-bottom'></div>
    </>
  )
}

export default Notifications;
