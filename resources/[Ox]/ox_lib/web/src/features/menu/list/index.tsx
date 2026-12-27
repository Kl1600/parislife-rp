import { Box, createStyles, Stack, Tooltip } from '@mantine/core';
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import ListItem from './ListItem';
import Header from './Header';
import FocusTrap from 'focus-trap-react';
import { fetchNui } from '../../../utils/fetchNui';
import type { MenuPosition, MenuSettings } from '../../../typings';
import LibIcon from '../../../components/LibIcon';

const useStyles = createStyles((theme, params: { position?: MenuPosition; itemCount: number; selected: number }) => ({
  tooltip: {
    backgroundColor: 'rgba(12, 12, 12, 0.42)',
    color: 'var(--ox-primary, #84cc16)',
    borderRadius: 8,
    border: '1px solid rgba(255, 255, 255, 0.1)',
    maxWidth: 350,
    padding: '8px 12px',
    whiteSpace: 'normal',
    fontFamily: 'Outfit, sans-serif',
    fontSize: 14,
    fontWeight: 500,
    boxShadow: '0 4px 20px rgba(0,0,0,0.5)',
  },

  wrapper: {
    position: 'absolute',
    width: 370,
    display: 'flex',
    flexDirection: 'column',
    fontFamily: 'Outfit, sans-serif',

    ...(params.position === 'top-left' && { top: '5%', left: '2%' }),
    ...(params.position === 'top-right' && { top: '5%', right: '2%' }),
    ...(params.position === 'bottom-left' && { bottom: '5%', left: '2%' }),
    ...(params.position === 'bottom-right' && { bottom: '5%', right: '2%' }),
    ...(!params.position && { top: '5%', right: '2%' }),

    zIndex: 1000,
  },

  menuCard: {
    padding: 0,
    backgroundColor: 'rgba(30, 35, 40, 0.75)',
    borderRadius: 12,
    border: '1px solid rgba(255, 255, 255, 0.08)',
    borderBottom: '4px solid var(--ox-list-active-border, #84cc16)',
    boxShadow: '0 8px 32px rgba(0, 0, 0, 0.5), 0 0 0 1px rgba(255, 255, 255, 0.05) inset',

    transition: 'all 0.3s ease',
    overflow: 'hidden',
  },

  scrollableContent: {
    maxHeight: 500,
    overflowY: 'auto',
    padding: '16px',
    scrollbarWidth: 'none',
    '&::-webkit-scrollbar': {
      width: 0,
      display: 'none',
    },
  },

  scrollIndicator: {
    height: 30,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    background: 'linear-gradient(to top, var(--ox-list-icon-hover-bg, rgba(132, 204, 22, 0.1)), transparent)',
    color: 'var(--ox-primary, #84cc16)',
    fontSize: 14,
    animation: 'pulse 2s infinite',
  }
}));

