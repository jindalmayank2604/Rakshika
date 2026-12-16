import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';
import fs from 'node:fs';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  const pfxPath = env.VITE_HTTPS_PFX_PATH;
  const https = pfxPath && fs.existsSync(pfxPath)
    ? { pfx: fs.readFileSync(pfxPath), passphrase: env.VITE_HTTPS_PFX_PASSPHRASE }
    : undefined;

  return {
    base: env.VERCEL ? '/' : '/Rakshika/',
    plugins: [react()],

    optimizeDeps: {
      exclude: ['maplibre-gl']
    },

    server: {
      port: 5173,
      host: true,
      https
    }
  };
});
