#!/bin/bash

echo "🛍️ Création du frontend-shop Boris iBOX..."

# ─────────────────────────────────────────
# STRUCTURE
# ─────────────────────────────────────────
mkdir -p src/assets src/components src/pages src/router src/stores src/services src/layouts

# ─────────────────────────────────────────
# INDEX.HTML
# ─────────────────────────────────────────
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="fr">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Boris iBOX — Boutique</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=DM+Sans:ital,wght@0,300;0,400;0,500;1,300&display=swap" rel="stylesheet" />
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.js"></script>
  </body>
</html>
EOF

# ─────────────────────────────────────────
# MAIN.JS
# ─────────────────────────────────────────
cat > src/main.js << 'EOF'
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router'
import './assets/main.css'

const app = createApp(App)
app.use(createPinia())
app.use(router)
app.mount('#app')
EOF

# ─────────────────────────────────────────
# MAIN.CSS
# ─────────────────────────────────────────
cat > src/assets/main.css << 'EOF'
*, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

:root {
  --primary:        #0f0f0f;
  --accent:         #e8a020;
  --accent-light:   #fdf3e0;
  --accent-dark:    #c47f0a;
  --bg:             #fafaf8;
  --bg-alt:         #f2f1ed;
  --card-bg:        #ffffff;
  --text:           #1a1a1a;
  --text-muted:     #6b6b6b;
  --text-light:     #9a9a9a;
  --border:         #e4e2dc;
  --success:        #2a7a4b;
  --danger:         #c0392b;
  --shadow-sm:      0 1px 4px rgba(0,0,0,0.06);
  --shadow-md:      0 4px 16px rgba(0,0,0,0.08);
  --shadow-lg:      0 12px 40px rgba(0,0,0,0.12);
  --radius-sm:      8px;
  --radius-md:      14px;
  --radius-lg:      20px;
  --radius-full:    999px;
  --font-head:      'Sora', sans-serif;
  --font-body:      'DM Sans', sans-serif;
  --nav-height:     72px;
}

html { scroll-behavior: smooth; }

body {
  font-family: var(--font-body);
  background: var(--bg);
  color: var(--text);
  font-size: 15px;
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}

button { cursor: pointer; border: none; outline: none; font-family: inherit; }
input, select, textarea { outline: none; font-family: inherit; }
a { text-decoration: none; color: inherit; }
img { max-width: 100%; display: block; }

/* ── Utilities ── */
.page-wrap { max-width: 1200px; margin: 0 auto; padding: 0 24px; }
.btn-primary {
  display: inline-flex; align-items: center; gap: 8px;
  background: var(--primary); color: white;
  padding: 13px 28px; border-radius: var(--radius-full);
  font-family: var(--font-head); font-weight: 600; font-size: 14px;
  letter-spacing: 0.01em; transition: all 0.2s ease;
}
.btn-primary:hover { background: #2d2d2d; transform: translateY(-1px); box-shadow: var(--shadow-md); }
.btn-accent {
  display: inline-flex; align-items: center; gap: 8px;
  background: var(--accent); color: white;
  padding: 13px 28px; border-radius: var(--radius-full);
  font-family: var(--font-head); font-weight: 600; font-size: 14px;
  transition: all 0.2s ease;
}
.btn-accent:hover { background: var(--accent-dark); transform: translateY(-1px); }
.btn-outline {
  display: inline-flex; align-items: center; gap: 8px;
  background: transparent; color: var(--primary);
  padding: 12px 26px; border-radius: var(--radius-full);
  border: 2px solid var(--border);
  font-family: var(--font-head); font-weight: 600; font-size: 14px;
  transition: all 0.2s ease;
}
.btn-outline:hover { border-color: var(--primary); background: var(--primary); color: white; }

/* ── Animations ── */
@keyframes fadeUp {
  from { opacity: 0; transform: translateY(18px); }
  to   { opacity: 1; transform: translateY(0); }
}
@keyframes fadeIn {
  from { opacity: 0; }
  to   { opacity: 1; }
}
.fade-up { animation: fadeUp 0.45s ease both; }
EOF

# ─────────────────────────────────────────
# APP.VUE
# ─────────────────────────────────────────
cat > src/App.vue << 'EOF'
<template>
  <router-view />
</template>
EOF

# ─────────────────────────────────────────
# SERVICE API
# ─────────────────────────────────────────
cat > src/services/api.js << 'EOF'
import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:5000/api'
})

export default api

export const imgUrl = (path) => {
  if (!path) return ''
  const base = import.meta.env.VITE_API_URL?.replace('/api', '') || 'http://localhost:5000'
  return `${base}${path}`
}

export const formatPrice = (v) =>
  v !== undefined && v !== null ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '-'
EOF

# ─────────────────────────────────────────
# STORE PANIER
# ─────────────────────────────────────────
cat > src/stores/panier.js << 'EOF'
import { defineStore } from 'pinia'

export const usePanierStore = defineStore('panier', {
  state: () => ({
    items: JSON.parse(localStorage.getItem('panier') || '[]')
  }),
  getters: {
    count:     (s) => s.items.reduce((acc, i) => acc + i.quantite, 0),
    sousTotal: (s) => s.items.reduce((acc, i) => acc + i.prix * i.quantite, 0)
  },
  actions: {
    ajouter(produit, quantite = 1) {
      const exist = this.items.find(i => i.id === produit.id)
      if (exist) {
        exist.quantite += quantite
      } else {
        this.items.push({
          id:       produit.id,
          nom:      produit.nom,
          prix:     Number(produit.prix_base),
          image:    produit.image_principale,
          quantite
        })
      }
      this._save()
    },
    retirer(id) {
      this.items = this.items.filter(i => i.id !== id)
      this._save()
    },
    setQuantite(id, q) {
      const item = this.items.find(i => i.id === id)
      if (item) { item.quantite = q; this._save() }
    },
    vider() { this.items = []; this._save() },
    _save() { localStorage.setItem('panier', JSON.stringify(this.items)) }
  }
})
EOF

