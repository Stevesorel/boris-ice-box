const multer = require('multer');
const path = require('path');
const sharp = require('sharp');
const fs = require('fs');

const storage = multer.memoryStorage();

const upload = multer({
  storage,
  limits: { fileSize: 15 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowed = /jpeg|jpg|png|gif|webp/;
    const ext = allowed.test(path.extname(file.originalname).toLowerCase());
    if (ext) return cb(null, true);
    cb(new Error('Seules les images sont autorisées'));
  }
});

const compressImages = async (req, res, next) => {
  if (!req.files || req.files.length === 0) return next();

  const uploadDir = path.join(__dirname, '..', 'uploads');
  if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

  try {
    for (const file of req.files) {
      const uniqueName = Date.now() + '-' + Math.round(Math.random() * 1E9) + '.webp';
      const outputPath = path.join(uploadDir, uniqueName);

      // Stratégie progressive pour atteindre ~20 KB
      let quality = 50;
      let width = 600;
      let result;

      // Première tentative
      result = await sharp(file.buffer)
        .resize(width, width, { fit: 'inside', withoutEnlargement: true })
        .webp({ quality })
        .toBuffer();

      // Si > 30 KB, réduire la qualité
      if (result.length > 30000) {
        quality = 30;
        width = 500;
        result = await sharp(file.buffer)
          .resize(width, width, { fit: 'inside', withoutEnlargement: true })
          .webp({ quality })
          .toBuffer();
      }

      // Si encore > 30 KB, réduire encore
      if (result.length > 30000) {
        quality = 20;
        width = 400;
        result = await sharp(file.buffer)
          .resize(width, width, { fit: 'inside', withoutEnlargement: true })
          .webp({ quality })
          .toBuffer();
      }

      // Si toujours > 30 KB, forcer à 15% qualité
      if (result.length > 30000) {
        result = await sharp(file.buffer)
          .resize(300, 300, { fit: 'inside', withoutEnlargement: true })
          .webp({ quality: 15 })
          .toBuffer();
      }

      fs.writeFileSync(outputPath, result);

      const finalSize = fs.statSync(outputPath).size;
      console.log(`📸 ${file.originalname} → ${(finalSize / 1024).toFixed(1)} KB`);

      file.filename = uniqueName;
      file.path = outputPath;
      file.destination = uploadDir;
      file.size = finalSize;
      file.mimetype = 'image/webp';
    }

    next();
  } catch (error) {
    console.error('Erreur compression:', error);
    next(error);
  }
};

module.exports = { upload, compressImages };