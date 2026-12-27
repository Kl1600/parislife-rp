import { Box, createStyles, Text } from '@mantine/core';
import React from 'react';

interface Props {
  title: string;
}

const useStyles = createStyles((theme) => ({
  header: {
    padding: '16px 20px',
    borderBottom: '1px solid rgba(255, 255, 255, 0.28)',
    marginBottom: 8,
    display: 'flex',
    alignItems: 'center',
    background: 'linear-gradient(to right, rgba(51, 53, 54, 0.75), transparent)',
  },
  title: {
    fontFamily: 'Outfit, sans-serif',
    fontSize: 18,
    fontWeight: 700,
    color: '#ffffff',
    letterSpacing: '-0.02em',
    textShadow: '0 2px 10px rgba(0,0,0,0.5)',
  }
}));

const Header: React.FC<Props> = ({ title }) => {
  const { classes } = useStyles();

  return (
    <Box className={classes.header}>
      <Text className={classes.title}>{title}</Text>
    </Box>
  );
};

export default React.memo(Header);
