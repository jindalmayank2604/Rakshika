import app from './app.js';
import { initDb } from './config/db.js';
import dotenv from 'dotenv';
import fs from 'node:fs';
import https from 'node:https';
dotenv.config();

const PORT = process.env.PORT || 5000;
const pfxPath = process.env.HTTPS_PFX_PATH;
const tlsOptions = pfxPath && fs.existsSync(pfxPath)
  ? { pfx: fs.readFileSync(pfxPath), passphrase: process.env.HTTPS_PFX_PASSPHRASE }
  : null;
const protocol = tlsOptions ? 'https' : 'http';

// Initialize Database connection and schema
initDb().catch(err => console.error('Database initialization error:', err));

const server = tlsOptions ? https.createServer(tlsOptions, app) : app;

server.listen(PORT, () => {
  console.log(`🛡️ Rakshika Server running securely on port ${PORT}`);
  console.log(`📡 Health endpoint: ${protocol}://localhost:${PORT}/api/health`);
});

