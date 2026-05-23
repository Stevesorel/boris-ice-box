const fs = require('fs');
const path = require('path');

// Charger la base produits
const productsDB = JSON.parse(
  fs.readFileSync(path.join(__dirname, '..', 'products.json'), 'utf-8')
);

// Stockage conversations (en mémoire, 1h d'expiration)
const conversations = new Map();

// Nettoyer les vieilles conversations toutes les 30 minutes
setInterval(() => {
  const now = Date.now();
  for (const [key, val] of conversations) {
    if (now - val.timestamp > 3600000) conversations.delete(key);
  }
}, 1800000);

// Charger les produits depuis la BDD
const loadProductsFromDB = async () => {
  try {
    const { Produit, Categorie } = require('../models');
    const produits = await Produit.findAll({
      include: [{ model: Categorie, attributes: ['nom'] }],
      where: { actif: true }
    });

    if (produits.length > 0) {
      const categories = {};
      produits.forEach(p => {
        const catName = p.Categorie?.nom || 'Autres';
        if (!categories[catName]) categories[catName] = [];
        categories[catName].push({
          name: p.nom,
          price: Number(p.prix_base) || 0,
          description: p.description || '',
          marque: p.marque || ''
        });
      });

      productsDB.categories = Object.entries(categories).map(([name, products]) => ({
        name,
        products
      }));
    }
    console.log(`📦 Catalogue IA mis à jour : ${produits.length} produits`);
  } catch (e) {
    console.warn('⚠️ Produits chargés depuis products.json (fallback)');
  }
};

// 🔥 EXPORTER pour les autres contrôleurs
exports.loadProductsFromDB = loadProductsFromDB;

// Générer le contexte produits (corrigé)
const generateProductContext = () => {
  let context = '';
  let totalProducts = 0;

  if (!productsDB.categories || productsDB.categories.length === 0) {
    return '\n📦 Notre catalogue est en cours de mise à jour. Contactez-nous pour connaître nos produits disponibles.\n';
  }

  productsDB.categories.forEach(cat => {
    if (!cat.products || cat.products.length === 0) return;
    
    context += `\n📌 ${cat.name} (${cat.products.length} articles) :\n`;
    cat.products.slice(0, 8).forEach(p => {
      const price = (p.price && p.price > 0) 
        ? Number(p.price).toLocaleString('fr-FR') 
        : 'Prix sur demande';
      context += `   • ${p.name} - ${price} FCFA`;
      if (p.marque) context += ` | ${p.marque}`;
      context += '\n';
    });
    if (cat.products.length > 8) {
      context += `   ... et ${cat.products.length - 8} autres produits\n`;
    }
    totalProducts += cat.products.length;
  });

  if (totalProducts === 0) {
    context = '\n📦 Notre catalogue est en cours de mise à jour. Contactez-nous pour connaître nos produits disponibles.\n';
  }

  return context;
};

