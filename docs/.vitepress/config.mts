import { defineConfig } from 'vitepress'

// https://vitepress.dev/reference/site-config
export default defineConfig({
  title: "Livery Neovim Framework",
  description: "An opinionated Neovim colorscheme development framework.",

  themeConfig: {
    sidebar: [
      {
        text: 'Introduction',
        items: [
          { text: 'About Livery', link: '/about' },
        ]
      },
      {
        text: "Tutorial", 
        items: [
          { text: 'First Look', link: '/first-look' },
          { text: 'Extend First Look', link: '/extend-first-look' },
        ]
      },
      {
        text: "Usage",
        items: [
          { text: 'Framework Installation', link: '/installation' }
        ]
      }
    ],

    socialLinks: [
      { icon: 'github', link: 'https://github.com/duckifo/livery' }
    ]
  }
})
