import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import path from 'path';
import fs from 'node:fs';
import {defineConfig, type Plugin} from 'vite';

/**
 * Vite Plugin: APK MIME Type & Direct Binary Download Headers
 * -----------------------------------------------------------
 * Konfigurasi ini menjamin bahwa server Vite (dev server & preview)
 * menyajikan berkas installer Android dengan header standar industri:
 *
 * 1. Content-Type: 'application/vnd.android.package-archive'
 *    -> Diperlukan oleh Android OS PackageInstaller agar berkas dikenali
 *       sebagai aplikasi Android yang dapat diinstal, bukan teks/octet-stream.
 *
 * 2. Content-Disposition: 'attachment; filename="akk-mobile-v1.apk"'
 *    -> Memastikan browser dan download manager Android mengunduh biner asli
 *       ke folder Unduhan HP tanpa mencoba merendernya di peramban.
 *
 * 3. Content-Transfer-Encoding: 'binary' & Accept-Ranges: 'bytes'
 *    -> Menjamin integritas unduhan biner utuh (14.8 MB) tanpa pemotongan chunk.
 */
function viteApkMimePlugin(): Plugin {
  return {
    name: 'vite-apk-mime-headers',
    configureServer(server) {
      server.middlewares.use((req, res, next) => {
        const url = req.url || '';
        if (url.endsWith('.apk') || url.includes('/downloads/') || url.includes('akk-mobile')) {
          res.setHeader('Content-Type', 'application/vnd.android.package-archive');
          res.setHeader('Content-Disposition', 'attachment; filename="akk-mobile-v1.apk"');
          res.setHeader('Content-Transfer-Encoding', 'binary');
          res.setHeader('Accept-Ranges', 'bytes');
          res.setHeader('Cache-Control', 'public, max-age=3600');
        }
        next();
      });
    },
    configurePreviewServer(server) {
      server.middlewares.use((req, res, next) => {
        const url = req.url || '';
        if (url.endsWith('.apk') || url.includes('/downloads/') || url.includes('akk-mobile')) {
          res.setHeader('Content-Type', 'application/vnd.android.package-archive');
          res.setHeader('Content-Disposition', 'attachment; filename="akk-mobile-v1.apk"');
          res.setHeader('Content-Transfer-Encoding', 'binary');
          res.setHeader('Accept-Ranges', 'bytes');
        }
        next();
      });
    }
  };
}

export default defineConfig(() => {
  const buildTarget = process.env.BUILD_TARGET || 'dist';
  const outDir = buildTarget === 'driver' 
    ? 'dist-driver' 
    : (process.env.BUILD_TARGET === 'portal' ? 'dist-portal' : 'dist');

  return {
    plugins: [react(), tailwindcss(), viteApkMimePlugin(), ...(process.env.AKK_BUNDLE_AUDIT ? [{name:'akk-bundle-audit',generateBundle(_options:any,bundle:any){fs.writeFileSync(process.env.AKK_BUNDLE_AUDIT!,JSON.stringify(Object.values(bundle).filter((b:any)=>b.type==='chunk').map((b:any)=>({file:b.fileName,entry:b.isEntry,modules:Object.entries(b.modules).map(([id,m]:any)=>({id,size:m.renderedLength}))})),null,2));}}] : [])],
    build: {
      outDir,
      emptyOutDir: true,
      manifest: true,
      // Let Vite derive chunks from the actual import graph. Forced vendor
      // buckets can introduce cycles between React, Recharts and their shared
      // dependencies, especially when lazy-loaded Finance routes are built.
    },
    define: {
      'import.meta.env.VITE_BUILD_TARGET': JSON.stringify(buildTarget),
    },
    resolve: {
      dedupe: ['react', 'react-dom', 'react/jsx-runtime', 'react/jsx-dev-runtime'],
      alias: {
        '@': path.resolve(import.meta.dirname || '.'),
      },
    },
    optimizeDeps: {
      entries: ['index.html', 'src/utils/tabLoaders.ts'],
      holdUntilCrawlEnd: true,
      include: [
        'react',
        'react-dom',
        'react-dom/client',
        'react/jsx-dev-runtime',
        'react/jsx-runtime',
        'react-is',
        'lucide-react',
        'recharts',
        'motion',
        'motion/react',
        '@vis.gl/react-google-maps',
        'reactflow',
        'firebase/app',
        'firebase/auth',
        'leaflet',
        'leaflet.markercluster',
        'xlsx',
        'jspdf',
        'html2canvas-pro',
        'react-to-print',
        'date-fns',
        'three',
        'three/examples/jsm/controls/OrbitControls.js',
        'three/examples/jsm/environments/RoomEnvironment.js',
        'three/examples/jsm/lights/RectAreaLightUniformsLib.js',
      ],
      exclude: ['onnxruntime-web'],
    },
    server: {
      // HMR is disabled in AI Studio via DISABLE_HMR env var or K_SERVICE.
      hmr: process.env.DISABLE_HMR !== 'true' && !process.env.K_SERVICE,
      ws: (process.env.DISABLE_HMR === 'true' || Boolean(process.env.K_SERVICE)) ? (false as const) : undefined,
      watch: (process.env.DISABLE_HMR === 'true' || Boolean(process.env.K_SERVICE)) ? null : {},
    },
  };
});
