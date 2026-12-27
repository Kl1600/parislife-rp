import { debugData } from '../../../utils/debugData';

export const debugPaper = () =>
    debugData(
        [
            {
                action: 'showPaper',
                data: {
                    title: 'Contract Details',
                    description: 'Eliminate the Target',
                },
            },
        ],
        2000
    );
