const Minio = require('minio');
require('dotenv').config();

const minioClient = new Minio.Client({
  endPoint:  process.env.MINIO_ENDPOINT,
  port:      parseInt(process.env.MINIO_PORT),
  useSSL:    process.env.MINIO_USE_SSL === 'true',
  accessKey: process.env.MINIO_ACCESS_KEY,
  secretKey: process.env.MINIO_SECRET_KEY,
});

// Vérifier et créer le bucket si inexistant
const initMinio = async () => {
  const bucket = process.env.MINIO_BUCKET;
  const exists = await minioClient.bucketExists(bucket);
  if (!exists) {
    await minioClient.makeBucket(bucket, 'us-east-1');
    console.log(`✅ MinIO bucket "${bucket}" créé`);
  } else {
    console.log(`✅ MinIO bucket "${bucket}" connecté`);
  }
};

module.exports = { minioClient, initMinio };