# ─────────────────────────────────────────
# ROUTER
# ─────────────────────────────────────────
cat > src/router/index.js << 'EOF'
import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/',
    component: () => import('../layouts/ShopLayout.vue'),
    children: [
      { path: '',           component: () => import('../pages/AccueilPage.vue') },
      { path: 'boutique',   component: () => import('../pages/BoutiquePage.vue') },
      { path: 'produit/:slug', component: () => import('../pages/ProduitPage.vue') },
      { path: 'panier',     component: () => import('../pages/PanierPage.vue') },
      { path: 'commande',   component: () => import('../pages/CommandePage.vue') },
      { path: 'merci',      component: () => import('../pages/MerciPage.vue') },
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({ history: createWebHistory(), routes })
export default router
EOF

# ─────────────────────────────────────────
# SHOP LAYOUT
# ─────────────────────────────────────────
cat > src/layouts/ShopLayout.vue << 'EOF'
<template>
  <div class="shop-layout">
    <!-- NAVBAR -->
    <header class="navbar" :class="{ scrolled }">
      <div class="page-wrap nav-inner">
        <router-link to="/" class="nav-logo">
          <span class="logo-box">📦</span>
          <span class="logo-text">Boris <strong>iBOX</strong></span>
        </router-link>

        <nav class="nav-links">
          <router-link to="/">Accueil</router-link>
          <router-link to="/boutique">Boutique</router-link>
        </nav>

        <div class="nav-actions">
          <button class="search-btn" @click="searchOpen = !searchOpen">🔍</button>
          <router-link to="/panier" class="cart-btn">
            🛒
            <span v-if="panier.count > 0" class="cart-badge">{{ panier.count }}</span>
          </router-link>
        </div>
      </div>

      <!-- Search bar -->
      <div v-if="searchOpen" class="search-bar">
        <div class="page-wrap">
          <input
            v-model="searchQ"
            @keyup.enter="goSearch"
            placeholder="Rechercher un produit…"
            ref="searchInput"
            autofocus
          />
          <button @click="goSearch" class="btn-primary">Rechercher</button>
          <button @click="searchOpen = false" class="close-btn">✕</button>
        </div>
      </div>
    </header>

    <main class="main-content">
      <router-view />
    </main>

    <!-- FOOTER -->
    <footer class="footer">
      <div class="page-wrap footer-inner">
        <div class="footer-brand">
          <span class="logo-box">📦</span>
          <span class="logo-text">Boris <strong>iBOX</strong></span>
          <p>Livraison rapide partout au Cameroun.</p>
        </div>
        <div class="footer-links">
          <h4>Navigation</h4>
          <router-link to="/">Accueil</router-link>
          <router-link to="/boutique">Boutique</router-link>
          <router-link to="/panier">Panier</router-link>
        </div>
        <div class="footer-contact">
          <h4>Contact</h4>
          <p>📞 +237 6XX XXX XXX</p>
          <p>📍 Yaoundé, Cameroun</p>
          <p>✉️ contact@ibox.cm</p>
        </div>
      </div>
      <div class="footer-bottom">
        <p>© {{ new Date().getFullYear() }} Boris iBOX — Tous droits réservés</p>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { useRouter } from 'vue-router'
import { usePanierStore } from '../stores/panier'

const panier     = usePanierStore()
const router     = useRouter()
const scrolled   = ref(false)
const searchOpen = ref(false)
const searchQ    = ref('')
const searchInput = ref(null)

const onScroll = () => { scrolled.value = window.scrollY > 30 }
onMounted(()  => window.addEventListener('scroll', onScroll))
onUnmounted(() => window.removeEventListener('scroll', onScroll))

watch(searchOpen, (v) => { if (v) nextTick(() => searchInput.value?.focus()) })

const goSearch = () => {
  if (!searchQ.value.trim()) return
  router.push({ path: '/boutique', query: { q: searchQ.value } })
  searchOpen.value = false
  searchQ.value    = ''
}
</script>

<style scoped>
.shop-layout { display: flex; flex-direction: column; min-height: 100vh; }

/* ── Navbar ── */
.navbar {
  position: sticky; top: 0; z-index: 50;
  background: rgba(250,250,248,0.85);
  backdrop-filter: blur(14px);
  border-bottom: 1px solid transparent;
  transition: all 0.3s ease;
  height: var(--nav-height);
  display: flex; flex-direction: column; justify-content: center;
}
.navbar.scrolled { border-bottom-color: var(--border); box-shadow: var(--shadow-sm); }
.nav-inner { display: flex; align-items: center; justify-content: space-between; }
.nav-logo { display: flex; align-items: center; gap: 10px; font-family: var(--font-head); font-size: 18px; }
.logo-box { font-size: 22px; }
.logo-text strong { color: var(--accent); }
.nav-links { display: flex; gap: 32px; }
.nav-links a { font-family: var(--font-head); font-size: 14px; font-weight: 500; color: var(--text-muted); transition: color 0.2s; }
.nav-links a:hover, .nav-links a.router-link-active { color: var(--text); }
.nav-links a.router-link-exact-active { color: var(--accent); font-weight: 600; }
.nav-actions { display: flex; align-items: center; gap: 12px; }
.search-btn { background: none; font-size: 18px; padding: 6px; border-radius: 6px; transition: background 0.2s; }
.search-btn:hover { background: var(--bg-alt); }
.cart-btn { position: relative; font-size: 20px; padding: 6px 10px; border-radius: 8px; background: var(--bg-alt); transition: background 0.2s; }
.cart-btn:hover { background: var(--border); }
.cart-badge {
  position: absolute; top: -4px; right: -4px;
  background: var(--accent); color: white;
  font-family: var(--font-head); font-size: 11px; font-weight: 700;
  min-width: 18px; height: 18px; border-radius: 999px;
  display: flex; align-items: center; justify-content: center;
}
.search-bar { background: white; border-top: 1px solid var(--border); padding: 12px 0; }
.search-bar .page-wrap { display: flex; gap: 10px; align-items: center; }
.search-bar input {
  flex: 1; padding: 12px 16px; border: 2px solid var(--border);
  border-radius: var(--radius-full); font-size: 15px; transition: border 0.2s;
}
.search-bar input:focus { border-color: var(--accent); }
.close-btn { background: var(--bg-alt); color: var(--text-muted); padding: 10px 14px; border-radius: var(--radius-full); font-size: 14px; }
.close-btn:hover { background: var(--border); }

/* ── Main ── */
.main-content { flex: 1; }

/* ── Footer ── */
.footer { background: var(--primary); color: rgba(255,255,255,0.85); margin-top: 80px; }
.footer-inner { display: grid; grid-template-columns: 2fr 1fr 1fr; gap: 48px; padding: 56px 24px 40px; }
.footer-brand .logo-box { font-size: 28px; margin-bottom: 8px; }
.footer-brand .logo-text { font-family: var(--font-head); font-size: 20px; font-weight: 700; color: white; }
.footer-brand .logo-text strong { color: var(--accent); }
.footer-brand p { margin-top: 12px; color: rgba(255,255,255,0.5); font-size: 14px; }
.footer-links, .footer-contact { display: flex; flex-direction: column; gap: 10px; }
.footer-links h4, .footer-contact h4 { font-family: var(--font-head); font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: rgba(255,255,255,0.4); margin-bottom: 4px; }
.footer-links a { font-size: 14px; color: rgba(255,255,255,0.7); transition: color 0.2s; }
.footer-links a:hover { color: var(--accent); }
.footer-contact p { font-size: 14px; color: rgba(255,255,255,0.7); }
.footer-bottom { border-top: 1px solid rgba(255,255,255,0.08); padding: 20px 24px; text-align: center; font-size: 13px; color: rgba(255,255,255,0.35); }
</style>
EOF

# ─────────────────────────────────────────
# ACCUEIL PAGE
# ─────────────────────────────────────────
cat > src/pages/AccueilPage.vue << 'EOF'
<template>
  <div class="home">

    <!-- ── HERO ── -->
    <section class="hero">
      <div class="page-wrap hero-inner">
        <div class="hero-text fade-up">
          <span class="hero-badge">🚚 Livraison rapide au Cameroun</span>
          <h1>Vos produits<br />préférés, livrés<br /><em>chez vous</em></h1>
          <p>Découvrez notre sélection soigneuse de produits de qualité — beauté, tech, maison et plus encore.</p>
          <div class="hero-cta">
            <router-link to="/boutique" class="btn-accent">Voir la boutique</router-link>
            <router-link to="/panier" class="btn-outline">Mon panier 🛒</router-link>
          </div>
        </div>
        <div class="hero-visual fade-up" style="animation-delay:0.15s">
          <div class="hero-card">
            <span class="hero-emoji">📦</span>
            <div class="hero-card-text">
              <strong>Boris iBOX</strong>
              <span>Des milliers de produits</span>
            </div>
          </div>
          <div class="hero-bg-shape"></div>
        </div>
      </div>
    </section>

    <!-- ── CATÉGORIES ── -->
    <section class="section">
      <div class="page-wrap">
        <div class="section-head">
          <h2>Parcourir par catégorie</h2>
          <router-link to="/boutique" class="see-all">Voir tout →</router-link>
        </div>
        <div v-if="loadingCats" class="loading-grid">
          <div v-for="i in 4" :key="i" class="skeleton-cat"></div>
        </div>
        <div v-else class="cats-grid">
          <router-link
            v-for="cat in categories"
            :key="cat.id"
            :to="{ path: '/boutique', query: { cat: cat.id } }"
            class="cat-card"
          >
            <div class="cat-icon">🏷️</div>
            <span>{{ cat.nom }}</span>
          </router-link>
        </div>
      </div>
    </section>

    <!-- ── PRODUITS VEDETTES ── -->
    <section class="section bg-alt">
      <div class="page-wrap">
        <div class="section-head">
          <h2>Nouveautés</h2>
          <router-link to="/boutique" class="see-all">Voir tout →</router-link>
        </div>
        <div v-if="loadingProds" class="products-grid">
          <div v-for="i in 4" :key="i" class="skeleton-prod"></div>
        </div>
        <div v-else class="products-grid">
          <ProduitCard v-for="p in produits" :key="p.id" :produit="p" />
        </div>
      </div>
    </section>

    <!-- ── AVANTAGES ── -->
    <section class="section">
      <div class="page-wrap">
        <div class="avantages-grid">
          <div class="avantage">
            <span>🚚</span>
            <h4>Livraison rapide</h4>
            <p>Partout au Cameroun, dans les meilleurs délais.</p>
          </div>
          <div class="avantage">
            <span>✅</span>
            <h4>Produits vérifiés</h4>
            <p>Chaque article est contrôlé avant expédition.</p>
          </div>
          <div class="avantage">
            <span>🔒</span>
            <h4>Paiement sécurisé</h4>
            <p>Payez à la livraison, sans risque.</p>
          </div>
          <div class="avantage">
            <span>💬</span>
            <h4>Support disponible</h4>
            <p>Une équipe à votre écoute 7j/7.</p>
          </div>
        </div>
      </div>
    </section>

  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '../services/api'
import ProduitCard from '../components/ProduitCard.vue'

const categories  = ref([])
const produits    = ref([])
const loadingCats = ref(true)
const loadingProds = ref(true)

onMounted(async () => {
  const [cats, prods] = await Promise.all([api.get('/categories'), api.get('/produits')])
  categories.value  = cats.data.filter(c => c.actif).slice(0, 8)
  produits.value    = prods.data.filter(p => p.actif).slice(0, 8)
  loadingCats.value  = false
  loadingProds.value = false
})
</script>

<style scoped>
/* ── Hero ── */
.hero {
  background: linear-gradient(135deg, #fdf9f2 0%, #fafaf8 100%);
  padding: 80px 0 100px;
  overflow: hidden;
}
.hero-inner {
  display: grid; grid-template-columns: 1fr 1fr;
  gap: 60px; align-items: center;
}
.hero-badge {
  display: inline-block;
  background: var(--accent-light); color: var(--accent-dark);
  padding: 6px 14px; border-radius: var(--radius-full);
  font-size: 13px; font-weight: 600; margin-bottom: 20px;
}
.hero-text h1 {
  font-family: var(--font-head); font-size: clamp(36px, 5vw, 56px);
  font-weight: 800; line-height: 1.12; letter-spacing: -0.02em;
  color: var(--text); margin-bottom: 20px;
}
.hero-text h1 em { color: var(--accent); font-style: normal; }
.hero-text p { color: var(--text-muted); font-size: 16px; line-height: 1.7; max-width: 440px; margin-bottom: 32px; }
.hero-cta { display: flex; gap: 14px; flex-wrap: wrap; }
.hero-visual { position: relative; display: flex; align-items: center; justify-content: center; min-height: 320px; }
.hero-bg-shape {
  position: absolute; width: 380px; height: 380px;
  background: radial-gradient(circle, var(--accent-light) 0%, transparent 70%);
  border-radius: 50%; z-index: 0;
}
.hero-card {
  position: relative; z-index: 1;
  background: white; border-radius: var(--radius-lg);
  padding: 32px 40px; box-shadow: var(--shadow-lg);
  display: flex; align-items: center; gap: 20px;
}
.hero-emoji { font-size: 56px; }
.hero-card-text { display: flex; flex-direction: column; }
.hero-card-text strong { font-family: var(--font-head); font-size: 20px; font-weight: 700; }
.hero-card-text span { color: var(--text-muted); font-size: 14px; margin-top: 4px; }

/* ── Sections ── */
.section { padding: 72px 0; }
.section.bg-alt { background: var(--bg-alt); }
.section-head { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 36px; }
.section-head h2 { font-family: var(--font-head); font-size: 26px; font-weight: 700; letter-spacing: -0.01em; }
.see-all { font-size: 14px; font-weight: 600; color: var(--accent); transition: gap 0.2s; }
.see-all:hover { text-decoration: underline; }

/* ── Cats ── */
.cats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.cat-card {
  background: white; border: 2px solid var(--border);
  border-radius: var(--radius-md); padding: 28px 16px;
  display: flex; flex-direction: column; align-items: center; gap: 10px;
  font-family: var(--font-head); font-weight: 600; font-size: 14px;
  transition: all 0.2s ease;
}
.cat-card:hover { border-color: var(--accent); transform: translateY(-3px); box-shadow: var(--shadow-md); }
.cat-icon { font-size: 28px; }

/* ── Produits ── */
.products-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; }

/* ── Avantages ── */
.avantages-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 24px; }
.avantage {
  text-align: center; padding: 32px 20px;
  background: white; border-radius: var(--radius-md);
  border: 1px solid var(--border);
}
.avantage span { font-size: 36px; display: block; margin-bottom: 12px; }
.avantage h4 { font-family: var(--font-head); font-size: 15px; font-weight: 700; margin-bottom: 8px; }
.avantage p { font-size: 13px; color: var(--text-muted); line-height: 1.5; }

