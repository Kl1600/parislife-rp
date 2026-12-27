import { createStyles, UnstyledButton } from '@mantine/core';
import React, { useState } from 'react';
import { IInput } from '../../../../typings/dialog';
import { UseFormRegisterReturn } from 'react-hook-form';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  register: UseFormRegisterReturn;
  row: IInput;
  index: number;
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
    cursor: 'pointer',
    zIndex: 3,
    '&:hover': {
      color: '#ffffff',
    },
  },
}));

const InputField: React.FC<Props> = (props) => {
  const { classes } = useStyles();
  const [showPassword, setShowPassword] = useState(false);
  const inputType = props.row.password ? (showPassword ? 'text' : 'password') : 'text';

  return (
    <div className={classes.wrapper}>
      <input
        {...props.register}
        type={inputType}
        className={classes.input}
        placeholder=" " // Required for placeholder-shown trick
        defaultValue={props.row.default}
        minLength={props.row.min}
        maxLength={props.row.max}
        disabled={props.row.disabled}
        required={props.row.required}
      />
      <label className={classes.label}>
        {props.row.label} {props.row.required && '*'}
      </label>

      {props.row.password && (
        <UnstyledButton
          className={classes.icon}
          onClick={() => setShowPassword(!showPassword)}
          type="button" // Prevent form submission
        >
          <LibIcon icon={showPassword ? 'eye-slash' : 'eye'} fixedWidth />
        </UnstyledButton>
      )}

      {!props.row.password && props.row.icon && (
        <div className={classes.icon} style={{ pointerEvents: 'none' }}>
          <LibIcon icon={props.row.icon} fixedWidth />
        </div>
      )}
    </div>
  );
};

export default InputField;
