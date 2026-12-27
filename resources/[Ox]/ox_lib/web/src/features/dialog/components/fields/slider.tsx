import { Box, Slider, Text } from '@mantine/core';
import { ISlider } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';

interface Props {
  row: ISlider;
  index: number;
  control: Control<FormValues>;
}

const SliderField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    defaultValue: props.row.default || props.row.min || 0,
  });

  const sliderStyles = {
    track: {
      backgroundColor: 'rgba(255, 255, 255, 0.1)',
      height: 4,
    },
    bar: {
      backgroundColor: 'var(--ox-progress-color, #84cc16)',
    },
    thumb: {
      height: 20,
      width: 20,
      backgroundColor: 'var(--ox-progress-color, #84cc16)',
      borderColor: 'var(--ox-input-focus, #84cc16)',
      borderRadius: '15%',
      boxShadow: '0 0 10px var(--ox-progress-glow, rgba(132, 204, 22, 0.4))',
      transition: 'transform 0.2s',
    },
    mark: {
      borderColor: 'transparent',
      backgroundColor: 'transparent',
    },
    markFilled: {
      borderColor: 'transparent',
      backgroundColor: 'transparent',
    },
    markLabel: {
      color: '#9ca3af',
      fontSize: 12,
      marginTop: 8,
    },
  };

  return (
    <Box>
      <Text sx={{ fontSize: 14, fontWeight: 500, color: '#e5e5e5', fontFamily: 'Outfit, sans-serif', marginBottom: 8 }}>
        {props.row.label}
      </Text>
      <Slider
        mb={10}
        value={controller.field.value}
        name={controller.field.name}
        ref={controller.field.ref}
        onBlur={controller.field.onBlur}
        onChange={controller.field.onChange}
        defaultValue={props.row.default || props.row.min || 0}
        min={props.row.min}
        max={props.row.max}
        step={props.row.step}
        disabled={props.row.disabled}
        styles={sliderStyles}
        marks={[
          { value: props.row.min || 0, label: props.row.min || 0 },
          { value: props.row.max || 100, label: props.row.max || 100 },
        ]}
      />
    </Box>
  );
};

export default SliderField;
