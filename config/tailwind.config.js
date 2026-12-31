const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}',
    './app/components/**/*.{rb,erb}'
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter var', ...defaultTheme.fontFamily.sans],
      },
      colors: {
        lagoon: {
          50: '#edf6f9', 100: '#d8ebef', 200: '#b2dad9', 300: '#83c5be', 400: '#4ba39f',
          500: '#1f8588', 600: '#0a757e', 700: '#006d77', 800: '#04545d', 900: '#073b42'
        },
        coral: { 50: '#fff6f2', 100: '#ffe9e0', 200: '#ffddd2', 300: '#efb9a3', 400: '#e29578', 500: '#cc7353', 600: '#ad5538', 700: '#8d4229' }
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
  ]
}
