// Global design tokens for the Juz Amma kids app
// Single source of truth — every other file reads window.T

window.T = {
  // Palette (palette 1: warm cream + orange/pink/purple)
  c: {
    bg: '#FFF4E6',          // cream
    bgSoft: '#FFF9F0',
    bgDeep: '#F7E5C8',
    surface: '#FFFFFF',

    ink: '#3D2C1E',         // warm dark brown — primary text
    inkSoft: '#7A5C42',
    inkMuted: '#B89A7A',
    line: '#F2DBB6',

    // Brand
    orange: '#FF8B3D',
    orangeDeep: '#E96A12',
    pink: '#FF6F91',
    pinkSoft: '#FFB7C5',
    purple: '#7B5EA7',
    purpleDeep: '#5A3F86',
    mint: '#4ECDC4',
    mintDeep: '#2BAFA5',
    yellow: '#FFC93C',
    yellowDeep: '#E8A916',
    sky: '#5BC8F7',
    coral: '#FF6B6B',
    green: '#6BC95C',
    greenDeep: '#3FA02E',

    // Tajwid
    tajGhunnah: '#E63946',  // nasalization (red)
    tajMadd: '#2EC4B6',     // elongation (teal)
    tajQalqalah: '#F4A261', // echo (orange)
    tajIdgham: '#06A77D',   // green
    tajIkhfa: '#9D4EDD',    // hidden (purple)
  },

  // Themes (mapped via theme key)
  themes: {
    colorful: { bg: '#FFF4E6', surface: '#FFFFFF', ink: '#3D2C1E', primary: '#FF8B3D' },
    pastel:   { bg: '#FFF1F5', surface: '#FFFFFF', ink: '#5B3A52', primary: '#FF6F91' },
    night:    { bg: '#1B1840', surface: '#2A2560', ink: '#FFF4E6', primary: '#FFC93C' },
    ramadhan: { bg: '#0F3B36', surface: '#15524A', ink: '#FFF8DC', primary: '#FFC93C' },
  },

  // Type
  font: {
    display: '"Fredoka", "Baloo 2", system-ui, sans-serif',
    body: '"Nunito", "Quicksand", system-ui, sans-serif',
    arabic: '"Scheherazade New", "Amiri Quran", "Amiri", serif',
  },

  // Radius
  r: { sm: 10, md: 16, lg: 22, xl: 32, pill: 999 },

  // Shadows — chunky, kids-style (offset down, no blur)
  shadow: {
    chunky: (color = '#E96A12') => `0 6px 0 ${color}`,
    chunkyLg: (color = '#E96A12') => `0 8px 0 ${color}`,
    soft: '0 8px 24px rgba(61,44,30,0.10)',
    softLg: '0 14px 30px rgba(61,44,30,0.14)',
    chip: '0 3px 0 rgba(61,44,30,0.10)',
  },
};
