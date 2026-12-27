import React, { useState, useRef } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { AnimatePresence, motion } from 'framer-motion';
import { Box, createStyles, Text } from '@mantine/core';
import { TextUiPosition } from '../../typings';

interface TimerData {
    duration?: number; // in milliseconds
    title?: string;
    type?: 'up' | 'down';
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
        padding: '20px',
        pointerEvents: 'none',
        boxSizing: 'border-box',
        zIndex: 400,
    },
    card: {
        backgroundColor: 'rgba(12, 12, 12, 0.75)',
        border: '1px solid rgba(255, 255, 255, 0.06)',
        borderLeft: '2px solid var(--ox-primary, #84cc16)',
        borderRadius: '4px',
        boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)',
        display: 'flex',
        alignItems: 'center',
        gap: '16px',
        padding: '12px 20px',
        pointerEvents: 'auto',
        background: 'linear-gradient(90deg, rgba(12, 12, 12, 0.85) 0%, rgba(20, 20, 20, 0.75) 100%)',
    },
    title: {
        color: 'rgba(255, 255, 255, 0.7)',
        fontFamily: 'Outfit, sans-serif',
        fontSize: '14px',
        fontWeight: 600,
        textTransform: 'uppercase',
        letterSpacing: '0.5px',
        lineHeight: 1,
    },
    separator: {
        width: '1px',
        height: '24px',
        backgroundColor: 'rgba(255, 255, 255, 0.15)',
    },
    time: {
        color: '#ffffff',
        fontFamily: 'Oswald, sans-serif',
        fontSize: '24px', // Significantly smaller than previous 36-48px
        fontWeight: 600,
        lineHeight: 1,
        fontVariantNumeric: 'tabular-nums',
        letterSpacing: '1px',
    },
    timeAccent: {
        color: 'var(--ox-primary, #84cc16)',
        marginRight: '2px', // Slight spacing if we used split colors, but for valid time string sticking to white/primary mix is cleaner.
        // Actually, let's keep time solid color for readability or make the colons dim.
    }
}));

const formatTime = (ms: number) => {
    if (ms < 0) ms = 0;
    const totalSeconds = Math.floor(ms / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    const parts = [];
    if (hours > 0) parts.push(hours.toString().padStart(2, '0'));
    parts.push(minutes.toString().padStart(2, '0'));
    parts.push(seconds.toString().padStart(2, '0'));
    return parts.join(':');
};

const Timer: React.FC = () => {
    const [visible, setVisible] = useState(false);
    const [data, setData] = useState<TimerData>({});
    const [displayTime, setDisplayTime] = useState(0);
    const intervalRef = useRef<number | null>(null);
    const endTimeRef = useRef<number>(0);
    const startTimeRef = useRef<number>(0);
    const { classes } = useStyles({ position: data.position || 'right-center' });

    useNuiEvent('showTimer', (timerData: TimerData) => {
        if (!timerData.position) timerData.position = 'right-center';

        setData(timerData);
        setVisible(true);

        if (intervalRef.current) clearInterval(intervalRef.current);

        const now = Date.now();
        const duration = timerData.duration || 0;

        if (timerData.type === 'up') {
            startTimeRef.current = now;
            setDisplayTime(0);
        } else {
            endTimeRef.current = now + duration;
            setDisplayTime(duration);
        }

        intervalRef.current = window.setInterval(() => {
            const currentTime = Date.now();

            if (timerData.type === 'up') {
                const elapsed = currentTime - startTimeRef.current;
                setDisplayTime(elapsed);
            } else {
                const remaining = endTimeRef.current - currentTime;
                if (remaining <= 0) {
                    setDisplayTime(0);
                    if (intervalRef.current) clearInterval(intervalRef.current);
                } else {
                    setDisplayTime(remaining);
                }
            }
        }, 100);
    });

    useNuiEvent('hideTimer', () => {
        setVisible(false);
        if (intervalRef.current) {
            clearInterval(intervalRef.current);
            intervalRef.current = null;
        }
    });

    return (
        <Box className={classes.wrapper}>
            <AnimatePresence>
                {visible && (
                    <motion.div
                        initial={{ opacity: 0, x: 20 }}
                        animate={{ opacity: 1, x: 0 }}
                        exit={{ opacity: 0, x: 20 }}
                        transition={{ type: 'spring', stiffness: 350, damping: 25 }}
                        className={classes.card}
                    >
                        {data.title && (
                            <>
                                <Text className={classes.title}>
                                    {data.title}
                                </Text>
                                <div className={classes.separator} />
                            </>
                        )}
                        <Text className={classes.time}>
                            {formatTime(displayTime)}
                        </Text>
                    </motion.div>
                )}
            </AnimatePresence>
        </Box>
    );
};

export default Timer;
