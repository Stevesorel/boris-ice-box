require('dotenv').config();

const generateWhatsAppLink = (token, products) => {
  const number = process.env.WHATSAPP_NUMBER;
  const productList = products.map(p =>
    `  - ${p.nom} x${p.quantite} = ${p.prix_total} FCFA`
  ).join('\n');

  const message =
`Bonjour Boris iBox 👋

Je souhaite commander :
${productList}

🔑 Mon code de commande : *${token}*

Merci de confirmer la disponibilité.`;

  return `https://wa.me/${number}?text=${encodeURIComponent(message)}`;
};

module.exports = { generateWhatsAppLink };
