import { Button, createStyles, Group, HoverCard, Image, Progress, Stack, Text } from '@mantine/core';
import ReactMarkdown from 'react-markdown';
import { ContextMenuProps, Option } from '../../../../typings';
import { fetchNui } from '../../../../utils/fetchNui';
import { isIconUrl } from '../../../../utils/isIconUrl';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import MarkdownComponents from '../../../../config/MarkdownComponents';
import LibIcon from '../../../../components/LibIcon';

const openMenu = (id: string | undefined) => {
  fetchNui<ContextMenuProps>('openContext', { id: id, back: false });
};

const clickContext = (id: string) => {
  fetchNui('clickContext', id);
};

const useStyles = createStyles((theme, params: { disabled?: boolean; readOnly?: boolean }) => ({
  button: {
    height: 'fit-content',
    minHeight: 46,
    width: '100%',
    padding: '10px 16px',
    backgroundColor: 'rgba(255, 255, 255, 0.04)',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    boxShadow: '0 4px 6px rgba(0, 0, 0, 0.1)',
    borderRadius: 4,
    position: 'relative',
    overflow: 'hidden',
    transition: 'all 0.2s ease-in-out',

    '&:disabled': {
      backgroundColor: 'rgba(255, 0, 0, 0.1) !important',
      borderColor: 'rgba(220, 38, 38, 0.3) !important',
      color: 'rgba(255, 255, 255, 0.5) !important',
      cursor: 'not-allowed',
    },

    '&::before': {
      content: '""',
      position: 'absolute',
      left: 0,
      top: '50%',
      transform: 'translateY(-50%)',
      height: '60%',
      width: '3px',
      backgroundColor: 'var(--ox-progress-color, #84cc16)',
      boxShadow: '0 0 15px var(--ox-progress-glow, #84cc16), 0 0 5px var(--ox-progress-glow, #84cc16)',
      borderRadius: '10px',
      opacity: 0,
      transition: 'opacity 0.3s cubic-bezier(0.37, 1.95, 0.66, 0.56)',
    },

    '&::after': {
      content: '""',
      position: 'absolute',
      left: 0,
      top: 0,
      height: '100%',
      width: '100%',
      background: 'linear-gradient(90deg, var(--ox-list-active-bg, rgba(132, 204, 22, 0.15)) 0%, transparent 100%)',
      opacity: 0,
      transition: 'opacity 0.3s ease-in-out',
      zIndex: -1,
    },

    '&:hover': {
      backgroundColor: 'rgba(255, 255, 255, 0.01)',
      cursor: params.readOnly ? 'default' : 'pointer',
      '&::before': {
        opacity: params.readOnly ? 0 : 1,
      },
      '&::after': {
        opacity: params.readOnly ? 0 : 1,
      },
    },

    '&:hover .mantine-Text-root': {
      color: params.readOnly ? undefined : 'var(--ox-progress-color, #84cc16)',
    },

    '&:active': {
      transform: params.readOnly ? 'none' : 'scale(0.99)',
    },
  },

  iconImage: {
    maxWidth: '22px',
    filter: 'grayscale(100%)',
    transition: 'all 0.2s',
    zIndex: 1,
  },

  label: {
    width: '100%',
    color: params.disabled ? '#555' : '#888',
    whiteSpace: 'pre-wrap',
    fontSize: 15,
    fontWeight: 500,
    fontFamily: 'Outfit, sans-serif',
    transition: 'color 0.3s ease-in-out',
    zIndex: 1,
  },

  description: {
    color: params.disabled ? '#444' : '#666',
    fontSize: 12,
    marginTop: 2,
    lineHeight: 1.4,
    fontFamily: 'Outfit, sans-serif',
    zIndex: 1,
  },

  dropdown: {
    padding: 16,
    color: '#ffffff',
    fontSize: 14,
    maxWidth: 280,
    width: 'fit-content',
    backgroundColor: 'rgba(30, 30, 35, 0.6)',
    border: '1px solid rgba(255, 255, 255, 0.1)',
    borderRadius: 4,
    fontFamily: 'Outfit, sans-serif',
    boxShadow: '0 20px 50px rgba(0, 0, 0, 0.4)',
    zIndex: 2000,
    transform: 'perspective(1000px) rotateY(-5deg)',
    transformStyle: 'preserve-3d',
  },
  buttonStack: {
    gap: 4,
    flex: '1',
  },
  buttonGroup: {
    gap: 12,
    flexWrap: 'nowrap',
  },
  buttonIconContainer: {
    width: 25,
    height: 25,
    justifyContent: 'center',
    alignItems: 'center',
  },
  buttonTitleText: {
    overflowWrap: 'break-word',
  },
  buttonArrowContainer: {
    justifyContent: 'center',
    alignItems: 'center',
    width: 25,
    height: 25,
  },
}));

