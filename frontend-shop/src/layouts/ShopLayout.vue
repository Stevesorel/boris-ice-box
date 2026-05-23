<template>
  <div class="shop-layout">
    <!-- NAVBAR -->
    <header class="navbar" :class="{ 'navbar--scrolled': scrolled }">
      <div class="navbar__container">
        <router-link to="/" class="navbar__brand" aria-label="Boris IceBox - Accueil">
          <span class="navbar__brand-icon"></span>
          <span class="navbar__brand-text">Boris <strong>IceBox</strong></span>
        </router-link>

        <nav class="navbar__nav">
          <router-link to="/" class="navbar__link" exact-active-class="navbar__link--active">{{ $t('nav.home') }}</router-link>
          <router-link to="/boutique" class="navbar__link" active-class="navbar__link--active">{{ $t('nav.shop') }}</router-link>
          <router-link to="/suivi" class="navbar__link" active-class="navbar__link--active">{{ $t('nav.tracking') }}</router-link>
        </nav>

        <div class="navbar__actions">
          <div class="navbar__utils">
            <LangToggle />  
             <ThemeToggle />
          </div>

          <button class="navbar__icon-btn" @click="searchOpen = !searchOpen" :aria-label="$t('nav.search')">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
          </button>

          <router-link to="/panier" class="navbar__cart" :aria-label="$t('nav.cart')">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 002 1.61h9.72a2 2 0 002-1.61L23 6H6"/></svg>
            <span v-if="panier.count > 0" class="navbar__badge">{{ panier.count }}</span>
          </router-link>

          <button class="navbar__burger" @click="mobileOpen = !mobileOpen" :aria-label="$t('nav.menu')">
            <svg v-if="!mobileOpen" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
            <svg v-else width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
          </button>
        </div>
      </div>

      <Transition name="slide-down">
        <div v-if="searchOpen" class="search-bar">
          <div class="search-bar__inner">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
            <input ref="searchInputRef" v-model.trim="searchQuery" type="search" :placeholder="$t('nav.searchPlaceholder')" @keyup.enter="goSearch" />
            <button @click="searchOpen = false">✕</button>
          </div>
        </div>
      </Transition>
    </header>

    <!-- Mobile menu -->

    <Transition name="menu">
      <div v-if="mobileOpen" class="mobile-menu">
        <div class="mobile-menu__panel">
          <div class="mobile-menu__head">
            <span>Menu</span>
            <button @click="mobileOpen = false">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
          </div>
          <nav class="mobile-menu__links">
            <router-link to="/" @click="mobileOpen = false" exact-active-class="active">{{ $t('nav.home') }}</router-link>
            <router-link to="/boutique" @click="mobileOpen = false" active-class="active">{{ $t('nav.shop') }}</router-link>
            <router-link to="/suivi" @click="mobileOpen = false" active-class="active">{{ $t('nav.tracking') }}</router-link>
            <router-link to="/panier" @click="mobileOpen = false">{{ $t('nav.cart') }}</router-link>
            <LangToggle />  
             <ThemeToggle />
          </nav>
          <a href="https://wa.me/237656771727" target="_blank" class="mobile-menu__wa">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
            WhatsApp
          </a>
        </div>
      </div>
    </Transition>

    <main class="main-content"><router-view /></main>

    <!-- WhatsApp -->
    <a href="https://wa.me/237656771727" target="_blank" class="wa-fab" aria-label="WhatsApp">
      <svg width="26" height="26" viewBox="0 0 24 24" fill="currentColor">    <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/>
      </svg>
    </a>

    <ChatWidget />

    <footer class="footer">
      <div class="footer__container">
        <div class="footer__grid">
          <div class="footer__brand">
            <span class="footer__logo">❄️</span>
            <span class="footer__name">Boris <strong>IceBox</strong></span>
            <p>{{ $t('footer.desc') }}</p>
          </div>
          <div class="footer__col">
            <h4>{{ $t('footer.nav') }}</h4>
            <router-link to="/">{{ $t('nav.home') }}</router-link>
            <router-link to="/boutique">{{ $t('nav.shop') }}</router-link>
            <router-link to="/suivi">{{ $t('nav.tracking') }}</router-link>
            <router-link to="/panier">{{ $t('nav.cart') }}</router-link>
          </div>
          <div class="footer__col">
            <h4>{{ $t('footer.contact') }}</h4>
            <a href="https://wa.me/237656771727" target="_blank" class="footer__wa">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
              WhatsApp
            </a>
            <a href="tel:+237656771727">📞 +237 656 771 727</a>
            <span>📍 Yaoundé, Cameroun</span>
            <a href="mailto:contact@borisicebox.com">✉️ contact@borisicebox.com</a>
          </div>
        </div>
        <div class="footer__bottom">
          <p>© {{ new Date().getFullYear() }} Boris IceBox — {{ $t('footer.rights') }}</p>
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
import LangToggle from '@/components/LangToggle.vue'
import ChatWidget from '@/components/ChatWidget.vue'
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
.shop-layout { display: flex; flex-direction: column; min-height: 100vh; background: var(--bg-primary); }
.main-content { flex: 1; }

