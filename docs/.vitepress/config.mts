import { defineConfig } from 'vitepress'

// https://vitepress.dev/reference/site-config
export default defineConfig({
  title: "Livery Neovim Framework",
  description: "An opinionated Neovim colorscheme development framework.",
  themeConfig: {
    sidebar: [
      {
        text: 'Examples',
        items: [
          { text: 'About Livery', link: '/about' },
          { text: 'Framework Installation', link: '/installation' }
        ]
      }
    ],

    socialLinks: [
      { icon: 'github', link: 'https://github.com/duckifo/livery' }
    ]
  }
})
