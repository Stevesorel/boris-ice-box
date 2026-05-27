<template>
  <div class="shop-layout">
    <!-- NAVBAR PREMIUM -->
    <header class="navbar" :class="{ 'navbar--scrolled': scrolled, 'navbar--menu-open': mobileOpen }">
      <div class="navbar__container">
        
        <!-- Logo -->
        <router-link to="/" class="navbar__brand" aria-label="Boris IceBox - Accueil">
          <span class="navbar__brand-text">
            <span class="navbar__brand-name">Boris</span>
            <span class="navbar__brand-highlight">IceBox</span>
          </span>
        </router-link>

        <!-- Navigation Desktop -->
        <nav class="navbar__nav">
          <router-link to="/" class="navbar__link" exact-active-class="navbar__link--active">
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M1 6L8 1L15 6"/><path d="M3 5V14H7V11H9V14H13V5"/></svg>
            <span>{{ $t('nav.home') }}</span>
          </router-link>
          <router-link to="/boutique" class="navbar__link" active-class="navbar__link--active">
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="1" y="1" width="6" height="6" rx="1"/><rect x="9" y="1" width="6" height="6" rx="1"/><rect x="1" y="9" width="6" height="6" rx="1"/><rect x="9" y="9" width="6" height="6" rx="1"/></svg>
            <span>{{ $t('nav.shop') }}</span>
          </router-link>
          <router-link to="/suivi" class="navbar__link" active-class="navbar__link--active">
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="8" cy="8" r="6"/><path d="M8 4V8L11 10"/></svg>
            <span>{{ $t('nav.tracking') }}</span>
          </router-link>
        </nav>

        <!-- Actions -->
        <div class="navbar__actions">
          <!-- Recherche -->
          <button class="navbar__icon-btn" @click="searchOpen = !searchOpen" :aria-label="$t('nav.search')" :title="$t('nav.search')">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
          </button>

          <!-- Panier -->
          <router-link to="/panier" class="navbar__cart" :aria-label="$t('nav.cart')" :title="$t('nav.cart')">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 002 1.61h9.72a2 2 0 002-1.61L23 6H6"/></svg>
            <Transition name="cart-badge-pop">
              <span v-if="panier.count > 0" class="navbar__badge">{{ panier.count > 99 ? '99+' : panier.count }}</span>
            </Transition>
          </router-link>

          <!-- Toggles (visibles desktop et mobile) -->
          <div class="navbar__toggles">
            <LangToggle />
            <ThemeToggle />
          </div>

          <!-- Burger Mobile -->
          <button class="navbar__burger" @click="mobileOpen = !mobileOpen" :aria-label="mobileOpen ? 'Fermer le menu' : 'Ouvrir le menu'" :title="mobileOpen ? 'Fermer' : 'Menu'">
            <div class="navbar__burger-lines" :class="{ 'navbar__burger-lines--open': mobileOpen }">
              <span></span>
              <span></span>
              <span></span>
            </div>
          </button>
        </div>
      </div>

      <!-- Barre de recherche -->
      <Transition name="search-slide">
        <div v-if="searchOpen" class="search-bar">
          <div class="search-bar__inner">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
            <input 
              ref="searchInputRef" 
              v-model.trim="searchQuery" 
              type="search" 
              :placeholder="$t('nav.searchPlaceholder')" 
              @keyup.enter="goSearch" 
              @keydown.escape="searchOpen = false"
            />
            <kbd class="search-bar__kbd">ESC</kbd>
            <button class="search-bar__close" @click="searchOpen = false" aria-label="Fermer la recherche">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
          </div>
        </div>
      </Transition>
    </header>

    <!-- Menu Mobile Premium -->
    <Transition name="mobile-menu">
      <div v-if="mobileOpen" class="mobile-overlay" @click="mobileOpen = false">
        <div class="mobile-panel" @click.stop>
          <!-- En-tête -->
          <div class="mobile-panel__header">
            <div class="mobile-panel__brand">
              <span class="mobile-panel__brand-name">Boris <strong>IceBox</strong></span>
            </div>
            <button class="mobile-panel__close" @click="mobileOpen = false" aria-label="Fermer le menu">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
          </div>

          <!-- Liens -->
          <nav class="mobile-panel__nav">
            <router-link to="/" @click="mobileOpen = false" exact-active-class="mobile-panel__link--active" class="mobile-panel__link">
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M1 8L10 1L19 8"/><path d="M3 7V18H9V14H11V14H17V7"/></svg>
              <span>{{ $t('nav.home') }}</span>
            </router-link>
            <router-link to="/boutique" @click="mobileOpen = false" active-class="mobile-panel__link--active" class="mobile-panel__link">
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="1" y="1" width="7" height="7" rx="1.5"/><rect x="12" y="1" width="7" height="7" rx="1.5"/><rect x="1" y="12" width="7" height="7" rx="1.5"/><rect x="12" y="12" width="7" height="7" rx="1.5"/></svg>
              <span>{{ $t('nav.shop') }}</span>
            </router-link>
            <router-link to="/suivi" @click="mobileOpen = false" active-class="mobile-panel__link--active" class="mobile-panel__link">
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="10" cy="10" r="8"/><path d="M10 5V10L13 13"/></svg>
              <span>{{ $t('nav.tracking') }}</span>
            </router-link>
            <router-link to="/panier" @click="mobileOpen = false" class="mobile-panel__link mobile-panel__link--cart">
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 002 1.61h9.72a2 2 0 002-1.61L23 6H6"/></svg>
              <span>{{ $t('nav.cart') }}</span>
              <span v-if="panier.count > 0" class="mobile-panel__badge">{{ panier.count }}</span>
            </router-link>
          </nav>

          <!-- Footer mobile -->
          <div class="mobile-panel__footer">
            <a href="https://wa.me/237656771727" target="_blank" class="mobile-panel__wa-btn">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
              <span>Discuter sur WhatsApp</span>
            </a>
            <div class="mobile-panel__info">
              <span>📞 +237 656 771 727</span>
              <span>📍 Yaoundé, Cameroun</span>
            </div>
          </div>
        </div>
      </div>
    </Transition>

    <!-- Contenu principal -->
    <main class="main-content">
      <router-view v-slot="{ Component, route }">
        <Transition name="page-fade" mode="out-in">
          <component :is="Component" :key="route.path" />
        </Transition>
      </router-view>
    </main>

    <!-- WhatsApp FAB -->
    <a href="https://wa.me/237656771727" target="_blank" class="wa-fab" aria-label="Contactez-nous sur WhatsApp" title="WhatsApp">
      <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
      <span class="wa-fab__pulse"></span>
    </a>

    <!-- Chat Widget -->
    <ChatWidget />

    <!-- Footer Premium -->
    <footer class="footer">
      <div class="footer__container">
        <div class="footer__grid">
          <!-- Marque -->
          <div class="footer__brand">
            <div class="footer__brand-top">
              <span class="footer__name">Boris <strong>IceBox</strong></span>
            </div>
            <p class="footer__desc">{{ $t('footer.desc') }}</p>
            <div class="footer__social">
              <a href="https://wa.me/237656771727" target="_blank" class="footer__social-link" aria-label="WhatsApp">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
              </a>
            </div>
          </div>

          <!-- Navigation -->
          <div class="footer__col">
            <h4>{{ $t('footer.nav') }}</h4>
            <router-link to="/">{{ $t('nav.home') }}</router-link>
            <router-link to="/boutique">{{ $t('nav.shop') }}</router-link>
            <router-link to="/suivi">{{ $t('nav.tracking') }}</router-link>
            <router-link to="/panier">{{ $t('nav.cart') }}</router-link>
          </div>

          <!-- Contact -->
          <div class="footer__col">
            <h4>{{ $t('footer.contact') }}</h4>
            <a href="https://wa.me/237656771727" target="_blank" class="footer__contact-item">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
              <span>WhatsApp</span>
            </a>
            <a href="tel:+237656771727" class="footer__contact-item">
              <span>📞</span>
              <span>+237 656 771 727</span>
            </a>
            <span class="footer__contact-item">
              <span>📍</span>
              <span>Yaoundé, Cameroun</span>
            </span>
            <a href="mailto:contact@borisicebox.com" class="footer__contact-item">
              <span>✉️</span>
              <span>contact@borisicebox.com</span>
            </a>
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
    scrolled.value = window.scrollY > 20
    scrollTimer = null
  })
}

