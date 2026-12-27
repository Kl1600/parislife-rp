import { Button, createStyles, Group, Modal, Stack, Box } from '@mantine/core';
import React from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { useLocales } from '../../providers/LocaleProvider';
import { fetchNui } from '../../utils/fetchNui';
import type { InputProps } from '../../typings';
import { OptionValue } from '../../typings';
import InputField from './components/fields/input';
import CheckboxField from './components/fields/checkbox';
import SelectField from './components/fields/select';
import NumberField from './components/fields/number';
import SliderField from './components/fields/slider';
import { useFieldArray, useForm } from 'react-hook-form';
import ColorField from './components/fields/color';
import DateField from './components/fields/date';
import TextareaField from './components/fields/textarea';
import TimeField from './components/fields/time';
import dayjs from 'dayjs';

export type FormValues = {
  test: {
    value: any;
  }[];
};

const useStyles = createStyles((theme) => ({
  modal: {
    backgroundColor: 'rgba(12, 12, 12, 0.75) !important',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    borderRadius: '4px !important',
    boxShadow: '30px 30px 80px rgba(0, 0, 0, 0.6), inset 0 0 0 1px rgba(255, 255, 255, 0.03)',
    fontFamily: 'Outfit, sans-serif',
    padding: '0 !important',
    overflow: 'visible',
    position: 'relative',
  },
  header: {
    background: 'linear-gradient(180deg, var(--ox-input-focus-bg, rgba(132, 204, 22, 0.02)) 0%, transparent 100%)',
    padding: '20px 20px 10px',
    borderBottom: '1px solid rgba(255, 255, 255, 0.03)',
  },
  title: {
    fontFamily: 'Outfit, sans-serif',
    fontWeight: 800,
    fontSize: 20,
    letterSpacing: '-0.03em',
    color: '#ffffff',
    textShadow: '0 0 30px var(--ox-progress-glow, rgba(132, 204, 22, 0.2))',
    width: '100%',
    textAlign: 'center',
  },
  body: {
    padding: '20px',
  },
  overlay: {
    backgroundColor: 'rgba(0,0,0,0.6) !important',
  },
}));

