import { createStyles } from '@mantine/core';
import { UseFormRegisterReturn } from 'react-hook-form';
import { ITextarea } from '../../../../typings/dialog';
import React from 'react';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  register: UseFormRegisterReturn;
  row: ITextarea;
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
    padding: '18px 12px 6px 14px',
    backgroundColor: 'rgba(255, 255, 255, 0.03)',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    borderRadius: 2,
    color: '#ffffff',
    fontSize: 13,
    fontFamily: 'Outfit, sans-serif',
    outline: 'none',
    transition: 'all 0.3s',
    minHeight: 120,
    resize: 'vertical',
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
    top: 16,
    color: '#9ca3af',
    pointerEvents: 'none',
    zIndex: 3,
  },
}));

const TextareaField: React.FC<Props> = (props) => {
  const { classes } = useStyles();

  return (
    <div className={classes.wrapper}>
      <textarea
        {...props.register}
        className={classes.input}
        placeholder=" "
        defaultValue={props.row.default}
        disabled={props.row.disabled}
        rows={props.row.min} // minRows map to rows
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

export default TextareaField;
