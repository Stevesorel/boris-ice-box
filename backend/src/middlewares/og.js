const { Produit } = require('../models');

const ogMiddleware = async (req, res, next) => {
  const userAgent = req.get('User-Agent') || '';

  // Détecter les robots de réseaux sociaux
  const isBot = /facebookexternalhit|Facebot|Twitterbot|WhatsApp|LinkedInBot|Discordbot|TelegramBot|Slackbot/i.test(userAgent);

  // Vérifier si c'est une page produit
  const productMatch = req.path.match(/\/produit\/([a-z0-9-]+)/i);

  if (isBot && productMatch) {
    try {
      const slug = productMatch[1];
      const produit = await Produit.findOne({
        where: { slug, actif: true },
        attributes: ['nom', 'description', 'prix_base', 'image_principale']
      });

      if (produit) {
        const baseUrl = process.env.BASE_URL || 'https://tms-final.duckdns.org';
        const imageUrl = produit.image_principale
          ? `${baseUrl}${produit.image_principale}`
          : `${baseUrl}/images/og-default.jpg`;
        const title = `${produit.nom} - Boris IceBox`;
        const desc = produit.description 
          ? produit.description.substring(0, 160) 
          : `Achetez ${produit.nom} au prix de ${Number(produit.prix_base).toLocaleString('fr-FR')} FCFA. Livraison partout au Cameroun.`;

        return res.send(`
          <!DOCTYPE html>
          <html lang="fr">
          <head>
            <meta charset="UTF-8">
            <title>${title}</title>
            <meta name="description" content="${desc}">
            <meta property="og:title" content="${title}">
            <meta property="og:description" content="${desc}">
            <meta property="og:image" content="${imageUrl}">
            <meta property="og:url" content="${baseUrl}/produit/${slug}">
            <meta property="og:type" content="product">
            <meta property="og:site_name" content="Boris IceBox">
            <meta property="product:price:amount" content="${produit.prix_base}">
            <meta property="product:price:currency" content="XAF">
            <meta name="twitter:card" content="summary_large_image">
            <meta name="twitter:title" content="${title}">
            <meta name="twitter:description" content="${desc}">
            <meta name="twitter:image" content="${imageUrl}">
          </head>
          <body>
            <h1>${title}</h1>
            <p>${desc}</p>
            <img src="${imageUrl}" alt="${produit.nom}" style="max-width:400px;">
            <p>Redirection vers la boutique...</p>
            <script>window.location.href = '${baseUrl}/produit/${slug}';</script>
          </body>
          </html>
        `);
      }
    } catch (e) {
      console.error('OG Middleware error:', e.message);
    }
  }

  next();
};

module.exports = ogMiddleware;