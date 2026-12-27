import { ContextMenuProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugContext = () => {
  debugData<ContextMenuProps>([
    {
      action: 'showContext',
      data: {
        title: 'Vehicle Interactions',
        options: [
          {
            title: 'Karin Kuruma',
            description: 'Armored Sedan',
            progress: 85,
            colorScheme: 'lime',
            metadata: [
              { label: 'Plate', value: 'QBOX 123' },
              { label: 'Fuel', value: '85%', progress: 85 },
              { label: 'Engine', value: '98%', progress: 98, colorScheme: 'green' },
              { label: 'Body', value: '100%', progress: 100, colorScheme: 'green' }
            ]
          },
          {
            title: 'Vehicle Options',
            icon: 'car',
            arrow: true,
            description: 'Manage vehicle doors and locks',
            menu: 'vehicle_options_menu',
            metadata: ['Doors', 'Windows', 'Locks']
          },
          {
            title: 'Trunk Access',
            icon: 'box-open',
            description: 'Open vehicle trunk',
            disabled: false
          },
          {
            title: 'Engine Status',
            icon: 'oil-can',
            description: 'Check oil and fluids',
            progress: 45,
            colorScheme: 'orange',
            metadata: [{ label: 'Oil Level', value: 'Low' }]
          },
          {
            title: 'GPS Navigation',
            icon: 'location-dot',
            description: 'Set waypoint to garage',
            event: 'set_waypoint',
            args: { x: 0, y: 0 }
          },
          {
            title: 'Locked Feature',
            icon: 'lock',
            disabled: true,
            description: 'You do not have keys for this action'
          }
        ],
      },
    },
  ]);
};
