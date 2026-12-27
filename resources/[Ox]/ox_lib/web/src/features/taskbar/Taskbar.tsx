import React, { useState } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { AnimatePresence, motion } from 'framer-motion';
import { Box, createStyles, Text } from '@mantine/core';
import { TextUiPosition } from '../../typings';

interface TaskbarData {
    title?: string;
    description?: string;
    position?: TextUiPosition;
}

const useStyles = createStyles((theme, params: { position?: TextUiPosition }) => ({
    wrapper: {
        height: '100%',
        width: '100%',
        position: 'absolute',
        top: 0,
        left: 0,
        display: 'flex',
        alignItems:
            params.position === 'top-center' ? 'flex-start' :
                params.position === 'bottom-center' ? 'flex-end' : 'center',
        justifyContent:
            params.position === 'right-center' ? 'flex-end' :
                params.position === 'left-center' ? 'flex-start' : 'center',
        padding: '50px',
        pointerEvents: 'none',
        boxSizing: 'border-box',
        zIndex: 500,
    },
    contentContainer: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        width: 'auto',
        maxWidth: '450px',
        pointerEvents: 'auto',
        gap: '2px',
    },
    // Box Shared Styles (only for description now)
    descriptionContainer: {
        backgroundColor: 'rgba(12, 12, 12, 0.75)',
        border: '1px solid rgba(255, 255, 255, 0.06)',
        borderRadius: '4px',
        boxShadow: '0 4px 20px rgba(0, 0, 0, 0.4)',
        textAlign: 'center',
        width: '100%',
        padding: '16px 24px',
    },
    titleContainer: {
        padding: '8px 24px',
        marginBottom: '4px',
    },
    titleText: {
        color: 'var(--ox-primary, #84cc16)', // Accent color
        fontFamily: 'Oswald, sans-serif',
        fontSize: '24px',
        fontWeight: 700,
        textTransform: 'uppercase',
        letterSpacing: '1px',
        lineHeight: 1,
        textShadow: '0 0 15px rgba(132, 204, 22, 0.4)', // Subtle glow
    },
    separatorContainer: {
        width: '100%',
        height: '12px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        position: 'relative',
    },
    separatorLine: {
        flex: 1,
        height: '2px',
        backgroundColor: 'rgba(255, 255, 255, 0.15)',
    },
    separatorAccent: {
        width: '60%',
        height: '4px',
        backgroundColor: 'var(--ox-primary, #84cc16)',
        borderRadius: '2px',
        boxShadow: '0 0 10px rgba(132, 204, 22, 0.4)',
        zIndex: 2,
    },
    descriptionText: {
        color: '#e5e5e5',
        fontFamily: 'Outfit, sans-serif',
        fontSize: '16px',
        fontWeight: 500,
        lineHeight: 1.4,
    },
}));

const Taskbar: React.FC = () => {
    const [visible, setVisible] = useState(false);
    const [data, setData] = useState<TaskbarData>({});
    const { classes } = useStyles({ position: data.position || 'top-center' });

    useNuiEvent('showTaskbar', (data: TaskbarData) => {
        if (!data.position) data.position = 'top-center';
        setData(data);
        setVisible(true);
    });

    useNuiEvent('hideTaskbar', () => {
        setVisible(false);
    });

    return (
        <Box className={classes.wrapper}>
            <AnimatePresence>
                {visible && (
                    <motion.div
                        initial={{ opacity: 0, y: -15 }}
                        animate={{ opacity: 1, y: 0 }}
                        exit={{ opacity: 0, y: -15 }}
                        transition={{ type: 'spring', stiffness: 400, damping: 25 }}
                        className={classes.contentContainer}
                    >
                        {/* Title Section - No Background, Accent Color */}
                        {data.title && (
                            <Box className={classes.titleContainer}>
                                <Text className={classes.titleText}>
                                    {data.title}
                                </Text>
                            </Box>
                        )}

                        {/* Separator Line */}
                        <div className={classes.separatorContainer}>
                            <div className={classes.separatorLine} />
                            <div className={classes.separatorAccent} />
                            <div className={classes.separatorLine} />
                        </div>

                        {/* Description Section - Dark Box */}
                        {data.description && (
                            <Box className={classes.descriptionContainer}>
                                <Text className={classes.descriptionText}>
                                    {data.description}
                                </Text>
                            </Box>
                        )}
                    </motion.div>
                )}
            </AnimatePresence>
        </Box>
    );
};

export default Taskbar;