/* NAVBAR */
.navbar { position: sticky; top: 0; z-index: 100; background: var(--navbar-bg); backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px); border-bottom: 1px solid var(--border); transition: box-shadow 0.3s ease; }
.navbar--scrolled { box-shadow: var(--shadow-md); }
.navbar__container { display: flex; align-items: center; justify-content: space-between; max-width: 1300px; margin: 0 auto; padding: 0 20px; height: 64px; }
.navbar__brand { display: flex; align-items: center; gap: 10px; text-decoration: none; color: var(--text-primary); }
.navbar__brand-icon { font-size: 22px; }
.navbar__brand-text { font-size: 18px; font-weight: 700; }
.navbar__brand-text strong { color: var(--accent); }
.navbar__nav { display: none; gap: 32px; }
@media (min-width: 768px) { .navbar__nav { display: flex; } }
.navbar__link { text-decoration: none; font-size: 14px; font-weight: 500; color: var(--text-secondary); transition: color 0.2s; }
.navbar__link:hover { color: var(--text-primary); }
.navbar__link--active { color: var(--accent); }
.navbar__actions { display: flex; align-items: center; gap: 6px; }
.navbar__utils { display: none; gap: 4px; }
@media (min-width: 768px) { .navbar__utils { display: flex; } }
.navbar__icon-btn { width: 38px; height: 38px; border-radius: 10px; border: none; background: none; color: var(--text-secondary); cursor: pointer; display: flex; align-items: center; justify-content: center; transition: all 0.2s; }
.navbar__icon-btn:hover { background: var(--bg-secondary); color: var(--text-primary); }
.navbar__cart { position: relative; width: 38px; height: 38px; border-radius: 10px; display: flex; align-items: center; justify-content: center; color: var(--text-secondary); text-decoration: none; transition: all 0.2s; }
.navbar__cart:hover { background: var(--bg-secondary); color: var(--text-primary); }
.navbar__badge { position: absolute; top: -4px; right: -4px; min-width: 18px; height: 18px; border-radius: 999px; background: #ef4444; color: #fff; font-size: 10px; font-weight: 700; display: flex; align-items: center; justify-content: center; border: 2px solid var(--navbar-bg); }
.navbar__burger { display: flex; align-items: center; justify-content: center; width: 38px; height: 38px; border-radius: 10px; border: none; background: none; cursor: pointer; color: var(--text-primary); }
.navbar__burger:hover { background: var(--bg-secondary); }
@media (min-width: 768px) { .navbar__burger { display: none; } }

/* SEARCH */
.search-bar { border-top: 1px solid var(--border); background: var(--surface); }
.search-bar__inner { max-width: 1300px; margin: 0 auto; padding: 12px 20px; display: flex; gap: 12px; align-items: center; }
.search-bar__inner svg { color: var(--text-muted); flex-shrink: 0; }
.search-bar__inner input { flex: 1; border: none; background: transparent; font-size: 15px; color: var(--text-primary); outline: none; }
.search-bar__inner input::placeholder { color: var(--text-muted); }
.search-bar__inner button { background: none; border: none; color: var(--text-muted); cursor: pointer; padding: 6px 10px; border-radius: 8px; font-size: 16px; }
.search-bar__inner button:hover { background: var(--bg-secondary); color: var(--text-primary); }

/* MOBILE MENU */
.mobile-menu { position: fixed; inset: 0; z-index: 110; background: rgba(0,0,0,0.5); }
.mobile-menu__panel { position: absolute; top: 0; right: 0; bottom: 0; width: 300px; max-width: 85vw; background: var(--surface); display: flex; flex-direction: column; box-shadow: -4px 0 20px rgba(0,0,0,0.15); }
.mobile-menu__head { display: flex; justify-content: space-between; align-items: center; padding: 16px 20px; border-bottom: 1px solid var(--border); color: var(--text-primary); font-weight: 700; }
.mobile-menu__head button { background: none; border: none; color: var(--text-secondary); cursor: pointer; }
.mobile-menu__links { flex: 1; padding: 12px; display: flex; flex-direction: column; gap: 4px; overflow-y: auto; }
.mobile-menu__links a { padding: 14px 16px; border-radius: 12px; text-decoration: none; font-size: 15px; font-weight: 500; color: var(--text-primary); transition: background 0.15s; }
.mobile-menu__links a:hover { background: var(--bg-secondary); }
.mobile-menu__links a.active { color: var(--accent); background: var(--accent-light); }
.mobile-menu__wa { margin: 12px 16px 16px; padding: 13px; background: #25D366; color: #fff; border-radius: 14px; text-decoration: none; text-align: center; font-weight: 700; font-size: 15px; display: flex; align-items: center; justify-content: center; gap: 8px; box-shadow: 0 4px 14px rgba(37,211,102,0.3); }

/* TRANSITIONS */
.slide-down-enter-active { transition: all 0.3s ease; }
.slide-down-leave-active { transition: all 0.2s ease; }
.slide-down-enter-from, .slide-down-leave-to { opacity: 0; transform: translateY(-8px); }
.menu-enter-active { transition: opacity 0.3s ease; }
.menu-enter-active .mobile-menu__panel { transition: transform 0.3s cubic-bezier(0.4,0,0.2,1); }
.menu-leave-active { transition: opacity 0.2s ease; }
.menu-leave-active .mobile-menu__panel { transition: transform 0.2s ease; }
.menu-enter-from { opacity: 0; }
.menu-enter-from .mobile-menu__panel { transform: translateX(100%); }
.menu-leave-to { opacity: 0; }
.menu-leave-to .mobile-menu__panel { transform: translateX(100%); }

/* WHATSAPP FAB */
.wa-fab { position: fixed; bottom: 100px; right: 28px; width: 56px; height: 56px; border-radius: 18px; background: #25D366; color: #fff; display: flex; align-items: center; justify-content: center; box-shadow: 0 6px 20px rgba(37,211,102,0.4); z-index: 80; transition: all 0.3s cubic-bezier(0.4,0,0.2,1); }
.wa-fab:hover { transform: scale(1.1); box-shadow: 0 10px 28px rgba(37,211,102,0.5); border-radius: 50%; }
@media (max-width: 480px) { .wa-fab { right: 16px; bottom: 80px; width: 48px; height: 48px; } }

/* FOOTER */
.footer { background: var(--footer-bg); color: var(--footer-text); margin-top: 80px; }
.footer__container { max-width: 1300px; margin: 0 auto; padding: 56px 20px 28px; }
.footer__grid { display: grid; grid-template-columns: 1fr; gap: 36px; }
@media (min-width: 640px) { .footer__grid { grid-template-columns: 1fr 1fr; } }
@media (min-width: 900px) { .footer__grid { grid-template-columns: 2fr 1fr 1fr; gap: 48px; } }
.footer__brand { display: flex; flex-direction: column; gap: 8px; }
.footer__logo { font-size: 24px; }
.footer__name { font-size: 18px; font-weight: 700; color: #fff; }
.footer__name strong { color: var(--accent); }
.footer__brand p { font-size: 14px; color: var(--footer-text-muted); line-height: 1.6; }
.footer__col { display: flex; flex-direction: column; gap: 10px; }
.footer__col h4 { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: var(--footer-text-muted); margin-bottom: 4px; }
.footer__col a, .footer__col span { font-size: 14px; color: var(--footer-text); text-decoration: none; transition: color 0.2s; display: flex; align-items: center; gap: 6px; }
.footer__col a:hover { color: var(--accent); }
.footer__wa { color: #25D366 !important; font-weight: 600; }
.footer__bottom { border-top: 1px solid rgba(255,255,255,0.06); margin-top: 40px; padding-top: 24px; text-align: center; font-size: 13px; color: var(--footer-text-muted); }
</style>