const ContextButton: React.FC<{
  option: [string, Option];
}> = ({ option }) => {
  const button = option[1];
  const buttonKey = option[0];
  const { classes } = useStyles({ disabled: button.disabled, readOnly: button.readOnly });

  return (
    <>
      <HoverCard
        position="right-start"
        disabled={button.disabled || !(button.metadata || button.image)}
        openDelay={100}
        offset={20}
        withinPortal
        zIndex={2000}
      >
        <HoverCard.Target>
          <Button
            classNames={{ label: classes.label, root: classes.button }}
            onClick={() =>
              !button.disabled && !button.readOnly
                ? button.menu
                  ? openMenu(button.menu)
                  : clickContext(buttonKey)
                : null
            }
            variant="default"
            disabled={button.disabled}
          >
            <Group position="apart" w="100%" noWrap>
              <Stack className={classes.buttonStack}>
                {(button.title || Number.isNaN(+buttonKey)) && (
                  <Group className={classes.buttonGroup}>
                    {button?.icon && (
                      <Stack className={classes.buttonIconContainer}>
                        {typeof button.icon === 'string' && isIconUrl(button.icon) ? (
                          <img src={button.icon} className={classes.iconImage} alt="Missing img" />
                        ) : (
                          <LibIcon
                            icon={button.icon as IconProp}
                            fixedWidth
                            size="lg"
                            style={{ color: button.iconColor }}
                            animation={button.iconAnimation}
                          />
                        )}
                      </Stack>
                    )}
                    <Text className={classes.buttonTitleText}>
                      <ReactMarkdown components={MarkdownComponents}>{button.title || buttonKey}</ReactMarkdown>
                    </Text>
                  </Group>
                )}
                {button.description && (
                  <Text className={classes.description}>
                    <ReactMarkdown components={MarkdownComponents}>{button.description}</ReactMarkdown>
                  </Text>
                )}
                {button.progress !== undefined && (
                  <Progress value={button.progress} size="sm" color={button.colorScheme || 'lime'} />
                )}
              </Stack>
              {(button.menu || button.arrow) && button.arrow !== false && (
                <Stack className={classes.buttonArrowContainer}>
                  <LibIcon icon="chevron-right" fixedWidth />
                </Stack>
              )}
            </Group>
          </Button>
        </HoverCard.Target>
        <HoverCard.Dropdown className={classes.dropdown}>
          {button.image && <Image src={button.image} />}
          {Array.isArray(button.metadata) ? (
            button.metadata.map(
              (
                metadata: string | { label: string; value?: any; progress?: number; colorScheme?: string },
                index: number
              ) => (
                <>
                  <Text key={`context-metadata-${index}`}>
                    {typeof metadata === 'string' ? `${metadata}` : `${metadata.label}: ${metadata?.value ?? ''}`}
                  </Text>

                  {typeof metadata === 'object' && metadata.progress !== undefined && (
                    <Progress
                      value={metadata.progress}
                      size="sm"
                      color={metadata.colorScheme || button.colorScheme || 'lime'}
                    />
                  )}
                </>
              )
            )
          ) : (
            <>
              {typeof button.metadata === 'object' &&
                Object.entries(button.metadata).map((metadata: { [key: string]: any }, index) => (
                  <Text key={`context-metadata-${index}`}>
                    {metadata[0]}: {metadata[1]}
                  </Text>
                ))}
            </>
          )}
        </HoverCard.Dropdown>
      </HoverCard>
    </>
  );
};

export default ContextButton;
