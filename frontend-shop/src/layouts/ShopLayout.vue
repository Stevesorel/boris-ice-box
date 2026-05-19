<template>
  <div class="shop-layout">
    <!-- NAVBAR -->
    <header class="navbar" :class="{ 'navbar--scrolled': scrolled }">
      <div class="navbar__container">
        <router-link to="/" class="navbar__brand" aria-label="Boris IceBox - Accueil">
          <!-- <span class="navbar__logo" aria-hidden="true"></span> -->
          <span class="navbar__brand-text">Boris <strong>IceBox</strong></span>
        </router-link>

        <nav class="navbar__nav" aria-label="Navigation principale">
          <router-link to="/" class="navbar__link" exact-active-class="navbar__link--active">Accueil</router-link>
          <router-link to="/boutique" class="navbar__link" active-class="navbar__link--active">Boutique</router-link>
          <router-link to="/suivi" class="navbar__link" active-class="navbar__link--active">📦 Suivi</router-link>
          
        </nav>

        <div class="navbar__actions">
            <ThemeToggle />

          <button
            class="navbar__icon-btn"
            @click="searchOpen = !searchOpen"
            :aria-expanded="searchOpen"
            aria-controls="search-panel"
            aria-label="Rechercher un produit"
          >
            <span aria-hidden="true">🔍</span>
          </button>

          <router-link to="/panier" class="navbar__cart" aria-label="Panier">
            <span aria-hidden="true">🛒</span>
            <span v-if="panier.count > 0" class="navbar__badge" aria-hidden="true">{{ panier.count }}</span>
            <span v-if="panier.count > 0" class="sr-only">{{ panier.count }} article{{ panier.count > 1 ? 's' : '' }} dans le panier</span>
          </router-link>

          <button
            class="navbar__burger"
            @click="mobileOpen = !mobileOpen"
            :aria-expanded="mobileOpen"
            aria-controls="mobile-menu"
            aria-label="Menu"
          >
            <span aria-hidden="true">{{ mobileOpen ? '✕' : '☰' }}</span>
          </button>
        </div>
      </div>

      <!-- Barre de recherche -->
      <div v-if="searchOpen" id="search-panel" class="search-bar" role="search">
        <div class="search-bar__inner">
          <form @submit.prevent="goSearch" class="search-bar__form">
            <label for="search-input" class="sr-only">Rechercher un produit</label>
            <input
              id="search-input"
              ref="searchInputRef"
              v-model.trim="searchQuery"
              type="search"
              class="search-bar__input"
              placeholder="Rechercher un produit…"
              autocomplete="off"
            />
            <button type="submit" class="btn btn--primary">Rechercher</button>
            <button type="button" class="search-bar__close" @click="searchOpen = false" aria-label="Fermer la recherche">
              <span aria-hidden="true">✕</span>
            </button>
          </form>
        </div>
      </div>

      <!-- Menu mobile -->
      <nav v-if="mobileOpen" id="mobile-menu" class="mobile-nav" aria-label="Navigation mobile">
        <router-link to="/" class="mobile-nav__link" @click="mobileOpen = false" exact-active-class="mobile-nav__link--active">Accueil</router-link>
        <router-link to="/boutique" class="mobile-nav__link" @click="mobileOpen = false" active-class="mobile-nav__link--active">Boutique</router-link>
        <router-link to="/suivi" class="mobile-nav__link" @click="mobileOpen = false" active-class="mobile-nav__link--active">📦 Suivi</router-link>
        <router-link to="/panier" class="mobile-nav__link" @click="mobileOpen = false">🛒 Panier</router-link>
      </nav>
    </header>

    <main id="main-content" class="main-content">
      <router-view />
    </main>

    <!-- FOOTER -->
    <footer class="footer">
      <div class="footer__container">
        <div class="footer__grid">
          <div class="footer__brand">
            <span class="footer__logo" aria-hidden="true">📦</span>
            <span class="footer__name">Boris <strong>iBOX</strong></span>
            <p>Livraison rapide partout au Cameroun.</p>
          </div>
          <div class="footer__col">
            <h4 class="footer__title">Navigation</h4>
            <router-link to="/">Accueil</router-link>
            <router-link to="/boutique">Boutique</router-link>
            <router-link to="/suivi">Suivi</router-link>
            <router-link to="/panier">Panier</router-link>
          </div>
          <div class="footer__col">
            <h4 class="footer__title">Contact</h4>
            <a href="tel:+2376XXXXXXXX">📞 +237 6XX XXX XXX</a>
            <span>📍 Yaoundé, Cameroun</span>
            <a href="mailto:contact@ibox.cm">✉️ contact@ibox.cm</a>
          </div>
        </div>
        <div class="footer__bottom">
          <p>© {{ new Date().getFullYear() }} Boris iBOX — Tous droits réservés</p>
        </div>
      </div>
    </footer>
  </div>
