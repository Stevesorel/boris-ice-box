/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{vue,js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        'boris-red': '#D62828',
        'boris-red-glow': '#F77F00',
        'boris-dark': '#080808',
        'boris-dark2': '#101010',
        'boris-dark3': '#181818',
        'boris-muted': '#888580',
      },
      fontFamily: {
        'bebas': ['Bebas Neue', 'sans-serif'],
        'outfit': ['Outfit', 'sans-serif'],
      },
      animation: {
        'scroll-left': 'scroll-left 28s linear infinite',
      },
      keyframes: {
        'scroll-left': {
          '0%': { transform: 'translateX(0)' },
          '100%': { transform: 'translateX(-50%)' },
        }
      }
    },
  },
  plugins: [],
}
