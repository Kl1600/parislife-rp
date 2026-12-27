import { Box, createStyles, Group, Progress, Stack, Text } from '@mantine/core';
import React, { forwardRef } from 'react';
import CustomCheckbox from './CustomCheckbox';
import type { MenuItem } from '../../../typings';
import { isIconUrl } from '../../../utils/isIconUrl';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../components/LibIcon';

interface Props {
  item: MenuItem;
  index: number;
  scrollIndex: number;
  checked: boolean;
  isActive: boolean;
  onMouseEnter?: () => void;
}

const useStyles = createStyles((theme, params: { iconColor?: string; disabled?: boolean; readOnly?: boolean; isActive?: boolean }) => ({
  itemRoot: {
    position: 'relative',
    width: '100%',
    minHeight: 62,
    display: 'flex',
    alignItems: 'center',
    padding: '0 20px',
    boxSizing: 'border-box',
    backgroundColor: params.isActive
      ? 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.15))'
      : 'rgba(255, 255, 255, 0.05)',
    borderRadius: 8,
    border: `1px solid ${params.isActive ? 'var(--ox-list-active-border, #84cc16)' : 'rgba(255, 255, 255, 0.1)'}`,

    transition: 'all 0.2s ease',
    cursor: params.readOnly ? 'default' : 'pointer',
    marginBottom: 8,

    '&:hover': {
      backgroundColor: params.isActive ? 'var(--ox-list-active-hover-bg, rgba(132, 204, 22, 0.25))' : 'rgba(255, 255, 255, 0.1)',
      borderColor: params.isActive ? 'var(--ox-list-active-border, #84cc16)' : 'rgba(255, 255, 255, 0.3)',
      transform: 'translateX(4px)',
    },
    transform: params.isActive ? 'scale(1.02)' : 'none',
    zIndex: params.isActive ? 10 : 1,
    boxShadow: params.isActive ? '0 4px 15px rgba(0,0,0,0.4)' : 'none',

    '&:focus': {
      outline: 'none',
    }
  },

  iconArea: {
    width: 32,
    height: 32,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    marginRight: 16,
    flexShrink: 0,
    borderRadius: 8,
    backgroundColor: 'rgba(0,0,0,0.2)',
    color: params.iconColor || 'rgba(255,255,255,0.6)',
    transition: 'all 0.2s',

    '.mantine-Box-root:hover &': {
      color: 'var(--ox-list-icon-hover-color, #84cc16)',
      backgroundColor: 'var(--ox-list-icon-hover-bg, rgba(132, 204, 22, 0.1))',
    },
  },

  iconImg: {
    width: 22,
    height: 22,
    objectFit: 'contain',
  },
  contentArea: {
    flex: 1,
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'center',
    overflow: 'hidden',
    paddingRight: 12,
  },

  label: {
    color: params.disabled ? '#777' : '#ffffff',
    fontSize: 16,
    fontWeight: 600,
    lineHeight: 1.2,
    fontFamily: 'Outfit, sans-serif',
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },

  subLabel: {
    fontSize: 13,
    color: params.isActive ? 'var(--ox-list-sublabel-active, #a3e635)' : '#94a3b8',
    marginTop: 4,
  },
  actionArea: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'flex-end',
    flexShrink: 0,
    minWidth: 24,
  },

  counterText: {
    fontSize: 14,
    fontWeight: 600,
    color: '#cbd5e1',
    width: 30,
    textAlign: 'center',
  },

  chevron: {
    fontSize: 12,
    color: '#64748b',
  }

}));

const ListItem = forwardRef<Array<HTMLDivElement | null>, Props>(({ item, index, scrollIndex, checked, isActive, onMouseEnter }, ref) => {
  const { classes } = useStyles({
    iconColor: item.iconColor,
    disabled: (item as any).disabled,
    readOnly: (item as any).readOnly,
    isActive
  });

  return (
    <Box
      component="div"
      tabIndex={index}
      className={classes.itemRoot}
      key={`item-${index}`}
      onMouseEnter={onMouseEnter}
      ref={(element: HTMLDivElement) => {
        if (ref)
          // @ts-ignore
          return (ref.current = [...ref.current, element]);
      }}
    >
      {/* 1. Left Icon Area */}
      {item.icon && (
        <div className={classes.iconArea}>
          {typeof item.icon === 'string' && isIconUrl(item.icon) ? (
            <img src={item.icon} alt="icon" className={classes.iconImg} />
          ) : (
            <LibIcon
              icon={item.icon as IconProp}
              fixedWidth
              animation={item.iconAnimation}
              style={{ fontSize: 16 }}
            />
          )}
        </div>
      )}

      {/* 2. Middle Content Area */}
      <div className={classes.contentArea}>
        <Text className={classes.label}>{item.label}</Text>

        {/* Values or Progress Subtext */}
        {Array.isArray(item.values) && (
          <Text className={classes.subLabel}>
            {typeof item.values[scrollIndex] === 'object'
              ? (item.values[scrollIndex] as any).label
              : item.values[scrollIndex]}
          </Text>
        )}
        {item.progress !== undefined && (
          <Text className={classes.subLabel}>{item.progress}%</Text>
        )}
      </div>

      {/* 3. Right Action Area */}
      <div className={classes.actionArea}>
        {item.progress !== undefined ? (
          <Box w={70}>
            <Progress
              value={item.progress}
              color={item.colorScheme || 'lime'}
              size="sm"
              radius="xl"
              styles={{
                root: { backgroundColor: 'rgba(255,255,255,0.1)' },
                bar: { backgroundColor: 'var(--ox-progress-color, #84cc16)' },
                label: { display: 'none' }
              }}
            />
          </Box>
        ) : Array.isArray(item.values) ? (
          <Group spacing={4} noWrap>
            <LibIcon icon="chevron-left" className={classes.chevron} />
            <Text className={classes.counterText}>
              {scrollIndex + 1}/{item.values.length}
            </Text>
            <LibIcon icon="chevron-right" className={classes.chevron} />
          </Group>
        ) : item.checked !== undefined ? (
          <CustomCheckbox checked={checked} />
        ) : (
          null
        )}
      </div>
    </Box>
  );
});

export default React.memo(ListItem);