</template>
<script setup>
import { ref, onMounted, onUnmounted, watch, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { usePanierStore } from '../stores/panier'
import ThemeToggle from '@/components/ThemeToggle.vue'

const panier = usePanierStore()
const router = useRouter()

const scrolled = ref(false)
const searchOpen = ref(false)
const mobileOpen = ref(false)
const searchQuery = ref('')
const searchInputRef = ref(null)

let scrollTimer = null
const onScroll = () => {
  if (scrollTimer) return
  scrollTimer = requestAnimationFrame(() => {
    scrolled.value = window.scrollY > 30
    scrollTimer = null
  })
}

// Fermer search/mobile au resize desktop
const onResize = () => {
  if (window.innerWidth >= 768) {
    mobileOpen.value = false
  }
}

// Fermer la recherche avec Escape
const onKeydown = (e) => {
  if (e.key === 'Escape') {
    if (searchOpen.value) searchOpen.value = false
    if (mobileOpen.value) mobileOpen.value = false
  }
}

onMounted(() => {
  window.addEventListener('scroll', onScroll, { passive: true })
  window.addEventListener('resize', onResize)
  document.addEventListener('keydown', onKeydown)
})

onUnmounted(() => {
  window.removeEventListener('scroll', onScroll)
  window.removeEventListener('resize', onResize)
  document.removeEventListener('keydown', onKeydown)
  if (scrollTimer) cancelAnimationFrame(scrollTimer)
})

// Focus auto sur l'input quand la barre de recherche s'ouvre
watch(searchOpen, async (isOpen) => {
  if (isOpen) {
    await nextTick()
    searchInputRef.value?.focus()
  }
})

// Rediriger vers la boutique avec le query
const goSearch = () => {
  const q = searchQuery.value.trim()
  if (!q) return
  router.push({ path: '/boutique', query: { q } })
  searchOpen.value = false
  searchQuery.value = ''
}
</script>
<style scoped>
/* ===== UTILITY: Screen reader only ===== */
.sr-only {
  position: absolute; width: 1px; height: 1px; padding: 0; margin: -1px;
  overflow: hidden; clip: rect(0,0,0,0); white-space: nowrap; border: 0;
}

/* ===== LAYOUT ===== */
.shop-layout {
  display: flex; flex-direction: column; min-height: 100vh;
  background: var(--bg-primary);
}

/* ===== NAVBAR ===== */
.navbar {
  position: sticky; top: 0; z-index: 50;
  background: var(--navbar-bg);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border-bottom: 1px solid transparent;
  transition: all 0.3s ease;
}
.navbar--scrolled {
  border-bottom-color: var(--border);
  box-shadow: var(--shadow-sm);
}
.navbar__container {
  display: flex; align-items: center; justify-content: space-between;
  max-width: 1200px; margin: 0 auto; padding: 0 16px; height: 64px;
}

/* Brand */
.navbar__brand {
  display: flex; align-items: center; gap: 8px; text-decoration: none;
  font-weight: 700; font-size: 18px; color: var(--text-primary);
}
.navbar__logo { font-size: 24px; }
.navbar__brand-text strong { color: var(--accent); }

/* Nav links */
.navbar__nav { display: none; gap: 24px; }
@media (min-width: 768px) { .navbar__nav { display: flex; } }
.navbar__link {
  text-decoration: none; font-size: 14px; font-weight: 500; color: var(--text-secondary);
  padding: 6px 0; border-bottom: 2px solid transparent;
  transition: color 0.3s, border-color 0.3s;
}
.navbar__link:hover { color: var(--text-primary); }
.navbar__link--active { color: var(--accent); border-bottom-color: var(--accent); }

/* Actions */
.navbar__actions { display: flex; align-items: center; gap: 8px; }
.navbar__icon-btn {
  background: none; border: none; font-size: 20px; padding: 8px;
  border-radius: 8px; cursor: pointer; color: var(--text-primary);
  transition: background 0.2s;
}
.navbar__icon-btn:hover { background: var(--bg-secondary); }
.navbar__cart {
  position: relative; display: flex; align-items: center; justify-content: center;
  font-size: 22px; padding: 8px; border-radius: 8px; text-decoration: none;
  color: var(--text-primary); transition: background 0.2s;
}
.navbar__cart:hover { background: var(--bg-secondary); }
.navbar__badge {
  position: absolute; top: 0; right: 0;
  min-width: 18px; height: 18px; border-radius: 999px;
  background: var(--accent); color: #fff; font-size: 10px; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.navbar__burger {
  display: flex; align-items: center; justify-content: center;
  background: none; border: none; font-size: 22px; padding: 8px;
  border-radius: 8px; cursor: pointer; color: var(--text-primary);
}
@media (min-width: 768px) { .navbar__burger { display: none; } }

/* ===== SEARCH BAR ===== */
.search-bar {
  border-top: 1px solid var(--border); background: var(--surface);
}
.search-bar__inner {
  max-width: 1200px; margin: 0 auto; padding: 12px 16px;
}
.search-bar__form {
  display: flex; gap: 8px; align-items: center;
}
.search-bar__input {
  flex: 1; padding: 10px 16px;
  border: 2px solid var(--border);
  background: var(--input-bg);
  color: var(--text-primary);
  border-radius: 999px; font-size: 15px; transition: border-color 0.2s;
  min-width: 0;
}
.search-bar__input:focus {
  border-color: var(--accent); outline: none;
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2);
}
.search-bar__input::placeholder { color: var(--text-muted); }
.btn--primary {
  background: var(--accent); color: #fff; border: none;
  padding: 10px 20px; border-radius: 999px; font-weight: 600;
  cursor: pointer; white-space: nowrap; transition: background 0.2s;
}
.btn--primary:hover { background: var(--accent-hover); }
.search-bar__close {
  background: var(--bg-secondary); border: none; color: var(--text-secondary);
  padding: 10px 14px; border-radius: 999px; cursor: pointer; font-size: 14px;
  transition: background 0.2s;
}
.search-bar__close:hover { background: var(--border); }

