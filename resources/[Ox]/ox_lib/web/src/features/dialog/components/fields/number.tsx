import { createStyles } from '@mantine/core';
import { INumber } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  row: INumber;
  index: number;
  control: Control<FormValues>;
}

const useStyles = createStyles((theme) => ({
  wrapper: {
    position: 'relative',
    width: '100%',
    marginBottom: 16,
  },
  input: {
    width: '100%',
    boxSizing: 'border-box',
    padding: '24px 12px 6px 14px',
    backgroundColor: 'rgba(255, 255, 255, 0.03)',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    borderRadius: 2,
    color: '#ffffff',
    fontSize: 13,
    fontFamily: 'Outfit, sans-serif',
    outline: 'none',
    transition: 'all 0.3s',
    appearance: 'textfield', // Hide spinner in simple view
    '&::-webkit-inner-spin-button, &::-webkit-outer-spin-button': {
      appearance: 'none',
    },
    '&:focus': {
      borderColor: 'var(--ox-input-focus, #84cc16)',
      boxShadow: '0 0 0 1px var(--ox-input-focus-glow, rgba(132, 204, 22, 0.3))',
      backgroundColor: 'var(--ox-input-focus-bg, rgba(132, 204, 22, 0.05))',
    },
    '&:placeholder-shown + label': {
      top: 10,
      fontSize: 13,
      color: '#9ca3af',
    },
    '&:focus + label, &:not(:placeholder-shown) + label': {
      top: 2,
      fontSize: 10,
      color: 'var(--ox-input-active-label, #84cc16)',
      fontWeight: 600,
    },
  },
  label: {
    position: 'absolute',
    left: 14,
    top: 10,
    fontSize: 13,
    color: '#9ca3af',
    transition: 'all 0.2s',
    pointerEvents: 'none',
    fontFamily: 'Outfit, sans-serif',
    zIndex: 1,
  },
  icon: {
    position: 'absolute',
    right: 12,
    top: '50%',
    transform: 'translateY(-50%)',
    color: '#9ca3af',
    zIndex: 3,
    pointerEvents: 'none',
  },
}));

const NumberField: React.FC<Props> = (props) => {
  const { classes } = useStyles();
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    defaultValue: props.row.default,
    rules: { required: props.row.required, min: props.row.min, max: props.row.max },
  });

  return (
    <div className={classes.wrapper}>
      <input
        type="number"
        className={classes.input}
        placeholder=" "
        value={controller.field.value === null ? '' : controller.field.value}
        onChange={(e) => {
          const val = e.target.value === '' ? null : Number(e.target.value);
          controller.field.onChange(val);
        }}
        onBlur={controller.field.onBlur}
        ref={controller.field.ref}
        min={props.row.min}
        max={props.row.max}
        step={props.row.step}
        disabled={props.row.disabled}
      />
      <label className={classes.label}>
        {props.row.label} {props.row.required && '*'}
      </label>
      {props.row.icon && (
        <div className={classes.icon}>
          <LibIcon icon={props.row.icon} fixedWidth />
        </div>
      )}
    </div>
  );
};

export default NumberField;
