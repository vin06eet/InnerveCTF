import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import path from 'path'

// https://vite.dev/config/
export default defineConfig({
  base: '/sherlocked/',
  plugins: [react()],
  resolve: {
    alias: {
      '@': path.resolve(__dirname, '.'),
    },
  },
  define: {
    'process.env': {}, // Polyfill for older libraries
  },
  server: {
    port: 4173,
    host: "0.0.0.0",
    strictPort: true
  }
})