/* ── Skeletons ── */
.loading-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.skeleton-cat { height: 110px; background: linear-gradient(90deg, #eee 25%, #f5f5f5 50%, #eee 75%); background-size: 200% 100%; animation: shimmer 1.4s infinite; border-radius: var(--radius-md); }
.skeleton-prod { height: 280px; background: linear-gradient(90deg, #eee 25%, #f5f5f5 50%, #eee 75%); background-size: 200% 100%; animation: shimmer 1.4s infinite; border-radius: var(--radius-md); }
@keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }
</style>
EOF

# ─────────────────────────────────────────
# PRODUIT CARD COMPONENT
# ─────────────────────────────────────────
cat > src/components/ProduitCard.vue << 'EOF'
<template>
  <div class="prod-card" @click="goDetail">
    <div class="prod-img-wrap">
      <img v-if="produit.image_principale" :src="imgUrl(produit.image_principale)" :alt="produit.nom" class="prod-img" />
      <div v-else class="prod-img-placeholder">📷</div>
      <button class="btn-cart-quick" @click.stop="addToCart" title="Ajouter au panier">
        🛒
      </button>
    </div>
    <div class="prod-info">
      <span v-if="produit.Categorie" class="prod-cat">{{ produit.Categorie.nom }}</span>
      <h3 class="prod-nom">{{ produit.nom }}</h3>
      <span v-if="produit.marque" class="prod-marque">{{ produit.marque }}</span>
      <div class="prod-footer">
        <strong class="prod-prix">{{ formatPrice(produit.prix_base) }}</strong>
        <button class="btn-add" @click.stop="addToCart">+ Panier</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { usePanierStore } from '../stores/panier'
import { imgUrl, formatPrice } from '../services/api'

const props  = defineProps({ produit: Object })
const panier = usePanierStore()
const router = useRouter()

const goDetail  = () => router.push(`/produit/${props.produit.slug}`)
const addToCart = () => panier.ajouter(props.produit)
</script>

<style scoped>
.prod-card {
  background: white; border-radius: var(--radius-md);
  border: 1px solid var(--border); overflow: hidden;
  cursor: pointer; transition: all 0.22s ease;
}
.prod-card:hover { transform: translateY(-4px); box-shadow: var(--shadow-md); border-color: transparent; }
.prod-img-wrap { position: relative; aspect-ratio: 1/1; overflow: hidden; background: var(--bg-alt); }
.prod-img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.35s ease; }
.prod-card:hover .prod-img { transform: scale(1.06); }
.prod-img-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 48px; color: var(--text-light); }
.btn-cart-quick {
  position: absolute; bottom: 10px; right: 10px;
  background: white; border: 1px solid var(--border);
  border-radius: var(--radius-full); padding: 8px 12px; font-size: 15px;
  box-shadow: var(--shadow-sm);
  opacity: 0; transform: translateY(6px); transition: all 0.2s;
}
.prod-card:hover .btn-cart-quick { opacity: 1; transform: translateY(0); }
.btn-cart-quick:hover { background: var(--accent); border-color: var(--accent); }
.prod-info { padding: 14px 16px 16px; }
.prod-cat { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.07em; color: var(--accent); }
.prod-nom { font-family: var(--font-head); font-size: 15px; font-weight: 600; line-height: 1.3; margin: 5px 0 4px; }
.prod-marque { font-size: 12px; color: var(--text-light); }
.prod-footer { display: flex; align-items: center; justify-content: space-between; margin-top: 12px; }
.prod-prix { font-family: var(--font-head); font-size: 16px; font-weight: 700; color: var(--text); }
.btn-add {
  background: var(--primary); color: white;
  padding: 7px 14px; border-radius: var(--radius-full);
  font-size: 12px; font-weight: 600; font-family: var(--font-head);
  transition: all 0.2s;
}
.btn-add:hover { background: var(--accent); }
</style>
EOF

# ─────────────────────────────────────────
# BOUTIQUE PAGE
# ─────────────────────────────────────────
cat > src/pages/BoutiquePage.vue << 'EOF'
<template>
  <div class="boutique">
    <div class="page-wrap">
      <!-- Header -->
      <div class="boutique-head fade-up">
        <h1>Boutique</h1>
        <p>{{ produitsFiltres.length }} produit(s) disponible(s)</p>
      </div>

      <div class="boutique-body">
        <!-- Sidebar filtres -->
        <aside class="filters-sidebar">
          <div class="filter-block">
            <h4>Recherche</h4>
            <input v-model="search" placeholder="Rechercher…" class="search-input" />
          </div>
          <div class="filter-block">
            <h4>Catégories</h4>
            <label class="filter-opt">
              <input type="radio" v-model="catId" :value="null" /> Toutes
            </label>
            <label v-for="c in categories" :key="c.id" class="filter-opt">
              <input type="radio" v-model="catId" :value="c.id" /> {{ c.nom }}
            </label>
          </div>
          <div class="filter-block">
            <h4>Prix max (FCFA)</h4>
            <input type="range" v-model="prixMax" :min="0" :max="maxPrix" step="500" class="range-input" />
            <span class="range-val">{{ Number(prixMax).toLocaleString('fr-FR') }} FCFA</span>
          </div>
          <button class="btn-reset" @click="resetFiltres">Réinitialiser</button>
        </aside>

        <!-- Grille produits -->
        <div class="produits-area">
          <div v-if="loading" class="products-grid">
            <div v-for="i in 8" :key="i" class="skeleton-prod"></div>
          </div>
          <div v-else-if="produitsFiltres.length === 0" class="empty-state">
            <span>🔍</span>
            <p>Aucun produit ne correspond à votre recherche.</p>
            <button class="btn-outline" @click="resetFiltres">Réinitialiser</button>
          </div>
          <div v-else class="products-grid">
            <ProduitCard v-for="p in produitsFiltres" :key="p.id" :produit="p" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import api from '../services/api'
import ProduitCard from '../components/ProduitCard.vue'

const route      = useRoute()
const produits   = ref([])
const categories = ref([])
const loading    = ref(true)
const search     = ref('')
const catId      = ref(null)
const prixMax    = ref(500000)

const maxPrix = computed(() => {
  if (!produits.value.length) return 500000
  return Math.max(...produits.value.map(p => Number(p.prix_base)))
})

onMounted(async () => {
  const [pr, cats] = await Promise.all([api.get('/produits'), api.get('/categories')])
  produits.value   = pr.data.filter(p => p.actif)
  categories.value = cats.data.filter(c => c.actif)
  prixMax.value    = maxPrix.value

  // Paramètres URL
  if (route.query.q)   search.value = route.query.q
  if (route.query.cat) catId.value  = Number(route.query.cat)
  loading.value = false
})

watch(() => route.query, (q) => {
  if (q.q)   search.value = q.q
  if (q.cat) catId.value  = Number(q.cat)
})

const produitsFiltres = computed(() => {
  return produits.value.filter(p => {
    const matchSearch = !search.value || p.nom.toLowerCase().includes(search.value.toLowerCase())
    const matchCat    = !catId.value  || p.Categorie?.id === catId.value
    const matchPrix   = Number(p.prix_base) <= Number(prixMax.value)
    return matchSearch && matchCat && matchPrix
  })
})

const resetFiltres = () => {
  search.value  = ''
  catId.value   = null
  prixMax.value = maxPrix.value
}
</script>

<style scoped>
.boutique { padding: 48px 0 80px; }
.boutique-head { margin-bottom: 36px; }
.boutique-head h1 { font-family: var(--font-head); font-size: 32px; font-weight: 800; letter-spacing: -0.02em; }
.boutique-head p  { color: var(--text-muted); margin-top: 6px; }
.boutique-body { display: grid; grid-template-columns: 240px 1fr; gap: 36px; align-items: start; }

/* ── Sidebar ── */
.filters-sidebar { background: white; border: 1px solid var(--border); border-radius: var(--radius-md); padding: 24px; position: sticky; top: calc(var(--nav-height) + 24px); }
.filter-block { margin-bottom: 24px; }
.filter-block h4 { font-family: var(--font-head); font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text-muted); margin-bottom: 12px; }
.search-input { width: 100%; padding: 10px 12px; border: 2px solid var(--border); border-radius: var(--radius-sm); font-size: 14px; transition: border 0.2s; }
.search-input:focus { border-color: var(--accent); }
.filter-opt { display: flex; align-items: center; gap: 8px; font-size: 14px; padding: 5px 0; cursor: pointer; }
.filter-opt input[type=radio] { accent-color: var(--accent); width: 15px; height: 15px; }
.range-input { width: 100%; accent-color: var(--accent); margin-bottom: 6px; }
.range-val { font-size: 13px; font-weight: 600; color: var(--accent); }
.btn-reset { width: 100%; padding: 10px; background: var(--bg-alt); border: 1px solid var(--border); border-radius: var(--radius-sm); font-size: 13px; font-weight: 600; color: var(--text-muted); transition: all 0.2s; }
.btn-reset:hover { background: var(--danger); color: white; border-color: var(--danger); }

