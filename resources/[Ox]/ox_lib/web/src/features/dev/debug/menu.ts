import { debugData } from '../../../utils/debugData';
import { MenuSettings } from '../../../typings';

export const debugMenu = () => {
  debugData<MenuSettings>([
    {
      action: 'setMenu',
      data: {
        title: 'Vehicle Options',
        position: 'top-right',
        items: [
          {
            label: 'Toggle Engine',
            checked: true,
            icon: 'power-off',
            description: 'Turn the engine on or off',
          },
          {
            label: 'Vehicle Mode',
            values: ['Comfort', 'Sport', 'Sport+'],
            icon: 'gauge-high',
            defaultIndex: 1,
            description: 'Select driving mode',
          },
          {
            label: 'Door Control',
            values: [
              { label: 'Front Left', description: 'Driver Door' },
              { label: 'Front Right', description: 'Passenger Door' },
              { label: 'Rear Left', description: 'Rear Driver Side' },
              { label: 'Rear Right', description: 'Rear Passenger Side' },
            ],
            icon: 'door-open',
          },
          {
            label: 'Window Tint',
            progress: 50,
            colorScheme: 'white',
            icon: 'fill-drip',
            description: 'Adjust tint opacity',
          },
          {
            label: 'Neon Lights',
            checked: false,
            icon: 'lightbulb',
            description: 'Toggle underglow',
          },
          {
            label: 'Suspension Height',
            progress: 20,
            colorScheme: 'lime',
            icon: 'arrow-down-up-across-line',
            description: 'Lowrider hydraulics',
          },
          {
            label: 'Locked Feature',
            icon: 'lock',
            description: 'This feature is currently unavailable',
          },
          {
            label: 'GPS Destination',
            icon: 'location-dot',
            description: 'Select a saved location',
            values: ['Home', 'Work', 'Garage', 'Shop'],
          },
        ],
      },
    },
  ]);
};
