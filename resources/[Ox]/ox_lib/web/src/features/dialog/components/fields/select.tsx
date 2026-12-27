import { MultiSelect, Select, Box, Text } from '@mantine/core';
import { ISelect } from '../../../../typings';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  row: ISelect;
  index: number;
  control: Control<FormValues>;
}

const SelectField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    rules: { required: props.row.required },
  });

  const selectStyles = {
    root: {
      position: 'relative' as any,
    },
    input: {
      backgroundColor: 'rgba(255, 255, 255, 0.03)',
      borderColor: 'rgba(255, 255, 255, 0.06)',
      borderRadius: 2,
      color: '#ffffff',
      fontFamily: 'Outfit, sans-serif',
      padding: '20px 12px 6px 12px',
      height: 'auto',
      minHeight: 46,
      transition: 'all 0.2s',
      '&:focus-within': {
        borderColor: 'var(--ox-input-focus, #84cc16)',
        backgroundColor: 'var(--ox-input-focus-bg, rgba(132, 204, 22, 0.05))',
        boxShadow: '0 0 0 1px var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3)), inset 0 0 10px var(--ox-input-focus-bg, rgba(132, 204, 22, 0.05))',
      },
      '&:hover': {
        backgroundColor: 'rgba(255, 255, 255, 0.05)',
        borderColor: 'rgba(255, 255, 255, 0.2)',
      },
    },
    dropdown: {
      backgroundColor: 'rgba(10, 10, 12, 0.98)',
      border: '1px solid var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3))',
      boxShadow: '0 16px 40px rgba(0,0,0,0.8), 0 0 0 1px var(--ox-input-focus-glow, rgba(132, 204, 22, 0.1))',
      borderRadius: 4,
      padding: 4,
    },
    itemsWrapper: {
      '&::-webkit-scrollbar': {
        width: 8,
      },
      '&::-webkit-scrollbar-track': {
        backgroundColor: 'rgba(255, 255, 255, 0.03)',
        borderRadius: 4,
      },
      '&::-webkit-scrollbar-thumb': {
        backgroundColor: 'var(--ox-primary, #84cc16)',
        borderRadius: 4,
        '&:hover': {
          backgroundColor: 'var(--ox-list-sublabel-active, #a3e635)',
        }
      },
      padding: 0,
    },
    item: {
      color: '#a3a3a3',
      fontFamily: 'Outfit, sans-serif',
      borderRadius: 2,
      margin: '2px 0',
      transition: 'all 0.2s',
      fontSize: 14,
      fontWeight: 500,
      padding: '10px 12px',
      '&[data-selected]': {
        backgroundColor: 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.15))',
        color: 'var(--ox-list-sublabel-active, #a3e635)',
        borderLeft: '2px solid var(--ox-list-active-border, #84cc16)',
        '&:hover': {
          backgroundColor: 'var(--ox-list-active-hover-bg, rgba(132, 204, 22, 0.25))',
        },
      },
      '&[data-hovered]': {
        backgroundColor: 'rgba(255, 255, 255, 0.05)',
        color: '#ffffff',
      },
    },
    label: {
      position: 'absolute' as any,
      zIndex: 1,
      top: 6,
      left: 12,
      color: 'var(--ox-input-active-label, #84cc16)',
      fontSize: 11,
      fontFamily: 'Outfit, sans-serif',
      fontWeight: 700,
      letterSpacing: '0.05em',
      pointerEvents: 'none' as any,
      textTransform: 'uppercase' as any,
    },
    defaultValue: {
      backgroundColor: 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.15))',
      border: '1px solid var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3))',
      color: 'var(--ox-list-sublabel-active, #a3e635)',
      fontSize: 12,
      fontWeight: 600,
    },
    defaultValueRemove: {
      color: 'var(--ox-list-sublabel-active, #a3e635)',
      '&:hover': {
        color: '#ffffff',
        backgroundColor: 'var(--ox-progress-glow, rgba(132, 204, 22, 0.5))',
      }
    }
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
      {props.row.type === 'select' ? (
        <Select
          data={props.row.options}
          value={controller.field.value}
          name={controller.field.name}
          ref={controller.field.ref}
          onBlur={controller.field.onBlur}
          onChange={controller.field.onChange}
          disabled={props.row.disabled}
          label={props.row.label}
          withAsterisk={props.row.required}
          clearable={props.row.clearable}
          searchable={props.row.searchable}
          icon={props.row.icon && <LibIcon icon={props.row.icon} fixedWidth />}
          styles={selectStyles}
          withinPortal
        />
      ) : (
        <>
          {props.row.type === 'multi-select' && (
            <MultiSelect
              data={props.row.options}
              value={controller.field.value}
              name={controller.field.name}
              ref={controller.field.ref}
              onBlur={controller.field.onBlur}
              onChange={controller.field.onChange}
              disabled={props.row.disabled}
              label={props.row.label}
              withAsterisk={props.row.required}
              clearable={props.row.clearable}
              searchable={props.row.searchable}
              maxSelectedValues={props.row.maxSelectedValues}
              icon={props.row.icon && <LibIcon icon={props.row.icon} fixedWidth />}
              styles={selectStyles}
              withinPortal
            />
          )}
        </>
      )}
    </Box>
  );
};

export default SelectField;
