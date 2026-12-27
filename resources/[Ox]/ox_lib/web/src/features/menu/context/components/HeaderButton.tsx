import { Button, createStyles } from '@mantine/core';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  icon: IconProp;
  canClose?: boolean;
  iconSize: number;
  handleClick: () => void;
}

const useStyles = createStyles((theme, params: { canClose?: boolean }) => ({
  button: {
    borderRadius: 4,
    width: 28,
    height: 28,
    minWidth: 28,
    padding: 0,
    backgroundColor: 'transparent',
    border: '1px solid rgba(255, 255, 255, 0.25)',
    color: '#ffffff',
    transition: 'all 0.2s',
    '&:hover': {
      backgroundColor: params.canClose === false ? 'transparent' : 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.1))',
      borderColor: params.canClose === false ? 'rgba(255, 255, 255, 0.25)' : 'var(--ox-progress-color, #84cc16)',
      color: params.canClose === false ? '#ffffff' : 'var(--ox-progress-color, #84cc16)',
    },
  },
  root: {
    border: 'none',
  },
  label: {
    color: params.canClose === false ? theme.colors.dark[2] : '#e5e5e5',
  },
}));

const HeaderButton: React.FC<Props> = ({ icon, canClose, iconSize, handleClick }) => {
  const { classes } = useStyles({ canClose });

  return (
    <Button
      variant="default"
      className={classes.button}
      classNames={{ label: classes.label, root: classes.root }}
      disabled={canClose === false}
      onClick={handleClick}
    >
      <LibIcon icon={icon} fontSize={iconSize} fixedWidth />
    </Button>
  );
};

export default HeaderButton;
