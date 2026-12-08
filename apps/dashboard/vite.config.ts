import { sveltekit } from '@sveltejs/kit/vite';
import adapter from '@sveltejs/adapter-cloudflare';
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';
import { defineConfig } from 'vite';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
  plugins: [tailwindcss(), sveltekit({
    preprocess: vitePreprocess(),
    adapter: adapter({
      routes: {
        include: ['/*'],
        exclude: ['/<all>']
      }
    }),
    alias: {
      $lib: './src/lib'
    }
  })],
  environments: {
    ssr: {
      // Share Kit's Redirect and HttpError classes with the SSR runtime.
      optimizeDeps: { exclude: ['@sveltejs/kit'] }
    }
  },
  server: {
    port: 3001,
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true
      }
    }
  }
});