const onResize = () => { 
  if (window.innerWidth >= 768) {
    mobileOpen.value = false
  }
}

const onKeydown = (e) => { 
  if (e.key === 'Escape') { 
    searchOpen.value = false
    mobileOpen.value = false 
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

// Bloquer le scroll quand le menu mobile est ouvert
watch(mobileOpen, (isOpen) => {
  document.body.style.overflow = isOpen ? 'hidden' : ''
})

watch(searchOpen, async (isOpen) => { 
  if (isOpen) { 
    await nextTick()
    searchInputRef.value?.focus() 
  }
})

const goSearch = () => {
  const q = searchQuery.value.trim()
  if (!q) return
  router.push({ path: '/boutique', query: { q } })
  searchOpen.value = false
  searchQuery.value = ''
}
</script>

<style scoped>
/* ============================================
   LAYOUT
   ============================================ */
.shop-layout { 
  display: flex; 
  flex-direction: column; 
  min-height: 100vh; 
  background: var(--bg-primary); 
}

.main-content { 
  flex: 1; 
  padding-top: 64px;
}

/* ============================================
   NAVBAR PREMIUM
   ============================================ */
.navbar { 
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  z-index: 100; 
  background: var(--navbar-bg); 
  backdrop-filter: blur(20px); 
  -webkit-backdrop-filter: blur(20px); 
  border-bottom: 1px solid transparent;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
}

.navbar--scrolled { 
  border-bottom-color: var(--border);
  box-shadow: 0 1px 3px rgba(0,0,0,0.05), 0 1px 2px rgba(0,0,0,0.06);
}

:global(.dark) .navbar--scrolled {
  box-shadow: 0 1px 3px rgba(0,0,0,0.2), 0 1px 2px rgba(0,0,0,0.3);
}

.navbar__container { 
  display: flex; 
  align-items: center; 
  justify-content: space-between; 
  max-width: 1400px; 
  margin: 0 auto; 
  padding: 0 16px; 
  height: 64px; 
  gap: 16px;
}

@media (min-width: 768px) {
  .navbar__container { padding: 0 32px; gap: 24px; }
}

/* Logo */
.navbar__brand { 
  display: flex; 
  align-items: center; 
  text-decoration: none; 
  flex-shrink: 0;
}

.navbar__brand-text {
  display: flex;
  align-items: baseline;
  gap: 2px;
}

.navbar__brand-name {
  font-size: 18px;
  font-weight: 700;
  color: var(--text-primary);
  letter-spacing: -0.02em;
}

.navbar__brand-highlight {
  font-size: 18px;
  font-weight: 800;
  color: var(--accent);
  letter-spacing: -0.02em;
}

/* Navigation Desktop */
.navbar__nav { 
  display: none; 
  gap: 4px; 
  align-items: center;
}

@media (min-width: 768px) { 
  .navbar__nav { display: flex; } 
}

.navbar__link { 
  display: flex;
  align-items: center;
  gap: 6px;
  text-decoration: none; 
  font-size: 13px; 
  font-weight: 500; 
  color: var(--text-secondary); 
  padding: 8px 14px;
  border-radius: 10px;
  transition: all 0.2s ease;
}

.navbar__link svg {
  opacity: 0.5;
  transition: opacity 0.2s ease;
}

.navbar__link:hover { 
  color: var(--text-primary); 
  background: var(--bg-secondary);
}

.navbar__link:hover svg {
  opacity: 1;
}

.navbar__link--active { 
  color: var(--accent);
  background: var(--accent-light);
  font-weight: 600;
}

.navbar__link--active svg {
  opacity: 1;
  color: var(--accent);
}

/* Actions */
.navbar__actions { 
  display: flex; 
  align-items: center; 
  gap: 2px; 
}

.navbar__icon-btn { 
  width: 38px; 
  height: 38px; 
  border-radius: 10px; 
  border: none; 
  background: none; 
  color: var(--text-secondary); 
  cursor: pointer; 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  transition: all 0.2s ease; 
}

.navbar__icon-btn:hover { 
  background: var(--bg-secondary); 
  color: var(--text-primary); 
}

/* Panier */
.navbar__cart { 
  position: relative; 
  width: 38px; 
  height: 38px; 
  border-radius: 10px; 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  color: var(--text-secondary); 
  text-decoration: none; 
  transition: all 0.2s ease; 
}

.navbar__cart:hover { 
  background: var(--bg-secondary); 
  color: var(--text-primary); 
}

.navbar__badge { 
  position: absolute; 
  top: -2px; 
  right: -2px; 
  min-width: 18px; 
  height: 18px; 
  border-radius: 999px; 
  background: #ef4444; 
  color: #fff; 
  font-size: 10px; 
  font-weight: 700; 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  border: 2px solid var(--navbar-bg); 
  padding: 0 4px;
  box-shadow: 0 2px 4px rgba(239,68,68,0.3);
}

/* Animation badge panier */
.cart-badge-pop-enter-active {
  animation: cartBadgePop 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.cart-badge-pop-leave-active {
  animation: cartBadgePop 0.2s ease reverse;
}

@keyframes cartBadgePop {
  0% { transform: scale(0); }
  50% { transform: scale(1.3); }
  100% { transform: scale(1); }
}

/* ✅ TOGGLES - VISIBLES SUR MOBILE ET DESKTOP */
.navbar__toggles {
  display: flex;
  align-items: center;
  gap: 2px;
}

/* Burger */
.navbar__burger { 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  width: 38px; 
  height: 38px; 
  border-radius: 10px; 
  border: none; 
  background: none; 
  cursor: pointer; 
  color: var(--text-primary); 
}

.navbar__burger:hover { 
  background: var(--bg-secondary); 
}

@media (min-width: 768px) { 
  .navbar__burger { display: none; } 
}

.navbar__burger-lines {
  display: flex;
  flex-direction: column;
  gap: 5px;
  width: 20px;
}

.navbar__burger-lines span {
  display: block;
  width: 100%;
  height: 2px;
  background: currentColor;
  border-radius: 2px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  transform-origin: center;
}

.navbar__burger-lines--open span:nth-child(1) {
  transform: translateY(7px) rotate(45deg);
}

.navbar__burger-lines--open span:nth-child(2) {
  opacity: 0;
  transform: scaleX(0);
}

.navbar__burger-lines--open span:nth-child(3) {
  transform: translateY(-7px) rotate(-45deg);
}

/* ============================================
   BARRE DE RECHERCHE
   ============================================ */
.search-bar { 
  border-top: 1px solid var(--border); 
  background: var(--surface); 
}

.search-bar__inner { 
  max-width: 1400px; 
  margin: 0 auto; 
  padding: 10px 16px; 
  display: flex; 
  gap: 12px; 
  align-items: center; 
}

@media (min-width: 768px) {
  .search-bar__inner { padding: 10px 32px; }
}

.search-bar__inner svg { 
  color: var(--text-muted); 
  flex-shrink: 0; 
}

.search-bar__inner input { 
  flex: 1; 
  border: none; 
  background: transparent; 
  font-size: 15px; 
  color: var(--text-primary); 
  outline: none;
  font-family: inherit;
}

.search-bar__inner input::placeholder { 
  color: var(--text-muted); 
}

.search-bar__kbd {
  display: none;
  padding: 3px 8px;
  border-radius: 5px;
  background: var(--bg-secondary);
  color: var(--text-muted);
  font-size: 11px;
  font-weight: 600;
  font-family: inherit;
  border: 1px solid var(--border);
}

@media (min-width: 768px) {
  .search-bar__kbd { display: block; }
}

.search-bar__close { 
  background: none; 
  border: none; 
  color: var(--text-muted); 
  cursor: pointer; 
  padding: 6px; 
  border-radius: 8px; 
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;
}

.search-bar__close:hover { 
  background: var(--bg-secondary); 
  color: var(--text-primary); 
}

/* Animation recherche */
.search-slide-enter-active { 
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
}

.search-slide-leave-active { 
  transition: all 0.2s ease; 
}

.search-slide-enter-from, 
.search-slide-leave-to { 
  opacity: 0; 
  transform: translateY(-10px); 
}

/* ============================================
   MENU MOBILE PREMIUM
   ============================================ */
.mobile-overlay {
  position: fixed;
  inset: 0;
  z-index: 110;
  background: rgba(0, 0, 0, 0.5);
  backdrop-filter: blur(4px);
  -webkit-backdrop-filter: blur(4px);
}

.mobile-panel {
  position: absolute;
  top: 0;
  right: 0;
  bottom: 0;
  width: 320px;
  max-width: 88vw;
  background: var(--surface);
  display: flex;
  flex-direction: column;
  box-shadow: -8px 0 32px rgba(0,0,0,0.15);
}

.mobile-panel__header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 20px;
  border-bottom: 1px solid var(--border);
}

.mobile-panel__brand-name {
  font-size: 18px;
  font-weight: 700;
  color: var(--text-primary);
}

.mobile-panel__brand-name strong {
  color: var(--accent);
}

.mobile-panel__close {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  border: none;
  background: var(--bg-secondary);
  color: var(--text-secondary);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;
}

.mobile-panel__close:hover {
  background: var(--border);
  color: var(--text-primary);
}

.mobile-panel__nav {
  flex: 1;
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 2px;
  overflow-y: auto;
}

.mobile-panel__link {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 16px;
  border-radius: 12px;
  text-decoration: none;
  font-size: 15px;
  font-weight: 500;
  color: var(--text-primary);
  transition: all 0.2s ease;
}

.mobile-panel__link svg {
  opacity: 0.5;
  transition: opacity 0.2s ease;
}

.mobile-panel__link:hover {
  background: var(--bg-secondary);
}

.mobile-panel__link:hover svg {
  opacity: 1;
}

.mobile-panel__link--active {
  color: var(--accent);
  background: var(--accent-light);
  font-weight: 600;
}

.mobile-panel__link--active svg {
  opacity: 1;
  color: var(--accent);
}

.mobile-panel__link--cart {
  position: relative;
}

.mobile-panel__badge {
  margin-left: auto;
  min-width: 22px;
  height: 22px;
  border-radius: 999px;
  background: #ef4444;
  color: #fff;
  font-size: 11px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0 6px;
}

.mobile-panel__footer {
  padding: 16px;
  border-top: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.mobile-panel__wa-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  padding: 14px;
  background: #25D366;
  color: #fff;
  border-radius: 14px;
  text-decoration: none;
  font-weight: 700;
  font-size: 15px;
  box-shadow: 0 4px 16px rgba(37,211,102,0.3);
  transition: all 0.3s ease;
}

.mobile-panel__wa-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(37,211,102,0.4);
}

.mobile-panel__info {
  display: flex;
  flex-direction: column;
  gap: 4px;
  font-size: 12px;
  color: var(--text-muted);
  text-align: center;
}

/* Animations menu mobile */
.mobile-menu-enter-active {
  transition: opacity 0.3s ease;
}

.mobile-menu-enter-active .mobile-panel {
  transition: transform 0.35s cubic-bezier(0.4, 0, 0.2, 1);
}

.mobile-menu-leave-active {
  transition: opacity 0.25s ease;
}

.mobile-menu-leave-active .mobile-panel {
  transition: transform 0.25s ease;
}

.mobile-menu-enter-from {
  opacity: 0;
}

.mobile-menu-enter-from .mobile-panel {
  transform: translateX(100%);
}

.mobile-menu-leave-to {
  opacity: 0;
}

.mobile-menu-leave-to .mobile-panel {
  transform: translateX(100%);
}

/* ============================================
   PAGE TRANSITION
   ============================================ */
.page-fade-enter-active,
.page-fade-leave-active {
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.page-fade-enter-from {
  opacity: 0;
  transform: translateY(10px);
}

.page-fade-leave-to {
  opacity: 0;
  transform: translateY(-10px);
}

/* ============================================
   WHATSAPP FAB
   ============================================ */
.wa-fab { 
  position: fixed; 
  bottom: 24px; 
  right: 24px; 
  width: 56px; 
  height: 56px; 
  border-radius: 16px; 
  background: #25D366; 
  color: #fff; 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  box-shadow: 0 4px 20px rgba(37,211,102,0.4); 
  z-index: 80; 
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
  overflow: hidden;
}

.wa-fab:hover { 
  transform: scale(1.08); 
  border-radius: 50%;
  box-shadow: 0 8px 28px rgba(37,211,102,0.5); 
}

.wa-fab__pulse {
  position: absolute;
  inset: -4px;
  border-radius: 20px;
  border: 2px solid #25D366;
  opacity: 0;
  animation: waPulse 2s ease-out infinite;
}

@keyframes waPulse {
  0% { transform: scale(1); opacity: 0.6; }
  100% { transform: scale(1.4); opacity: 0; }
}

@media (max-width: 480px) { 
  .wa-fab { 
    right: 16px; 
    bottom: 16px; 
    width: 48px; 
    height: 48px; 
    border-radius: 14px;
  }
}

/* ============================================
   FOOTER PREMIUM
   ============================================ */
.footer { 
  background: var(--footer-bg); 
  color: var(--footer-text); 
  margin-top: 80px; 
  border-top: 1px solid var(--border);
}

.footer__container { 
  max-width: 1400px; 
  margin: 0 auto; 
  padding: 56px 20px 28px; 
}

@media (min-width: 768px) {
  .footer__container { padding: 56px 32px 28px; }
}

.footer__grid { 
  display: grid; 
  grid-template-columns: 1fr; 
  gap: 40px; 
}

@media (min-width: 640px) { 
  .footer__grid { grid-template-columns: 1fr 1fr; } 
}

@media (min-width: 900px) { 
  .footer__grid { grid-template-columns: 2fr 1fr 1fr; gap: 56px; } 
}

.footer__brand { 
  display: flex; 
  flex-direction: column; 
  gap: 12px; 
}

.footer__name { 
  font-size: 22px; 
  font-weight: 700; 
  color: #fff; 
}

.footer__name strong { 
  color: var(--accent); 
}

.footer__desc { 
  font-size: 14px; 
  color: var(--footer-text-muted); 
  line-height: 1.7; 
  max-width: 360px;
}

.footer__social {
  display: flex;
  gap: 8px;
  margin-top: 4px;
}

.footer__social-link {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  background: rgba(255,255,255,0.05);
  color: #25D366;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;
}

.footer__social-link:hover {
  background: #25D366;
  color: #fff;
  transform: translateY(-2px);
}

.footer__col { 
  display: flex; 
  flex-direction: column; 
  gap: 12px; 
}

.footer__col h4 { 
  font-size: 11px; 
  font-weight: 700; 
  text-transform: uppercase; 
  letter-spacing: 0.1em; 
  color: var(--footer-text-muted); 
  margin-bottom: 6px; 
}

.footer__col a { 
  font-size: 14px; 
  color: var(--footer-text); 
  text-decoration: none; 
  transition: color 0.2s ease; 
}

.footer__col a:hover { 
  color: var(--accent); 
}

.footer__contact-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  color: var(--footer-text);
  text-decoration: none;
}

a.footer__contact-item:hover {
  color: var(--accent);
}

.footer__bottom { 
  border-top: 1px solid rgba(255,255,255,0.06); 
  margin-top: 48px; 
  padding-top: 24px; 
  text-align: center; 
  font-size: 13px; 
  color: var(--footer-text-muted); 
}

/* ============================================
   RESPONSIVE GLOBAL
   ============================================ */
@media (max-width: 480px) {
  .navbar__container {
    padding: 0 12px;
    gap: 8px;
  }
  
  .navbar__brand-name,
  .navbar__brand-highlight {
    font-size: 16px;
  }
  
  .footer { margin-top: 56px; }
  .footer__container { padding: 40px 16px 24px; }
}
</style>