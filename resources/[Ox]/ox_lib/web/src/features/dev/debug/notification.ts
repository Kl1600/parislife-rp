import { NotificationProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugCustomNotification = () => {
  const positions = [
    'top-right',
    'top-left',
    'top',
    'bottom-right',
    'bottom-left',
    'bottom',
    'center-right',
    'center-left',
  ] as const;

  positions.forEach((pos, index) => {
    setTimeout(() => {
      debugData<NotificationProps>([
        {
          action: 'notify',
          data: {
            title: `Position: <b>${pos}</b>`,
            description: `Testing HTML support and <span style="color: yellow">positioning</span>.`,
            type: 'inform',
            position: pos,
            duration: 5000,
          },
        },
      ]);
    }, index * 500);
  });
};