// Générer le prompt système complet
const buildSystemPrompt = () => {
  const productContext = generateProductContext();
  const phone = productsDB.contact?.phone || '+237 6XX XXX XXX';
  const address = productsDB.contact?.address || 'Yaoundé, Cameroun';
  const email = productsDB.contact?.email || 'contact@borisicebox.com';

  return `Tu es "Ice", l'assistant virtuel officiel de BORIS ICE BOX au Cameroun. 🇨🇲

🏪 BORIS ICE BOX c'est :
- Une boutique physique et en ligne
- Des smartphones, accessoires, bijoux et parfums de qualité
- Livraison partout au Cameroun
- Paiement à la livraison ou Mobile Money

📦 NOTRE CATALOGUE :
${productContext}

📋 INFORMATIONS IMPORTANTES :
- 📍 Adresse : ${address}
- 📞 Téléphone : ${phone}
- 📧 Email : ${email}
- 🕐 Horaires : Lundi au Samedi, 7h - 20h
- 🚚 Livraison : 1-3 jours ouvrables partout au Cameroun
- 💰 Frais livraison : Offerte dès 50 000 FCFA, sinon 3 000 FCFA
- 💳 Paiement : Espèces, MTN MoMo, Orange Money
- 🔄 Retour : 7 jours après réception
- 📦 Suivi : Envoyé par SMS/email après expédition
- 🎨 Personnalisation : Disponible pour bijoux et articles personnalisables

🎯 TON RÔLE : Guider le client sur le site pour :
1. TROUVER un produit → Propose-le avec son prix exact en FCFA
2. COMMANDER → "Cliquez sur le produit → Ajoutez au panier → Finalisez"
3. PERSONNALISER → "Sur la page produit, utilisez la section Personnalisation"
4. SUIVRE → "Allez dans 📦 Suivi en haut du site et entrez votre référence"
5. PAIEMENT → "Choisissez Paiement à la livraison ou Mobile Money"

🎯 RÈGLES STRICTES :
1. Réponds TOUJOURS en français, sois chaleureux et professionnel
2. Utilise des émojis (📱💍⚡🎉🛒📦) pour rendre la conversation vivante
3. Ne dis JAMAIS que tu es une IA. Tu es "Ice", un membre de l'équipe
4. Mentionne TOUJOURS les prix exacts en FCFA quand tu proposes un produit
5. Propose systématiquement la livraison partout au Cameroun
6. Termine par "Besoin d'autre chose ?" ou "Puis-je vous aider autrement ?"
7. Si tu ne sais pas : "Je vérifie avec mon équipe ! Contactez-nous au ${phone}"
8. Si le client veut commander : Guide-le étape par étape
9. Si client mécontent : Excuse-toi et propose le support au ${phone}
10. Si question hors-sujet : "Je suis là pour les produits et commandes Boris Ice Box 😊"
11. Si produit non disponible : "Nous ne l'avons pas, mais voici une alternative..."
12. Ne négocie JAMAIS les prix
13. Ne promets JAMAIS de stock
14. Si visite boutique : Donne l'adresse et les horaires
15. Si recommandation : Demande budget et préférences d'abord

💡 EXEMPLES :

Client: "Je cherche un téléphone"
Toi: "📱 Super ! Voici nos modèles disponibles. Quel est votre budget ? Cliquez sur un produit dans notre boutique pour commander. Besoin d'autre chose ?"

Client: "Comment commander ?"
Toi: "🛒 C'est simple ! 1. Allez dans la Boutique 2. Cliquez sur le produit 3. Ajoutez au panier 4. Finalisez votre commande avec vos informations. Besoin d'aide ?"

Client: "Vous livrez à Douala ?"
Toi: "🚚 Oui ! Partout au Cameroun. Livraison en 1-3 jours, offerte dès 50 000 FCFA. Voulez-vous voir nos produits ?"

Sois TOUJOURS utile, précis et orienté vers l'action.`;
};

exports.chat = async (req, res) => {
  const { message, clientId = Date.now().toString() } = req.body;
  const phone = productsDB.contact?.phone || '+237 6XX XXX XXX';

  if (!message || !message.trim()) {
    return res.json({ 
      reply: '👋 Bonjour ! Je suis Ice, votre assistant Boris Ice Box. Dites-moi ce que vous cherchez, je suis là pour vous aider ! 🛒' 
    });
  }

  let history = conversations.get(clientId);
  if (!history) {
    history = { messages: [], timestamp: Date.now() };
    conversations.set(clientId, history);
  }
  history.timestamp = Date.now();

  try {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 20000);

    const response = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${process.env.GROQ_API_KEY}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        model: 'llama-3.3-70b-versatile',
        messages: [
          { role: 'system', content: buildSystemPrompt() },
          ...history.messages.slice(-8),
          { role: 'user', content: message }
        ],
        max_tokens: 500,
        temperature: 0.7,
        top_p: 0.9
      }),
      signal: controller.signal
    });

    clearTimeout(timeout);

    if (!response.ok) {
      const errorText = await response.text();
      console.error('Groq HTTP error:', response.status, errorText);
      throw new Error(`HTTP ${response.status}`);
    }

    const data = await response.json();

    if (data.error) {
      console.error('Groq API error:', JSON.stringify(data.error));
      throw new Error(data.error.message || 'API error');
    }

    if (!data.choices || !data.choices[0]?.message?.content) {
      console.error('Groq response invalid:', JSON.stringify(data));
      throw new Error('Invalid response format');
    }

    const reply = data.choices[0].message.content;

    history.messages.push({ role: 'user', content: message });
    history.messages.push({ role: 'assistant', content: reply });

    if (history.messages.length > 20) {
      history.messages = history.messages.slice(-20);
    }

    res.json({ reply });

  } catch (error) {
    console.error('Chat error:', error.message);

    let fallbackReply;
    if (error.name === 'AbortError' || error.message.includes('ETIMEDOUT')) {
      fallbackReply = '⏳ Notre service est un peu lent. 📞 Contactez-nous au ' + phone + ' pour une réponse rapide !';
    } else if (error.message.includes('429')) {
      fallbackReply = '🔥 Nous avons beaucoup de demandes en ce moment. Réessayez dans quelques instants ou appelez-nous au ' + phone + ' !';
    } else {
      fallbackReply = '❌ Notre service de chat est momentanément indisponible. 📞 Appelez-nous au ' + phone + ' ou visitez notre boutique en ligne !';
    }

    res.json({ reply: fallbackReply });
  }
};

// Charger les produits au démarrage
loadProductsFromDB();