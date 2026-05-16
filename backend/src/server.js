const express = require('express');
const cors    = require('cors');
const helmet  = require('helmet');
const morgan  = require('morgan');
const rateLimit = require('express-rate-limit');
// require('dotenv').config();
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
const app = express();

// ── Middlewares globaux ──────────────────────
app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ── Rate limiting — anti-bruteforce ──────────
const limiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 100,
  message: { success: false, message: 'Trop de requêtes. Réessaie dans 1 minute.' }
});
app.use('/api/', limiter);

// ── Routes ───────────────────────────────────
// TODO: importer les routes ici
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: '⚡ Boris iBox API is alive',
    version: '1.0.0',
    timestamp: new Date().toISOString()
  });
});

// ── 404 ──────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route introuvable' });
});

// ── Erreurs globales ─────────────────────────
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, message: 'Erreur serveur interne' });
});

// ── Démarrage ────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, async () => {
  console.log(`\n⚡ Boris iBox API démarrée sur http://localhost:${PORT}`);

  // Connexion PostgreSQL
  require('./config/db');

  // Connexion MinIO
  const { initMinio } = require('./config/minio');
  await initMinio();
});
