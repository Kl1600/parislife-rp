import { TimeInput } from '@mantine/dates';
import { Control, useController } from 'react-hook-form';
import { ITimeInput } from '../../../../typings/dialog';
import { FormValues } from '../../InputDialog';
import LibIcon from '../../../../components/LibIcon';
import { Box, Text } from '@mantine/core';

interface Props {
  row: ITimeInput;
  index: number;
  control: Control<FormValues>;
}

const TimeField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    rules: { required: props.row.required },
  });

  const timeStyles = {
    root: {
      position: 'relative' as any,
    },
    input: {
      backgroundColor: 'rgba(255, 255, 255, 0.03)',
      borderColor: 'rgba(255, 255, 255, 0.06)',
      borderRadius: 2,
      color: '#ffffff',
      fontFamily: 'Outfit, sans-serif',
      padding: '16px 12px 4px 12px',
      height: 'auto',
      minHeight: 42,
      fontSize: 13,
      lineHeight: 'normal',
      transition: 'all 0.2s',
      '&:focus-within': {
        borderColor: 'var(--ox-input-focus, #84cc16)',
        backgroundColor: 'var(--ox-input-focus-bg, rgba(132, 204, 22, 0.05))',
        boxShadow: '0 0 0 1px var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3))',
      },
      '&:hover': {
        backgroundColor: 'rgba(255, 255, 255, 0.05)',
      },
      '&::placeholder': {
        color: 'transparent',
      }
    },
    controls: {
      border: 'none',
    },
    label: {
      position: 'absolute' as any,
      zIndex: 1,
      top: 4,
      left: 12,
      color: 'var(--ox-input-active-label, #84cc16)',
      fontSize: 10,
      fontFamily: 'Outfit, sans-serif',
      fontWeight: 600,
      pointerEvents: 'none' as any,
    },
  };

  return (
    <Box>
      {props.row.description && (
        <Text
          size="xs"
          color="dimmed"
          mb={4}
          pl={4}
          style={{
            fontFamily: 'Outfit, sans-serif',
            color: '#9ca3af',
          }}
        >
          {props.row.description}
        </Text>
      )}
      <TimeInput
        value={controller.field.value ? new Date(controller.field.value) : controller.field.value}
        name={controller.field.name}
        ref={controller.field.ref}
        onBlur={controller.field.onBlur}
        onChange={(date) => controller.field.onChange(date ? date.getTime() : null)}
        label={props.row.label}
        disabled={props.row.disabled}
        format={props.row.format || '12'}
        withAsterisk={props.row.required}
        clearable={props.row.clearable}
        icon={props.row.icon && <LibIcon fixedWidth icon={props.row.icon} />}
        styles={timeStyles}
      />
    </Box>
  );
};

export default TimeField;