/* ===== MOBILE NAV ===== */
.mobile-nav {
  display: flex; flex-direction: column; gap: 4px;
  padding: 8px 16px 16px;
  border-top: 1px solid var(--border); background: var(--surface);
}
@media (min-width: 768px) { .mobile-nav { display: none; } }
.mobile-nav__link {
  padding: 12px 16px; border-radius: 8px; text-decoration: none;
  font-size: 15px; font-weight: 500; color: var(--text-primary);
  transition: background 0.15s;
}
.mobile-nav__link:hover { background: var(--bg-secondary); }
.mobile-nav__link--active { color: var(--accent); background: var(--accent-light); }

/* ===== MAIN ===== */
.main-content { flex: 1; }

/* ===== FOOTER ===== */
.footer {
  background: var(--footer-bg); color: var(--footer-text); margin-top: 80px;
}
.footer__container {
  max-width: 1200px; margin: 0 auto; padding: 48px 16px 24px;
}
.footer__grid {
  display: grid; grid-template-columns: 1fr; gap: 32px;
}
@media (min-width: 640px) {
  .footer__grid { grid-template-columns: 1fr 1fr; }
}
@media (min-width: 900px) {
  .footer__grid { grid-template-columns: 2fr 1fr 1fr; gap: 48px; }
}

.footer__logo { font-size: 28px; }
.footer__name { font-size: 20px; font-weight: 700; color: #fff; }
.footer__name strong { color: var(--accent); }
.footer__brand p { margin-top: 8px; font-size: 14px; color: var(--footer-text-muted); }
.footer__col { display: flex; flex-direction: column; gap: 8px; }
.footer__title {
  font-size: 11px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.08em; color: var(--footer-text-muted); margin-bottom: 4px;
}
.footer__col a,
.footer__col span {
  font-size: 14px; color: var(--footer-text); text-decoration: none; transition: color 0.2s;
}
.footer__col a:hover { color: var(--accent); }
.footer__bottom {
  border-top: 1px solid rgba(255,255,255,0.08); margin-top: 40px; padding-top: 20px;
  text-align: center; font-size: 13px; color: var(--footer-text-muted);
}
</style>