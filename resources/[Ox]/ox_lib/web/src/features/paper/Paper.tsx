import React, { useState, useEffect } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import { AnimatePresence, motion } from 'framer-motion';
import { Box, createStyles, Text } from '@mantine/core';
import paperBg from '../../assets/paper/paper.png';

interface PaperData {
    title?: string;
    description?: string;
}

const useStyles = createStyles((theme) => ({
    wrapper: {
        height: '100%',
        width: '100%',
        position: 'absolute',
        top: 0,
        left: 0,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        pointerEvents: 'none',
        zIndex: 600,
    },
    container: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        pointerEvents: 'auto',
    },
    title: {
        color: '#ffffff',
        fontFamily: 'Oswald, sans-serif',
        fontSize: '26px',
        fontWeight: 600,
        textTransform: 'uppercase',
        letterSpacing: '1px',
        marginBottom: '10px',
        textShadow: '0 2px 4px rgba(0,0,0,0.5)',
    },
    paper: {
        width: '600px',
        height: '180px',
        backgroundImage: `url(${paperBg})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        backgroundPosition: 'center',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '0 40px',
        boxSizing: 'border-box',
        filter: 'drop-shadow(0 10px 15px rgba(0,0,0,0.3))',
        transform: 'rotate(-1deg)', // Slight rotation for realism
    },
    description: {
        color: '#2c2c2c',
        fontFamily: '"Permanent Marker", cursive',
        fontSize: '32px',
        fontWeight: 400, // Permanent Marker is usuallly 400
        textAlign: 'center',
        lineHeight: 1.2,
        transform: 'rotate(1deg)', // Counter-rotate text slightly if needed, or keep it aligned with paper
    }
}));

const Paper: React.FC = () => {
    const [visible, setVisible] = useState(false);
    const [data, setData] = useState<PaperData>({});
    const { classes } = useStyles();

    useNuiEvent('showPaper', (data: PaperData) => {
        setData(data);
        setVisible(true);
    });

    useEffect(() => {
        if (!visible) return;

        const handleKeyDown = (event: KeyboardEvent) => {
            if (event.key === 'Escape') {
                setVisible(false);
                fetchNui('closePaper');
            }
        };

        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    }, [visible]);

    useNuiEvent('hidePaper', () => {
        setVisible(false);
    });

    return (
        <Box className={classes.wrapper}>
            <AnimatePresence>
                {visible && (
                    <motion.div
                        initial={{ opacity: 0, scale: 0.9, y: 20 }}
                        animate={{ opacity: 1, scale: 1, y: 0 }}
                        exit={{ opacity: 0, scale: 0.9, y: 20 }}
                        transition={{ type: 'spring', stiffness: 300, damping: 20 }}
                        className={classes.container}
                    >
                        {data.title && (
                            <Text className={classes.title}>
                                {data.title}
                            </Text>
                        )}
                        <div className={classes.paper}>
                            <Text className={classes.description}>
                                {data.description}
                            </Text>
                        </div>
                    </motion.div>
                )}
            </AnimatePresence>
        </Box>
    );
};

export default Paper;