/* ── Grid ── */
.products-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; }
.empty-state { text-align: center; padding: 80px 40px; }
.empty-state span { font-size: 48px; display: block; margin-bottom: 16px; }
.empty-state p { color: var(--text-muted); margin-bottom: 20px; }
.skeleton-prod { height: 300px; background: linear-gradient(90deg, #eee 25%, #f5f5f5 50%, #eee 75%); background-size: 200% 100%; animation: shimmer 1.4s infinite; border-radius: var(--radius-md); }
@keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }
</style>
EOF

# ─────────────────────────────────────────
# PRODUIT PAGE (détail)
# ─────────────────────────────────────────
cat > src/pages/ProduitPage.vue << 'EOF'
<template>
  <div class="page-wrap produit-page" v-if="produit">
    <!-- Breadcrumb -->
    <nav class="breadcrumb">
      <router-link to="/">Accueil</router-link> /
      <router-link to="/boutique">Boutique</router-link> /
      <span>{{ produit.nom }}</span>
    </nav>

    <div class="produit-detail fade-up">
      <!-- Galerie -->
      <div class="galerie">
        <div class="main-img-wrap">
          <img v-if="imgActive" :src="imgActive" :alt="produit.nom" class="main-img" />
          <div v-else class="main-img-placeholder">📷</div>
        </div>
        <div v-if="produit.ProduitImages?.length > 1" class="thumbs">
          <img
            v-for="img in produit.ProduitImages"
            :key="img.id"
            :src="imgUrl(img.url)"
            :class="['thumb', { active: imgActive === imgUrl(img.url) }]"
            @click="imgActive = imgUrl(img.url)"
          />
        </div>
      </div>

      <!-- Infos -->
      <div class="produit-info">
        <span v-if="produit.Categorie" class="cat-tag">{{ produit.Categorie.nom }}</span>
        <h1>{{ produit.nom }}</h1>
        <p v-if="produit.marque" class="marque">par {{ produit.marque }}</p>

        <div class="prix-block">
          <strong class="prix">{{ formatPrice(produit.prix_base) }}</strong>
        </div>

        <p v-if="produit.description" class="description">{{ produit.description }}</p>

        <div class="quantite-block">
          <label>Quantité</label>
          <div class="qty-ctrl">
            <button @click="qty > 1 ? qty-- : null">−</button>
            <span>{{ qty }}</span>
            <button @click="qty++">+</button>
          </div>
        </div>

        <div class="cta-block">
          <button class="btn-accent" @click="addToCart">🛒 Ajouter au panier</button>
          <router-link to="/panier" class="btn-outline">Voir le panier</router-link>
        </div>

        <div class="toast" v-if="added">✅ Ajouté au panier !</div>
      </div>
    </div>
  </div>

  <div v-else class="page-wrap loading-page">
    <div class="loading-detail">
      <div class="sk-img"></div>
      <div class="sk-text">
        <div class="sk-line w60"></div>
        <div class="sk-line w40"></div>
        <div class="sk-line w80"></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import api, { imgUrl, formatPrice } from '../services/api'
import { usePanierStore } from '../stores/panier'

const route   = useRoute()
const panier  = usePanierStore()
const produit = ref(null)
const qty     = ref(1)
const added   = ref(false)
const imgActive = ref('')

const load = async () => {
  const { data } = await api.get(`/produits/${route.params.slug}`)
  produit.value = data
  if (data.image_principale) imgActive.value = imgUrl(data.image_principale)
  else if (data.ProduitImages?.length) imgActive.value = imgUrl(data.ProduitImages[0].url)
}

const addToCart = () => {
  panier.ajouter(produit.value, qty.value)
  added.value = true
  setTimeout(() => added.value = false, 2000)
}

onMounted(load)
watch(() => route.params.slug, load)
</script>

<style scoped>
.produit-page { padding: 32px 24px 80px; }
.breadcrumb { font-size: 13px; color: var(--text-muted); margin-bottom: 32px; display: flex; gap: 6px; align-items: center; flex-wrap: wrap; }
.breadcrumb a { color: var(--accent); }
.produit-detail { display: grid; grid-template-columns: 1fr 1fr; gap: 56px; align-items: start; }

/* ── Galerie ── */
.main-img-wrap { background: var(--bg-alt); border-radius: var(--radius-lg); overflow: hidden; aspect-ratio: 1/1; }
.main-img { width: 100%; height: 100%; object-fit: cover; }
.main-img-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 80px; }
.thumbs { display: flex; gap: 10px; margin-top: 12px; flex-wrap: wrap; }
.thumb { width: 72px; height: 72px; object-fit: cover; border-radius: var(--radius-sm); border: 2px solid var(--border); cursor: pointer; transition: border-color 0.2s; }
.thumb.active { border-color: var(--accent); }
.thumb:hover   { border-color: var(--accent); }

