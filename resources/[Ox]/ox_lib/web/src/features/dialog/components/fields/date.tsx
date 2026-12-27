import { IDateInput } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import { DatePicker, DateRangePicker } from '@mantine/dates';
import LibIcon from '../../../../components/LibIcon';
import { Box, Text } from '@mantine/core';

interface Props {
  row: IDateInput;
  index: number;
  control: Control<FormValues>;
}

const DateField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    rules: { required: props.row.required, min: props.row.min, max: props.row.max },
  });

  const dateStyles = {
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
    dropdown: {
      backgroundColor: 'rgba(15, 15, 20, 0.98)',
      border: '1px solid rgba(255, 255, 255, 0.1)',
      boxShadow: '0 16px 40px rgba(0,0,0,0.5)',
      borderRadius: 4,
      padding: 6,
    },
    day: {
      borderRadius: 2,
      fontSize: 13,
      '&[data-selected]': {
        backgroundColor: 'var(--ox-progress-color, #84cc16)',
        color: '#000',
      },
      '&[data-in-range]': {
        backgroundColor: 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.2))',
      }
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
      {props.row.type === 'date' && (
        <DatePicker
          value={controller.field.value ? new Date(controller.field.value) : controller.field.value}
          name={controller.field.name}
          ref={controller.field.ref}
          onBlur={controller.field.onBlur}
          onChange={(date) => controller.field.onChange(date ? date.getTime() : null)}
          label={props.row.label}
          placeholder={props.row.format}
          disabled={props.row.disabled}
          inputFormat={props.row.format}
          withAsterisk={props.row.required}
          clearable={props.row.clearable}
          icon={props.row.icon && <LibIcon fixedWidth icon={props.row.icon} />}
          minDate={props.row.min ? new Date(props.row.min) : undefined}
          maxDate={props.row.max ? new Date(props.row.max) : undefined}
          styles={dateStyles}
        />
      )}
      {props.row.type === 'date-range' && (
        <DateRangePicker
          value={
            controller.field.value
              ? controller.field.value[0]
                ? controller.field.value.map((date: Date) => new Date(date))
                : controller.field.value
              : controller.field.value
          }
          name={controller.field.name}
          ref={controller.field.ref}
          onBlur={controller.field.onBlur}
          onChange={(dates) =>
            controller.field.onChange(dates.map((date: Date | null) => (date ? date.getTime() : null)))
          }
          label={props.row.label}
          placeholder={props.row.format}
          disabled={props.row.disabled}
          inputFormat={props.row.format}
          withAsterisk={props.row.required}
          clearable={props.row.clearable}
          icon={props.row.icon && <LibIcon fixedWidth icon={props.row.icon} />}
          minDate={props.row.min ? new Date(props.row.min) : undefined}
          maxDate={props.row.max ? new Date(props.row.max) : undefined}
          styles={dateStyles}
        />
      )}
    </Box>
  );
};

export default DateField;
