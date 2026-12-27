import { Box, createStyles } from '@mantine/core';
import { useEffect, useState } from 'react';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { fetchNui } from '../../../utils/fetchNui';
import { isIconUrl } from '../../../utils/isIconUrl';
import ScaleFade from '../../../transitions/ScaleFade';
import type { RadialMenuItem } from '../../../typings';
import { useLocales } from '../../../providers/LocaleProvider';
import LibIcon from '../../../components/LibIcon';

const useStyles = createStyles((theme) => ({
  wrapper: {
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    minHeight: '100vh',
  },
  menu: {
    margin: '0 auto',
    position: 'absolute',
    top: '50%',
    right: '10%',
    transform: 'translate(-50%, -50%)',
    width: '400px',
    height: '400px',
    zIndex: 9999,
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
  },
  title: {
    color: '#fff',
    fontSize: '16px',
    fontWeight: 600,
    textTransform: 'uppercase',
    position: 'absolute',
    top: '50%',
    left: '50%',
    transform: 'translate(-50%, -50%)',
    textAlign: 'center',
    pointerEvents: 'none',
    textShadow: '0 0 4px rgba(0,0,0,0.8)',
    maxWidth: 150,
    zIndex: 2,
  },
  btn: {
    position: 'absolute',
    left: 0,
    listStyle: 'none',
    transformOrigin: '200px', // Half of width/height
    transform: `rotate(calc(360deg / var(--count) * var(--i) + 90deg))`,
    width: 60,
    height: 60,
    top: 'calc(50% - 30px)',
  },
  iconAnchor: {
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'rgba(12, 12, 12, 0.85)',
    width: '60px',
    height: '60px',
    borderRadius: '8px',
    fontSize: '15px',
    boxShadow: '0 4px 12px rgba(0, 0, 0, 0.3)',
    cursor: 'pointer',
    border: '1px solid rgba(255, 255, 255, 0.1)',
    transition: 'all 0.2s cubic-bezier(.25, .8, .25, 1)',
    transform: `rotate(calc((360deg / var(--count) * var(--i) + 90deg) * -1))`,

    '&:hover': {
      backgroundColor: 'var(--ox-list-active-bg, rgba(132, 204, 22, 0.15))',
      borderColor: 'var(--ox-radial-active, #84cc16)',
      boxShadow: '0 0 15px var(--ox-progress-glow, rgba(132, 204, 22, 0.2))',
      transform: `rotate(calc((360deg / var(--count) * var(--i) + 90deg) * -1)) scale(1.1)`,
      color: '#fff',
    },
  },
}));


const PAGE_ITEMS = 8;

const RadialMenu: React.FC = () => {
  const { classes } = useStyles();
  const { locale } = useLocales();
  const [visible, setVisible] = useState(false);
  const [menuItems, setMenuItems] = useState<RadialMenuItem[]>([]);
  const [menu, setMenu] = useState<{ items: RadialMenuItem[]; sub?: boolean; page: number }>({
    items: [],
    sub: false,
    page: 1,
  });
  const [label, setLabel] = useState<string>('');

  const changePage = async (increment?: boolean) => {
    setVisible(false);

    const didTransition: boolean = await fetchNui('radialTransition');

    if (!didTransition) return;

    setVisible(true);
    setMenu({ ...menu, page: increment ? menu.page + 1 : menu.page - 1 });
  };

  useEffect(() => {
    if (!visible) return;

    const keyHandler = async (e: KeyboardEvent) => {
      if (['Escape'].includes(e.code)) {
        if (menu.page > 1) await changePage();
        else if (menu.sub) fetchNui('radialBack');
        else {
          setVisible(false);
          fetchNui('radialClose');
        }
      }
    };

    window.addEventListener('keydown', keyHandler);

    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible, menu]);

  useEffect(() => {
    if (menu.items.length <= PAGE_ITEMS) return setMenuItems(menu.items);
    const items = menu.items.slice(
      PAGE_ITEMS * (menu.page - 1) - (menu.page - 1),
      PAGE_ITEMS * menu.page - menu.page + 1
    );
    if (PAGE_ITEMS * menu.page - menu.page + 1 < menu.items.length) {
      items[items.length - 1] = { icon: 'ellipsis-h', label: locale.ui.more, isMore: true };
    }
    setMenuItems(items);
  }, [menu.items, menu.page]);

  useNuiEvent('openRadialMenu', async (data: { items: RadialMenuItem[]; sub?: boolean; option?: string } | false) => {
    if (!data) return setVisible(false);
    let initialPage = 1;
    if (data.option) {
      data.items.findIndex(
        (item, index) => item.menu == data.option && (initialPage = Math.floor(index / PAGE_ITEMS) + 1)
      );
    }
    setLabel('')
    setMenu({ ...data, page: initialPage });
    setVisible(true);
  });

  useNuiEvent('refreshItems', (data: RadialMenuItem[]) => {
    setMenu({ ...menu, items: data });
  });

  return (
    <>
      <ScaleFade visible={visible}>
        <Box
          className={classes.wrapper}
          onContextMenu={async (e) => {
            e.preventDefault();
            if (menu.page > 1) await changePage();
            else if (menu.sub) fetchNui('radialBack');
            else {
              setVisible(false);
              fetchNui('radialClose'); // Close on Right Click Context
            }
          }}
        >
          <div className={classes.menu}>
            {label && <p className={classes.title}>{label}</p>}

            {menuItems.map((item, index) => {
              return (
                <li className={classes.btn} key={index} style={{ '--i': index, '--count': menuItems.length } as any}
                  onMouseEnter={() => setLabel(item.label)}
                  onMouseLeave={() => setLabel('')}
                  onClick={async () => {
                    const clickIndex = menu.page === 1 ? index : PAGE_ITEMS * (menu.page - 1) - (menu.page - 1) + index;
                    if (!item.isMore) fetchNui('radialClick', clickIndex);
                    else {
                      await changePage(true);
                    }
                  }}>
                  <a className={classes.iconAnchor}>
                    {typeof item.icon === 'string' && isIconUrl(item.icon) ? (
                      <img
                        src={item.icon}
                        width={32}
                        height={32}
                        style={{ objectFit: 'contain' }}
                      />
                    ) : (
                      <LibIcon
                        icon={item.icon as IconProp}
                        color={label === item.label ? '#fff' : '#a3a3a3'}
                        fontSize={24}
                        fixedWidth
                      />
                    )}
                  </a>
                </li>
              )
            })}
          </div>
        </Box >
      </ScaleFade>
    </>
  );
};

export default RadialMenu;