/* ── Infos ── */
.produit-info { padding-top: 8px; }
.cat-tag { display: inline-block; background: var(--accent-light); color: var(--accent-dark); padding: 5px 12px; border-radius: var(--radius-full); font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 14px; }
.produit-info h1 { font-family: var(--font-head); font-size: 32px; font-weight: 800; letter-spacing: -0.02em; line-height: 1.15; margin-bottom: 8px; }
.marque { font-size: 14px; color: var(--text-muted); margin-bottom: 20px; }
.prix-block { margin-bottom: 20px; }
.prix { font-family: var(--font-head); font-size: 30px; font-weight: 800; color: var(--accent-dark); }
.description { font-size: 15px; color: var(--text-muted); line-height: 1.7; margin-bottom: 28px; }
.quantite-block { margin-bottom: 24px; }
.quantite-block label { font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text-muted); display: block; margin-bottom: 10px; }
.qty-ctrl { display: inline-flex; align-items: center; gap: 0; border: 2px solid var(--border); border-radius: var(--radius-full); overflow: hidden; }
.qty-ctrl button { background: var(--bg-alt); color: var(--text); padding: 8px 18px; font-size: 18px; font-weight: 300; transition: background 0.2s; }
.qty-ctrl button:hover { background: var(--border); }
.qty-ctrl span { padding: 8px 20px; font-family: var(--font-head); font-weight: 700; font-size: 15px; min-width: 50px; text-align: center; }
.cta-block { display: flex; gap: 14px; flex-wrap: wrap; margin-bottom: 16px; }
.toast { background: #f0fff4; color: var(--success); border: 1px solid #c6f6d5; border-radius: var(--radius-sm); padding: 10px 16px; font-size: 14px; font-weight: 600; display: inline-block; animation: fadeIn 0.2s ease; }

/* ── Skeletons ── */
.loading-page { padding: 48px 24px; }
.loading-detail { display: grid; grid-template-columns: 1fr 1fr; gap: 40px; }
.sk-img { aspect-ratio: 1/1; background: linear-gradient(90deg, #eee 25%, #f5f5f5 50%, #eee 75%); background-size: 200% 100%; animation: shimmer 1.4s infinite; border-radius: var(--radius-lg); }
.sk-text { display: flex; flex-direction: column; gap: 14px; padding-top: 20px; }
.sk-line { height: 18px; border-radius: 6px; background: linear-gradient(90deg, #eee 25%, #f5f5f5 50%, #eee 75%); background-size: 200% 100%; animation: shimmer 1.4s infinite; }
.w40 { width: 40%; } .w60 { width: 60%; } .w80 { width: 80%; }
@keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }
</style>
EOF

# ─────────────────────────────────────────
# PANIER PAGE
# ─────────────────────────────────────────
cat > src/pages/PanierPage.vue << 'EOF'
<template>
  <div class="page-wrap panier-page">
    <h1 class="page-title fade-up">Mon panier</h1>

    <div v-if="panier.items.length === 0" class="empty-panier fade-up">
      <span>🛒</span>
      <h3>Votre panier est vide</h3>
      <p>Ajoutez des produits pour commencer vos achats.</p>
      <router-link to="/boutique" class="btn-accent">Voir la boutique</router-link>
    </div>

    <div v-else class="panier-layout">
      <!-- Items -->
      <div class="panier-items">
        <div v-for="item in panier.items" :key="item.id" class="panier-item fade-up">
          <div class="item-img">
            <img v-if="item.image" :src="imgUrl(item.image)" :alt="item.nom" />
            <span v-else>📦</span>
          </div>
          <div class="item-info">
            <h4>{{ item.nom }}</h4>
            <p>{{ formatPrice(item.prix) }}</p>
          </div>
          <div class="item-qty">
            <button @click="decrement(item)">−</button>
            <span>{{ item.quantite }}</span>
            <button @click="panier.setQuantite(item.id, item.quantite + 1)">+</button>
          </div>
          <strong class="item-total">{{ formatPrice(item.prix * item.quantite) }}</strong>
          <button class="item-remove" @click="panier.retirer(item.id)" title="Retirer">✕</button>
        </div>
      </div>

      <!-- Récap -->
      <div class="panier-recap">
        <h3>Récapitulatif</h3>
        <div class="recap-line">
          <span>Sous-total</span>
          <strong>{{ formatPrice(panier.sousTotal) }}</strong>
        </div>
        <div class="recap-line">
          <span>Livraison</span>
          <span class="muted">Calculée à la commande</span>
        </div>
        <div class="recap-total">
          <span>Total estimé</span>
          <strong>{{ formatPrice(panier.sousTotal) }}</strong>
        </div>
        <router-link to="/commande" class="btn-accent full-btn">
          Commander →
        </router-link>
        <router-link to="/boutique" class="btn-outline full-btn">
          Continuer les achats
        </router-link>
        <button class="btn-vider" @click="confirmVider">Vider le panier</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { usePanierStore } from '../stores/panier'
import { imgUrl, formatPrice } from '../services/api'

const panier = usePanierStore()

const decrement = (item) => {
  if (item.quantite <= 1) panier.retirer(item.id)
  else panier.setQuantite(item.id, item.quantite - 1)
}

const confirmVider = () => {
  if (confirm('Vider tout le panier ?')) panier.vider()
}
</script>

<style scoped>
.panier-page { padding: 40px 24px 80px; }
.page-title { font-family: var(--font-head); font-size: 32px; font-weight: 800; letter-spacing: -0.02em; margin-bottom: 36px; }

.empty-panier { text-align: center; padding: 80px 20px; }
.empty-panier span { font-size: 64px; display: block; margin-bottom: 16px; }
.empty-panier h3 { font-family: var(--font-head); font-size: 22px; font-weight: 700; margin-bottom: 8px; }
.empty-panier p { color: var(--text-muted); margin-bottom: 24px; }

.panier-layout { display: grid; grid-template-columns: 1fr 340px; gap: 36px; align-items: start; }

/* ── Items ── */
.panier-items { display: flex; flex-direction: column; gap: 12px; }
.panier-item {
  background: white; border: 1px solid var(--border); border-radius: var(--radius-md);
  padding: 16px 20px; display: flex; align-items: center; gap: 16px; transition: box-shadow 0.2s;
}
.panier-item:hover { box-shadow: var(--shadow-sm); }
.item-img { width: 64px; height: 64px; border-radius: var(--radius-sm); overflow: hidden; background: var(--bg-alt); flex-shrink: 0; display: flex; align-items: center; justify-content: center; font-size: 28px; }
.item-img img { width: 100%; height: 100%; object-fit: cover; }
.item-info { flex: 1; }
.item-info h4 { font-family: var(--font-head); font-size: 15px; font-weight: 600; margin-bottom: 4px; }
.item-info p  { font-size: 13px; color: var(--text-muted); }
.item-qty { display: flex; align-items: center; gap: 0; border: 1px solid var(--border); border-radius: var(--radius-full); overflow: hidden; }
.item-qty button { background: var(--bg-alt); padding: 6px 12px; font-size: 16px; transition: background 0.15s; }
.item-qty button:hover { background: var(--border); }
.item-qty span { padding: 6px 14px; font-family: var(--font-head); font-weight: 700; font-size: 14px; min-width: 38px; text-align: center; }
.item-total { font-family: var(--font-head); font-size: 15px; font-weight: 700; min-width: 120px; text-align: right; }
.item-remove { background: none; color: var(--text-light); font-size: 16px; padding: 4px 8px; border-radius: 4px; transition: all 0.15s; }
.item-remove:hover { color: var(--danger); background: #fff5f5; }

/* ── Recap ── */
.panier-recap {
  background: white; border: 1px solid var(--border);
  border-radius: var(--radius-md); padding: 28px;
  position: sticky; top: calc(var(--nav-height) + 24px);
}
.panier-recap h3 { font-family: var(--font-head); font-size: 18px; font-weight: 700; margin-bottom: 20px; }
.recap-line { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; border-bottom: 1px solid var(--border); font-size: 14px; }
.recap-line .muted { color: var(--text-muted); font-size: 13px; }
.recap-total { display: flex; justify-content: space-between; align-items: center; padding: 16px 0; font-family: var(--font-head); font-size: 17px; }
.recap-total strong { font-size: 20px; }
.full-btn { width: 100%; justify-content: center; margin-top: 12px; }
.btn-vider { width: 100%; margin-top: 10px; background: none; color: var(--danger); font-size: 13px; padding: 8px; border-radius: var(--radius-sm); transition: background 0.2s; }
.btn-vider:hover { background: #fff5f5; }
</style>
EOF

# ─────────────────────────────────────────
# COMMANDE PAGE
# ─────────────────────────────────────────
cat > src/pages/CommandePage.vue << 'EOF'
<template>
  <div class="page-wrap commande-page">
    <h1 class="page-title fade-up">Finaliser ma commande</h1>

    <div class="commande-layout">
      <!-- Formulaire -->
      <div class="commande-form fade-up">
        <div class="form-section">
          <h3>Vos informations</h3>
          <div class="field">
            <label>Nom complet *</label>
            <input v-model="form.nom_client" placeholder="Ex: Jean Dupont" />
          </div>
          <div class="field">
            <label>Téléphone *</label>
            <input v-model="form.telephone" placeholder="Ex: 6XX XXX XXX" type="tel" />
          </div>
          <div class="field">
            <label>Adresse de livraison *</label>
            <textarea v-model="form.adresse" placeholder="Quartier, rue, point de repère…" rows="3"></textarea>
          </div>
          <div class="field">
            <label>Zone de livraison *</label>
            <select v-model="form.zone_id" @change="updateTotal">
              <option value="">— Sélectionner une zone —</option>
              <option v-for="z in zones" :key="z.id" :value="z.id">
                {{ z.nom }} — {{ formatPrice(z.frais) }}
              </option>
            </select>
          </div>
          <div class="field">
            <label>Note pour le livreur (optionnel)</label>
            <textarea v-model="form.note" placeholder="Instructions spéciales…" rows="2"></textarea>
          </div>
        </div>

        <div class="form-section">
          <h3>Mode de paiement</h3>
          <div class="paiement-opts">
            <label class="paiement-opt" :class="{ selected: form.paiement === 'livraison' }">
              <input type="radio" v-model="form.paiement" value="livraison" />
              <span>💵</span>
              <div>
                <strong>Paiement à la livraison</strong>
                <p>Payez en espèces à la réception</p>
              </div>
            </label>
            <label class="paiement-opt" :class="{ selected: form.paiement === 'mobile_money' }">
              <input type="radio" v-model="form.paiement" value="mobile_money" />
              <span>📱</span>
              <div>
                <strong>Mobile Money</strong>
                <p>MTN MoMo / Orange Money</p>
              </div>
            </label>
          </div>
        </div>

        <p v-if="erreur" class="erreur">{{ erreur }}</p>

        <button class="btn-accent" @click="passer" :disabled="loading">
          {{ loading ? 'Envoi en cours…' : '✅ Passer la commande' }}
        </button>
      </div>

      <!-- Récap panier -->
      <div class="commande-recap fade-up" style="animation-delay:0.1s">
        <h3>Ma commande</h3>
        <div class="recap-items">
          <div v-for="item in panier.items" :key="item.id" class="recap-item">
            <span class="recap-qty">{{ item.quantite }}×</span>
            <span class="recap-nom">{{ item.nom }}</span>
            <strong>{{ formatPrice(item.prix * item.quantite) }}</strong>
          </div>
        </div>
        <div class="recap-line">
          <span>Sous-total</span>
          <strong>{{ formatPrice(panier.sousTotal) }}</strong>
        </div>
        <div class="recap-line">
          <span>Livraison</span>
          <strong>{{ fraisLivraison !== null ? formatPrice(fraisLivraison) : '—' }}</strong>
        </div>
        <div class="recap-total">
          <span>Total</span>
          <strong>{{ formatPrice(panier.sousTotal + (fraisLivraison || 0)) }}</strong>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import api, { imgUrl, formatPrice } from '../services/api'
import { usePanierStore } from '../stores/panier'

const panier = usePanierStore()
const router = useRouter()
const zones  = ref([])
const loading = ref(false)
const erreur  = ref('')
const form    = ref({
  nom_client: '',
  telephone:  '',
  adresse:    '',
  zone_id:    '',
  note:       '',
  paiement:   'livraison'
})

const fraisLivraison = computed(() => {
  if (!form.value.zone_id) return null
  const z = zones.value.find(z => z.id === Number(form.value.zone_id))
  return z ? Number(z.frais) : null
})

onMounted(async () => {
  if (!panier.items.length) { router.push('/panier'); return }
  const { data } = await api.get('/zones')
  zones.value = data.filter(z => z.actif)
})

const passer = async () => {
  erreur.value = ''
  const { nom_client, telephone, adresse, zone_id } = form.value
  if (!nom_client || !telephone || !adresse || !zone_id) {
    erreur.value = 'Veuillez remplir tous les champs obligatoires.'; return
  }

  loading.value = true
  try {
    const payload = {
      nom_client, telephone, adresse,
      zone_id: Number(zone_id),
      note: form.value.note,
      paiement: form.value.paiement,
      details: panier.items.map(i => ({
        produit_id:   i.id,
        nom_produit:  i.nom,
        prix_unitaire: i.prix,
        quantite:     i.quantite,
        prix_total:   i.prix * i.quantite
      }))
    }
    const { data } = await api.post('/commandes', payload)
    panier.vider()
    router.push({ path: '/merci', query: { ref: data.reference } })
  } catch (e) {
    erreur.value = 'Une erreur est survenue. Veuillez réessayer.'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.commande-page { padding: 40px 24px 80px; }
.page-title { font-family: var(--font-head); font-size: 32px; font-weight: 800; letter-spacing: -0.02em; margin-bottom: 36px; }
.commande-layout { display: grid; grid-template-columns: 1fr 360px; gap: 36px; align-items: start; }

/* ── Form ── */
.commande-form { display: flex; flex-direction: column; gap: 28px; }
.form-section { background: white; border: 1px solid var(--border); border-radius: var(--radius-md); padding: 28px; }
.form-section h3 { font-family: var(--font-head); font-size: 17px; font-weight: 700; margin-bottom: 20px; padding-bottom: 12px; border-bottom: 1px solid var(--border); }
.field { margin-bottom: 18px; }
.field label { display: block; font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); margin-bottom: 8px; }
.field input, .field textarea, .field select {
  width: 100%; padding: 12px 16px;
  border: 2px solid var(--border); border-radius: var(--radius-sm);
  font-size: 15px; transition: border 0.2s; background: white;
}
.field input:focus, .field textarea:focus, .field select:focus { border-color: var(--accent); }

/* ── Paiement ── */
.paiement-opts { display: flex; flex-direction: column; gap: 12px; }
.paiement-opt {
  display: flex; align-items: center; gap: 14px;
  padding: 16px; border: 2px solid var(--border); border-radius: var(--radius-md);
  cursor: pointer; transition: all 0.2s;
}
.paiement-opt.selected { border-color: var(--accent); background: var(--accent-light); }
.paiement-opt input { display: none; }
.paiement-opt span { font-size: 28px; }
.paiement-opt strong { display: block; font-family: var(--font-head); font-size: 15px; margin-bottom: 2px; }
.paiement-opt p { font-size: 13px; color: var(--text-muted); }

.erreur { color: var(--danger); font-size: 14px; font-weight: 600; padding: 12px; background: #fff5f5; border-radius: var(--radius-sm); }
.btn-accent { padding: 16px 32px; font-size: 15px; }
.btn-accent:disabled { opacity: 0.6; cursor: not-allowed; }

/* ── Recap ── */
.commande-recap {
  background: white; border: 1px solid var(--border);
  border-radius: var(--radius-md); padding: 28px;
  position: sticky; top: calc(var(--nav-height) + 24px);
}
.commande-recap h3 { font-family: var(--font-head); font-size: 17px; font-weight: 700; margin-bottom: 16px; padding-bottom: 12px; border-bottom: 1px solid var(--border); }
.recap-items { margin-bottom: 16px; }
.recap-item { display: flex; align-items: center; gap: 8px; padding: 8px 0; border-bottom: 1px solid var(--border); font-size: 14px; }
.recap-qty { background: var(--bg-alt); color: var(--text-muted); padding: 2px 8px; border-radius: var(--radius-full); font-size: 12px; font-weight: 700; }
.recap-nom { flex: 1; }
.recap-line { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid var(--border); font-size: 14px; }
.recap-total { display: flex; justify-content: space-between; padding: 16px 0 0; font-family: var(--font-head); font-size: 16px; }
.recap-total strong { font-size: 20px; }
</style>
EOF

# ─────────────────────────────────────────
# MERCI PAGE
# ─────────────────────────────────────────
cat > src/pages/MerciPage.vue << 'EOF'
<template>
  <div class="merci-page">
    <div class="merci-card fade-up">
      <div class="merci-icon">🎉</div>
      <h1>Commande confirmée !</h1>
      <p>Merci pour votre commande. Notre équipe la traitera dans les plus brefs délais.</p>
      <div v-if="reference" class="ref-block">
        <span>Référence de commande</span>
        <strong>{{ reference }}</strong>
      </div>
      <div class="merci-info">
        <div class="info-item"><span>🚚</span><p>Vous recevrez un appel pour confirmer la livraison.</p></div>
        <div class="info-item"><span>📞</span><p>En cas de question : <strong>+237 6XX XXX XXX</strong></p></div>
      </div>
      <div class="merci-cta">
        <router-link to="/boutique" class="btn-accent">Continuer les achats</router-link>
        <router-link to="/" class="btn-outline">Retour à l'accueil</router-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'

const route     = useRoute()
const reference = computed(() => route.query.ref || '')
</script>

<style scoped>
.merci-page {
  min-height: 80vh; display: flex;
  align-items: center; justify-content: center;
  padding: 40px 20px;
}
.merci-card {
  background: white; border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 56px 48px;
  max-width: 540px; width: 100%; text-align: center;
  box-shadow: var(--shadow-lg);
}
.merci-icon { font-size: 72px; display: block; margin-bottom: 20px; animation: bounce 0.6s ease; }
@keyframes bounce { 0%,100%{transform:scale(1)} 50%{transform:scale(1.2)} }
.merci-card h1 { font-family: var(--font-head); font-size: 28px; font-weight: 800; margin-bottom: 12px; }
.merci-card > p { color: var(--text-muted); line-height: 1.6; margin-bottom: 28px; }
.ref-block {
  background: var(--accent-light); border: 1px solid #f5d89e;
  border-radius: var(--radius-md); padding: 16px 24px; margin-bottom: 28px;
  display: flex; flex-direction: column; gap: 6px;
}
.ref-block span { font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; color: var(--accent-dark); }
.ref-block strong { font-family: var(--font-head); font-size: 22px; font-weight: 800; color: var(--text); letter-spacing: 0.04em; }
.merci-info { display: flex; flex-direction: column; gap: 12px; margin-bottom: 32px; text-align: left; }
.info-item { display: flex; align-items: flex-start; gap: 14px; padding: 14px; background: var(--bg-alt); border-radius: var(--radius-sm); }
.info-item span { font-size: 22px; flex-shrink: 0; }
.info-item p { font-size: 14px; color: var(--text-muted); line-height: 1.5; }
.merci-cta { display: flex; flex-direction: column; gap: 12px; }
.merci-cta .btn-accent, .merci-cta .btn-outline { justify-content: center; }
</style>
EOF

# ─────────────────────────────────────────
# .ENV
# ─────────────────────────────────────────
cat > .env << 'EOF'
VITE_API_URL=http://localhost:5000/api
EOF

echo ""
echo "✅ Frontend-shop Boris iBOX créé avec succès !"
echo ""
echo "📦 Pages créées :"
echo "   • / → Accueil (hero + catégories + produits vedettes)"
echo "   • /boutique → Catalogue avec filtres sidebar"
echo "   • /produit/:slug → Détail produit + galerie"
echo "   • /panier → Panier interactif"
echo "   • /commande → Formulaire de commande"
echo "   • /merci → Confirmation de commande"
echo ""
echo "🚀 Démarrage :"
echo "   npm install"
echo "   npm run dev"
