import { IColorInput } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import { ColorInput, Box, Text } from '@mantine/core';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  row: IColorInput;
  index: number;
  control: Control<FormValues>;
}

const ColorField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    defaultValue: props.row.default,
    rules: { required: props.row.required },
  });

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
      <ColorInput
        withEyeDropper={false}
        value={controller.field.value}
        name={controller.field.name}
        ref={controller.field.ref}
        onBlur={controller.field.onBlur}
        onChange={controller.field.onChange}
        label={props.row.label}
        disabled={props.row.disabled}
        defaultValue={props.row.default}
        format={props.row.format}
        withAsterisk={props.row.required}
        icon={props.row.icon && <LibIcon icon={props.row.icon} fixedWidth />}
      />
    </Box>
  );
};

export default ColorField;
