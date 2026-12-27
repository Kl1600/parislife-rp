import { debugData } from '../../../utils/debugData';

export const debugTimer = () => {
    debugData(
        [
            {
                action: 'showTimer',
                data: {
                    duration: 300000,
                    title: 'Bottom Center',
                    type: 'down',
                    position: 'bottom-center',
                },
            },
            {
                action: 'showTimer',
                data: {
                    duration: 0,
                    title: 'Right Center',
                    type: 'up',
                    position: 'right-center',
                },
            },
            {
                action: 'showTimer',
                data: {
                    duration: 60000,
                    title: 'Left Center',
                    type: 'down',
                    position: 'left-center',
                },
            },
            {
                action: 'showTimer',
                data: {
                    duration: 120000,
                    title: 'TIME LEFT',
                    type: 'down',
                    position: 'left-center',
                },
            },
        ],
        2000
    );
};
