import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
  },
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules')) {
            if (id.includes('react') || id.includes('react-router')) return 'vendor-react';
            if (id.includes('lucide-react')) return 'vendor-icons';
            if (id.includes('@supabase')) return 'vendor-supabase';
            if (id.includes('zod') || id.includes('react-hook-form')) return 'vendor-forms';
          }
          if (id.includes('src/data/sheetCatalogRaw') || id.includes('src/data/seedCatalog')) {
            return 'catalog-data';
          }
          if (id.includes('src/data/lightCatalog')) {
            return 'catalog-light';
          }
        },
      },
    },
  },
});
