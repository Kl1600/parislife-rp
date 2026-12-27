import React from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { Box, createStyles, Group } from '@mantine/core';
import ReactMarkdown from 'react-markdown';
import ScaleFade from '../../transitions/ScaleFade';
import remarkGfm from 'remark-gfm';
import type { TextUiPosition, TextUiProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';

const useStyles = createStyles((theme, params: { position?: TextUiPosition }) => ({
  wrapper: {
    height: '100%',
    width: '100%',
    position: 'absolute',
    display: 'flex',
    alignItems:
      params.position === 'top-center' ? 'flex-start' :
        params.position === 'bottom-center' ? 'flex-end' : 'center',
    justifyContent:
      params.position === 'right-center' ? 'flex-end' :
        params.position === 'left-center' ? 'flex-start' : 'center',
    padding: '0.2%',
    pointerEvents: 'none',
    boxSizing: 'border-box',
  },
  container: {
    backgroundColor: 'rgba(12, 12, 12, 0.75)',
    border: '1px solid rgba(255, 255, 255, 0.06)',
    borderLeft: '2px solid var(--ox-textui-border, #84cc16)',
    borderRadius: '4px',
    boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)',
    display: 'flex',
    alignItems: 'center',
    gap: '16px',
    padding: '12px 20px',
    pointerEvents: 'auto',
    background: 'linear-gradient(90deg, rgba(12, 12, 12, 0.85) 0%, rgba(20, 20, 20, 0.75) 100%)',
    color: '#ffffff',
    fontFamily: 'Oswald, sans-serif',
    textTransform: 'uppercase',
    letterSpacing: '1px',
    fontWeight: 600,
    fontSize: '20px',
    maxWidth: '90vw',
    wordWrap: 'break-word',
    boxSizing: 'border-box',
    lineHeight: 1.5,
  },
  separator: {
    width: '1px',
    height: '24px',
    backgroundColor: 'rgba(255, 255, 255, 0.15)',
  },
}));

const TextUI: React.FC = () => {
  const [data, setData] = React.useState<TextUiProps>({
    text: '',
    position: 'right-center',
  });
  const [visible, setVisible] = React.useState(false);
  const { classes } = useStyles({ position: data.position });

  useNuiEvent<TextUiProps>('textUi', (data) => {
    if (!data.position) data.position = 'right-center'; // Default right position
    setData(data);
    setVisible(true);
  });

  useNuiEvent('textUiHide', () => setVisible(false));

  return (
    <>
      <Box className={classes.wrapper}>
        <ScaleFade visible={visible}>
          <Box style={data.style} className={classes.container}>
            {data.icon && (
              <>
                <LibIcon
                  icon={data.icon}
                  fixedWidth
                  size="lg"
                  animation={data.iconAnimation}
                  style={{
                    color: data.iconColor || 'var(--ox-primary, #84cc16)',
                    alignSelf: !data.alignIcon || data.alignIcon === 'center' ? 'center' : 'start',
                    fontSize: '20px'
                  }}
                />
                <div className={classes.separator} />
              </>
            )}
            <ReactMarkdown components={MarkdownComponents} remarkPlugins={[remarkGfm]}>
              {data.text}
            </ReactMarkdown>
          </Box>
        </ScaleFade>
      </Box>
    </>
  );
};

export default TextUI;
