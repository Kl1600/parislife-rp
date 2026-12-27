import { debugData } from '../../../utils/debugData';

export const debugTaskbar = () =>
    debugData(
        [
            // {
            //     action: 'showTaskbar',
            //     data: {
            //         title: 'Top Center',
            //         description: 'This is the default top-center position.',
            //         position: 'top-center',
            //     },
            // },
            // {
            //     action: 'showTaskbar',
            //     data: {
            //         title: 'Bottom Center',
            //         description: 'This is the bottom-center position.',
            //         position: 'bottom-center',
            //     },
            // },
            // {
            //     action: 'showTaskbar',
            //     data: {
            //         title: 'Left Center',
            //         description: 'This is the left-center position.',
            //         position: 'left-center',
            //     },
            // },
            {
                action: 'showTaskbar',
                data: {
                    title: 'Right Center',
                    description: 'This is the right-center position.',
                    position: 'right-center',
                },
            },
        ],
        2000
    );
