import { AnimatePresence, motion } from 'framer-motion';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { Box, createStyles, Flex, Stack, Text } from '@mantine/core';
import { useEffect, useState } from 'react';
import { ContextMenuProps } from '../../../typings';
import ContextButton from './components/ContextButton';
import { fetchNui } from '../../../utils/fetchNui';
import ReactMarkdown from 'react-markdown';
import HeaderButton from './components/HeaderButton';
import MarkdownComponents from '../../../config/MarkdownComponents';

const openMenu = (id: string | undefined) => {
  fetchNui<ContextMenuProps>('openContext', { id: id, back: true });
};

const useStyles = createStyles((theme) => ({
  container: {
    position: 'absolute',
    top: '15%',
    right: '12%',
    width: 320,
    maxHeight: '650px',
    display: 'flex',
    flexDirection: 'column',
    backgroundColor: 'rgba(12, 12, 12, 0.75)',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    borderLeft: '2px solid var(--ox-progress-glow, rgba(132, 204, 22, 0.5))',
    borderRadius: 4,
    boxShadow: '30px 30px 80px rgba(0, 0, 0, 0.6), inset 0 0 0 1px rgba(255, 255, 255, 0.03)',
    zIndex: 1000,
    overflow: 'hidden',
    fontFamily: 'Outfit, sans-serif',
  },
  header: {
    padding: '24px 24px 12px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 12,
    flexShrink: 0,
    background: 'linear-gradient(180deg, var(--ox-input-focus-bg, rgba(132, 204, 22, 0.02)) 0%, transparent 100%)',
  },
  titleContainer: {
    flex: 1,
    overflow: 'hidden',
  },
  titleText: {
    color: '#ffffff',
    fontSize: 22,
    fontWeight: 800,
    letterSpacing: '-0.03em',
    whiteSpace: 'nowrap',
    textOverflow: 'ellipsis',
    overflow: 'hidden',
    fontFamily: 'Outfit, sans-serif',
    textShadow: '0 0 30px var(--ox-progress-glow, rgba(132, 204, 22, 0.2))',
  },
  buttonsContainer: {
    flex: 1,
    overflowY: 'auto',
    backgroundColor: 'transparent',
    padding: '0 16px 20px 16px',
    '&::-webkit-scrollbar': {
      width: 4,
    },
    '&::-webkit-scrollbar-thumb': {
      background: 'linear-gradient(to bottom, var(--ox-progress-color, #84cc16), var(--ox-input-active-label, #4d7c0f))',
      borderRadius: 4,
    },
    '&::-webkit-scrollbar-track': {
      backgroundColor: 'rgba(255,255,255,0.02)',
    },
  },
  buttonsFlexWrapper: {
    gap: 8,
  },
}));

const ContextMenu: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = useState(false);
  const [contextMenu, setContextMenu] = useState<ContextMenuProps>({
    title: '',
    options: { '': { description: '', metadata: [] } },
  });

  const closeContext = () => {
    if (contextMenu.canClose === false) return;
    setVisible(false);
    fetchNui('closeContext');
  };

  useEffect(() => {
    if (!visible) return;

    const keyHandler = (e: KeyboardEvent) => {
      if (['Escape'].includes(e.code)) closeContext();
    };

    window.addEventListener('keydown', keyHandler);

    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible]);

  useNuiEvent('hideContext', () => setVisible(false));

  useNuiEvent<ContextMenuProps>('showContext', async (data) => {
    if (visible) {
      setVisible(false);
      await new Promise((resolve) => setTimeout(resolve, 100));
    }
    setContextMenu(data);
    setVisible(true);
  });

  return (
    <AnimatePresence>
      {visible && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          transition={{ duration: 0.1 }}
        >
          <Box className={classes.container}>
            <Flex className={classes.header}>
              {contextMenu.menu && (
                <HeaderButton icon="chevron-left" iconSize={16} handleClick={() => openMenu(contextMenu.menu)} />
              )}
              <Box className={classes.titleContainer}>
                <Text className={classes.titleText}>
                  <ReactMarkdown components={MarkdownComponents}>{contextMenu.title}</ReactMarkdown>
                </Text>
              </Box>
              <HeaderButton icon="xmark" canClose={contextMenu.canClose} iconSize={14} handleClick={closeContext} />
            </Flex>
            <Box className={classes.buttonsContainer}>
              <Stack className={classes.buttonsFlexWrapper}>
                {Object.entries(contextMenu.options).map((option, index) => (
                  <ContextButton option={option} key={`context-item-${index}`} />
                ))}
              </Stack>
            </Box>
          </Box>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export default ContextMenu;
