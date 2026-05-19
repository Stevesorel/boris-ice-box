/**
 * optimize-images.js
 * Cible : ~20KB par image carousel
 *
 * Stratégie adaptive :
 *  - Images lourdes (>500KB) : redimensionnement + compression agressive
 *  - Images moyennes (100-500KB) : compression forte sans resize
 *  - Images légères (<100KB) : compression douce
 *
 * Usage :
 *   node optimize-images.js              → dossier courant
 *   node optimize-images.js . --dry-run  → aperçu sans modifier
 */

import sharp from "sharp";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname  = path.dirname(__filename);

// ─── Configuration ────────────────────────────────────────────────────────────

const DIR     = process.argv[2] && !process.argv[2].startsWith("--") ? process.argv[2] : ".";
const DRY_RUN = process.argv.includes("--dry-run");

const PREFIX = "carousel-";
const START  = 1;
const END    = 30;
const EXT    = ".jpg";

// Largeur max pour les grandes images (px) — adapte selon ton carousel
const MAX_WIDTH = 1280;

// Stratégies selon la taille du fichier original
const STRATEGY = {
  heavy: { // > 500 KB → resize + compression forte
    sizeThreshold: 500 * 1024,
    quality: 70,
    mozjpeg: true,
    resize: true,
  },
  medium: { // 100 KB – 500 KB → compression forte sans resize
    sizeThreshold: 100 * 1024,
    quality: 75,
    mozjpeg: true,
    resize: false,
  },
  light: { // < 100 KB → compression douce
    sizeThreshold: 0,
    quality: 80,
    mozjpeg: true,
    resize: false,
  },
};

// ─── Helpers ──────────────────────────────────────────────────────────────────

function formatSize(bytes) {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

function getStrategy(fileSize) {
  if (fileSize > STRATEGY.heavy.sizeThreshold)  return { name: "heavy",  ...STRATEGY.heavy };
  if (fileSize > STRATEGY.medium.sizeThreshold) return { name: "medium", ...STRATEGY.medium };
  return { name: "light", ...STRATEGY.light };
}

// ─── Optimisation ─────────────────────────────────────────────────────────────

async function optimizeImage(filePath) {
  const originalSize = fs.statSync(filePath).size;
  const strategy = getStrategy(originalSize);

  let pipeline = sharp(filePath);
  const meta = await pipeline.metadata();

  // Redimensionne si l'image est plus large que MAX_WIDTH
  if (strategy.resize && meta.width > MAX_WIDTH) {
    pipeline = pipeline.resize(MAX_WIDTH, null, {
      fit: "inside",
      withoutEnlargement: true,
    });
  }

  // Compression JPEG optimisée
  const optimized = await pipeline
    .jpeg({
      quality: strategy.quality,
      mozjpeg: strategy.mozjpeg,
      chromaSubsampling: "4:2:0",
      trellisQuantisation: true,
      overshootDeringing: true,
      optimiseScans: true,
    })
    .toBuffer();

  const newSize = optimized.length;
  const gain    = originalSize - newSize;
  const percent = ((gain / originalSize) * 100).toFixed(1);

  if (!DRY_RUN && gain > 0) {
    fs.writeFileSync(filePath, optimized);
  }

  return { originalSize, newSize, gain, percent, meta, strategy };
}

// ─── Main ─────────────────────────────────────────────────────────────────────

async function main() {
  console.log(`\n🖼️  Optimisation carousel — cible ~20KB/image`);
  console.log(`📁 Dossier : ${path.resolve(DIR)}`);
  if (DRY_RUN) console.log("👀 Mode DRY-RUN — aucun fichier modifié\n");
  else console.log(`📐 Largeur max : ${MAX_WIDTH}px\n`);

  console.log(
    "  " +
    "Fichier".padEnd(22) +
    "Stratégie".padEnd(10) +
    "Avant".padStart(10) +
    " → " +
    "Après".padStart(10) +
    "  Gain"
  );
  console.log("  " + "─".repeat(68));

  let totalOriginal = 0;
  let totalNew = 0;
  let processed = 0;
  let notFound = 0;

  for (let i = START; i <= END; i++) {
    const filename = `${PREFIX}${i}${EXT}`;
    const filePath = path.join(DIR, filename);

    if (!fs.existsSync(filePath)) {
      notFound++;
      continue;
    }

    try {
      const { originalSize, newSize, gain, percent, strategy } = await optimizeImage(filePath);

      totalOriginal += originalSize;
      totalNew      += gain > 0 ? newSize : originalSize;

      const tag = strategy.name === "heavy"  ? "🔴 heavy"
                : strategy.name === "medium" ? "🟡 mid"
                :                              "🟢 light";

      const sizeAfter = gain > 0 ? newSize : originalSize;

      console.log(
        `  ${filename.padEnd(22)}${tag.padEnd(10)}` +
        `${formatSize(originalSize).padStart(10)} → ${formatSize(sizeAfter).padStart(10)}` +
        `  -${percent}%`
      );

      processed++;
    } catch (err) {
      console.error(`  ❌ ${filename} — ${err.message}`);
    }
  }

  const totalGain    = totalOriginal - totalNew;
  const totalPercent = totalOriginal > 0
    ? ((totalGain / totalOriginal) * 100).toFixed(1) : 0;

  console.log("\n" + "─".repeat(70));
  console.log(`📊 Résumé`);
  console.log(`   Images traitées : ${processed}  |  Introuvables : ${notFound}`);
  console.log(`   Avant           : ${formatSize(totalOriginal)}`);
  console.log(`   Après           : ${formatSize(totalNew)}`);
  console.log(`   Espace gagné    : ${formatSize(totalGain)} (-${totalPercent}%)`);
  if (DRY_RUN) console.log("\n⚠️  Aucun fichier modifié (dry-run)");
  console.log("─".repeat(70) + "\n");
}

main().catch(err => {
  console.error("Erreur fatale :", err);
  process.exit(1);
});