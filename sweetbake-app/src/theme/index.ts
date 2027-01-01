import { TextStyle } from 'react-native';

export interface TypographyScale {
  display: TextStyle;
  title1: TextStyle;
  title2: TextStyle;
  title3: TextStyle;
  headline: TextStyle;
  body: TextStyle;
  bodyMedium: TextStyle;
  subhead: TextStyle;
  footnote: TextStyle;
  caption: TextStyle;
  overline: TextStyle;
  numeric: TextStyle;
}

export const Typography: TypographyScale = {
  display: {
    fontSize: 30,
    lineHeight: 36,
    fontWeight: '800',
    letterSpacing: -0.6,
  },
  title1: {
    fontSize: 24,
    lineHeight: 30,
    fontWeight: '800',
    letterSpacing: -0.4,
  },
  title2: {
    fontSize: 20,
    lineHeight: 26,
    fontWeight: '700',
    letterSpacing: -0.3,
  },
  title3: {
    fontSize: 17,
    lineHeight: 22,
    fontWeight: '700',
    letterSpacing: -0.2,
  },
  headline: {
    fontSize: 15,
    lineHeight: 20,
    fontWeight: '700',
    letterSpacing: -0.1,
  },
  body: {
    fontSize: 14,
    lineHeight: 20,
    fontWeight: '400',
  },
  bodyMedium: {
    fontSize: 14,
    lineHeight: 20,
    fontWeight: '600',
  },
  subhead: {
    fontSize: 13,
    lineHeight: 18,
    fontWeight: '500',
  },
  footnote: {
    fontSize: 12,
    lineHeight: 16,
    fontWeight: '500',
  },
  caption: {
    fontSize: 11,
    lineHeight: 14,
    fontWeight: '600',
    letterSpacing: 0.2,
  },
  overline: {
    fontSize: 10,
    lineHeight: 13,
    fontWeight: '700',
    letterSpacing: 0.8,
    textTransform: 'uppercase',
  },
  numeric: {
    fontVariant: ['tabular-nums'],
  },
};

export interface ThemePalette {
  colors: {
    // Brand pink & pastel tones
    blushPink: string;
    pastelRose: string;
    deepRose: string;
    roseGold: string;

    // Backgrounds & Surfaces
    background: string;
    card: string;
    surfaceElevated: string;
    cream: string;
    warmIvory: string;
    white: string;

    // Lavender accents
    lavenderLight: string;
    lavenderAccent: string;
    softLilac: string;

    // Status colors
    status: {
      pending: string;
      pendingDark: string;
      baking: string;
      bakingDark: string;
      decorating: string;
      decoratingDark: string;
      delivered: string;
      deliveredDark: string;
    };

    // Text & Borders
    textDark: string;
    textMauve: string;
    textSecondary: string;
    border: string;

    // Liquid Glass & Home Bakery accents (additive — no existing tokens modified)
    glassSurface: string;
    glassBorder: string;
    glassTintActive: string;
    warmCaramel: string;
    deepCocoa: string;
  };
  borderRadius: {
    card: number;
    button: number;
    pill: number;
    input: number;
  };
  typography: TypographyScale;
}

export const Theme: ThemePalette = {
  colors: {
    blushPink: '#FAE4E8',
    pastelRose: '#F4B8C4',
    deepRose: '#DB7093',
    roseGold: '#B76E79',

    background: '#FEFBF6',
    card: '#FFFFFF',
    surfaceElevated: '#FFFFFF',
    cream: '#FEFBF6',
    warmIvory: '#F7F3EC',
    white: '#FFFFFF',

    lavenderLight: '#F0EBF8',
    lavenderAccent: '#C2B2E4',
    softLilac: '#A58CC3',

    status: {
      pending: '#FAD6A5',
      pendingDark: '#C86A1A',
      baking: '#C5E1F5',
      bakingDark: '#2B72A3',
      decorating: '#E4CDF5',
      decoratingDark: '#7C3AED',
      delivered: '#C8ECD6',
      deliveredDark: '#1E7E34',
    },

    textDark: '#2C2830',
    textMauve: '#5A4858',
    textSecondary: '#8C7D87',
    border: '#F4B8C440',

    glassSurface: 'rgba(255, 255, 255, 0.84)',
    glassBorder: 'rgba(255, 255, 255, 0.92)',
    glassTintActive: 'rgba(219, 112, 147, 0.13)',
    warmCaramel: '#E0C097',
    deepCocoa: '#5C3D2E',
  },
  borderRadius: {
    card: 16,
    button: 14,
    pill: 12,
    input: 12,
  },
  typography: Typography,
};

export const LightTheme = Theme;