const InputDialog: React.FC = () => {
  const { classes } = useStyles();
  const [fields, setFields] = React.useState<InputProps>({
    heading: '',
    rows: [{ type: 'input', label: '' }],
  });
  const [visible, setVisible] = React.useState(false);
  const { locale } = useLocales();

  const form = useForm<{ test: { value: any }[] }>({});
  const fieldForm = useFieldArray({
    control: form.control,
    name: 'test',
  });

  useNuiEvent<InputProps>('openDialog', (data) => {
    setFields(data);
    setVisible(true);
    data.rows.forEach((row, index) => {
      fieldForm.insert(
        index,
        {
          value:
            row.type !== 'checkbox'
              ? row.type === 'date' || row.type === 'date-range' || row.type === 'time'
                ? row.default === true
                  ? new Date().getTime()
                  : Array.isArray(row.default)
                    ? row.default.map((date) => new Date(date).getTime())
                    : row.default && new Date(row.default).getTime()
                : row.default
              : row.checked,
        }
      );
      if (row.type === 'select' || row.type === 'multi-select') {
        row.options = row.options.map((option) =>
          !option.label ? { ...option, label: option.value } : option
        ) as Array<OptionValue>;
      }
    });
  });

  useNuiEvent('closeInputDialog', async () => await handleClose(true));

  const handleClose = async (dontPost?: boolean) => {
    setVisible(false);
    await new Promise((resolve) => setTimeout(resolve, 200));
    form.reset();
    fieldForm.remove();
    if (dontPost) return;
    fetchNui('inputData');
  };

  const onSubmit = form.handleSubmit(async (data) => {
    setVisible(false);
    const values: any[] = [];
    for (let i = 0; i < fields.rows.length; i++) {
      const row = fields.rows[i];

      if ((row.type === 'date' || row.type === 'date-range') && row.returnString) {
        if (!data.test[i]) continue;
        data.test[i].value = dayjs(data.test[i].value).format(row.format || 'DD/MM/YYYY');
      }
    }
    Object.values(data.test).forEach((obj: { value: any }) => values.push(obj.value));
    await new Promise((resolve) => setTimeout(resolve, 200));
    form.reset();
    fieldForm.remove();
    fetchNui('inputData', values);
  });

  return (
    <>
      <Modal
        opened={visible}
        onClose={handleClose}
        centered
        closeOnEscape={fields.options?.allowCancel !== false}
        closeOnClickOutside={false}
        size={380}
        classNames={{
          modal: `${classes.modal} holographic-card`,
          header: classes.header,
          title: classes.title,
          body: classes.body,
          overlay: classes.overlay,
        }}
        title={fields.heading}
        withCloseButton={false}
        transition="scale"
        exitTransitionDuration={150}
      >
        <div className="input-corners">
          <div className="corner corner-tl" />
          <div className="corner corner-tr" />
          <div className="corner corner-bl" />
          <div className="corner corner-br" />
        </div>
        <form onSubmit={onSubmit} style={{ position: 'relative', zIndex: 100 }}>
          <Stack>
            <Box
              sx={{
                maxHeight: 'calc(90vh - 200px)',
                overflowY: 'auto',
                overflowX: 'hidden',
                paddingLeft: 2,
                paddingRight: 2,
                position: 'relative',
                '&::-webkit-scrollbar': {
                  display: 'none',
                },
                scrollbarWidth: 'none',
                msOverflowStyle: 'none',
                '& > *': {
                  pointerEvents: 'auto',
                }
              }}
            >
              <Stack spacing={12}>
                {fieldForm.fields.map((item, index) => {
                  const row = fields.rows[index];
                  return (
                    <React.Fragment key={`${item.id}-${index}`}>
                      {row.type === 'input' && (
                        <InputField
                          register={form.register(`test.${index}.value`, {
                            required: row.required,
                            min: row.min,
                            max: row.max,
                          })}
                          row={row}
                          index={index}
                        />
                      )}
                      {row.type === 'checkbox' && (
                        <CheckboxField
                          register={form.register(`test.${index}.value`, { required: row.required })}
                          row={row}
                          index={index}
                        />
                      )}
                      {(row.type === 'select' || row.type === 'multi-select') && (
                        <SelectField row={row} index={index} control={form.control} />
                      )}
                      {row.type === 'number' && <NumberField control={form.control} row={row} index={index} />}
                      {row.type === 'slider' && <SliderField control={form.control} row={row} index={index} />}
                      {row.type === 'color' && <ColorField control={form.control} row={row} index={index} />}
                      {row.type === 'time' && <TimeField control={form.control} row={row} index={index} />}
                      {row.type === 'date' || row.type === 'date-range' ? (
                        <DateField control={form.control} row={row} index={index} />
                      ) : null}
                      {row.type === 'textarea' && (
                        <TextareaField
                          register={form.register(`test.${index}.value`, { required: row.required })}
                          row={row}
                          index={index}
                        />
                      )}
                    </React.Fragment>
                  );
                })}
              </Stack>
            </Box>
            <Group position="right" spacing={10}>
              <Button
                uppercase
                variant="default"
                onClick={() => handleClose()}
                mr={3}
                disabled={fields.options?.allowCancel === false}
                styles={{
                  root: {
                    backgroundColor: 'var(--ox-button-cancel, #dc2626)',
                    color: '#ffffff',
                    borderColor: 'var(--ox-button-cancel, #dc2626)',
                    '&:hover': {
                      backgroundColor: 'var(--ox-button-cancel-hover, #ef4444)',
                      borderColor: 'var(--ox-button-cancel-hover, #ef4444)',
                    }
                  }
                }}
              >
                {locale.ui.cancel}
              </Button>
              <Button
                uppercase
                variant="light"
                type="submit"
                color="lime"
                styles={{
                  root: {
                    backgroundColor: 'var(--ox-button-confirm, #84cc16)',
                    color: '#ffffff',
                    '&:hover': {
                      backgroundColor: 'var(--ox-button-confirm-hover, #a3e635)',
                    }
                  }
                }}
              >
                {locale.ui.confirm}
              </Button>
            </Group>
          </Stack>
        </form>
      </Modal>
    </>
  );
};

export default InputDialog;
