import { TextUiProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugTextUI = () => {
  debugData<TextUiProps>([
    {
      action: 'textUi',
      data: {
        text: '\n [E] - ACCESS LOCKER INVENTORY  \n [G] - DO SOMETHING ELSE',
        position: 'right-center',
        icon: 'hand',
      },
    },
  ]);
};