const ListMenu: React.FC = () => {
  const [menu, setMenu] = useState<MenuSettings>({
    position: 'top-left',
    title: '',
    items: [],
  });
  const [selected, setSelected] = useState(0);
  const [visible, setVisible] = useState(false);
  const [indexStates, setIndexStates] = useState<Record<number, number>>({});
  const [checkedStates, setCheckedStates] = useState<Record<number, boolean>>({});
  const listRefs = useRef<Array<HTMLDivElement | null>>([]);
  const firstRenderRef = useRef(false);
  const { classes } = useStyles({ position: menu.position, itemCount: menu.items.length, selected });

  const closeMenu = (ignoreFetch?: boolean, keyPressed?: string, forceClose?: boolean) => {
    if (menu.canClose === false && !forceClose) return;
    setVisible(false);
    if (!ignoreFetch) fetchNui('closeMenu', keyPressed);
  };

  const moveMenu = (e: React.KeyboardEvent<HTMLDivElement>) => {
    if (firstRenderRef.current) firstRenderRef.current = false;
    switch (e.code) {
      case 'ArrowDown':
        setSelected((selected) => {
          if (selected >= menu.items.length - 1) return (selected = 0);
          return selected + 1;
        });
        break;
      case 'ArrowUp':
        setSelected((selected) => {
          if (selected <= 0) return (selected = menu.items.length - 1);
          return selected - 1;
        });
        break;
      case 'ArrowRight':
        if (Array.isArray(menu.items[selected].values))
          setIndexStates({
            ...indexStates,
            [selected]:
              indexStates[selected] + 1 <= menu.items[selected].values?.length! - 1 ? indexStates[selected] + 1 : 0,
          });
        break;
      case 'ArrowLeft':
        if (Array.isArray(menu.items[selected].values))
          setIndexStates({
            ...indexStates,
            [selected]:
              indexStates[selected] - 1 >= 0 ? indexStates[selected] - 1 : menu.items[selected].values?.length! - 1,
          });

        break;
      case 'Enter':
        if (!menu.items[selected]) return;
        if (menu.items[selected].checked !== undefined && !menu.items[selected].values) {
          return setCheckedStates({
            ...checkedStates,
            [selected]: !checkedStates[selected],
          });
        }
        fetchNui('confirmSelected', [selected, indexStates[selected]]).catch();
        if (menu.items[selected].close === undefined || menu.items[selected].close) setVisible(false);
        break;
    }
  };

  useEffect(() => {
    if (menu.items[selected]?.checked === undefined || firstRenderRef.current) return;
    const timer = setTimeout(() => {
      fetchNui('changeChecked', [selected, checkedStates[selected]]).catch();
    }, 100);
    return () => clearTimeout(timer);
  }, [checkedStates]);

  useEffect(() => {
    if (!menu.items[selected]?.values || firstRenderRef.current) return;
    const timer = setTimeout(() => {
      fetchNui('changeIndex', [selected, indexStates[selected]]).catch();
    }, 100);
    return () => clearTimeout(timer);
  }, [indexStates]);

  useEffect(() => {
    if (!menu.items[selected]) return;
    listRefs.current[selected]?.scrollIntoView({
      block: 'nearest',
      inline: 'start',
    });
    listRefs.current[selected]?.focus({ preventScroll: true });
    const timer = setTimeout(() => {
      fetchNui('changeSelected', [
        selected,
        menu.items[selected].values
          ? indexStates[selected]
          : menu.items[selected].checked
            ? checkedStates[selected]
            : null,
        menu.items[selected].values ? 'isScroll' : menu.items[selected].checked ? 'isCheck' : null,
      ]).catch();
    }, 100);
    return () => clearTimeout(timer);
  }, [selected, menu]);

  useEffect(() => {
    if (!visible) return;

    const keyHandler = (e: KeyboardEvent) => {
      if (['Escape', 'Backspace'].includes(e.code)) closeMenu(false, e.code);
    };

    window.addEventListener('keydown', keyHandler);

    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible]);

  const isValuesObject = useCallback(
    (values?: Array<string | { label: string; description: string }>) => {
      return Array.isArray(values) && typeof values[indexStates[selected]] === 'object';
    },
    [indexStates, selected]
  );

  useNuiEvent('closeMenu', () => closeMenu(true, undefined, true));

  useNuiEvent('setMenu', (data: MenuSettings) => {
    firstRenderRef.current = true;
    if (!data.startItemIndex || data.startItemIndex < 0) data.startItemIndex = 0;
    else if (data.startItemIndex >= data.items.length) data.startItemIndex = data.items.length - 1;
    setSelected(data.startItemIndex);
    if (!data.position) data.position = 'top-left';
    listRefs.current = [];
    setMenu(data);
    setVisible(true);
    const arrayIndexes: { [key: number]: number } = {};
    const checkedIndexes: { [key: number]: boolean } = {};
    for (let i = 0; i < data.items.length; i++) {
      if (Array.isArray(data.items[i].values)) arrayIndexes[i] = (data.items[i].defaultIndex || 1) - 1;
      else if (data.items[i].checked !== undefined) checkedIndexes[i] = data.items[i].checked || false;
    }
    setIndexStates(arrayIndexes);
    setCheckedStates(checkedIndexes);
    listRefs.current[data.startItemIndex]?.focus();
  });

  return (
    <>
      {visible && (
        <Tooltip
          label={
            isValuesObject(menu.items[selected].values)
              ? // @ts-ignore
              menu.items[selected].values[indexStates[selected]].description
              : menu.items[selected].description
          }
          opened={
            isValuesObject(menu.items[selected].values)
              ? // @ts-ignore
              !!menu.items[selected].values[indexStates[selected]].description
              : !!menu.items[selected].description
          }
          transitionDuration={0}
          classNames={{ tooltip: classes.tooltip }}
        >
          {/* Main Wrapper handles Positioning & Perspective */}
          <Box className={classes.wrapper}>
            {/* Menu Card handles Appearance & Tilt */}
            <Box className={classes.menuCard}>
              <Header title={menu.title} />

              <Box onKeyDown={(e: React.KeyboardEvent<HTMLDivElement>) => moveMenu(e)}>
                <FocusTrap active={visible}>
                  <Stack spacing={6} className={classes.scrollableContent}>
                    {menu.items.map((item, index) => (
                      <React.Fragment key={`menu-item-${index}`}>
                        {item.label && (
                          <ListItem
                            index={index}
                            item={item}
                            scrollIndex={indexStates[index]}
                            checked={checkedStates[index]}
                            isActive={index === selected}
                            ref={listRefs}
                          />
                        )}
                      </React.Fragment>
                    ))}
                  </Stack>
                </FocusTrap>
              </Box>

              {menu.items.length > 6 && selected !== menu.items.length - 1 && (
                <Box className={classes.scrollIndicator}>
                  <LibIcon icon="chevron-down" />
                </Box>
              )}
            </Box>
          </Box>
        </Tooltip>
      )}
    </>
  );
};

export default ListMenu;
