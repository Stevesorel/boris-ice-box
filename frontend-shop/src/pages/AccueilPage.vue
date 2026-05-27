<template>
  <div class="home">

    <!-- ========================================== -->
    <!-- HERO AVEC CARROUSEL 30 IMAGES              -->
    <!-- ========================================== -->
    <section 
      class="hero"
      @mouseenter="pauseAutoplay"
      @mouseleave="startAutoplay"
    >
      <!-- Carrousel -->
      <div class="hero__carousel" aria-hidden="true">
        <div
          class="hero__carousel-track"
          :style="{
            transform: `translateX(-${currentIndex * 100}%)`,
            transition: isTransitioning
              ? 'transform 0.5s cubic-bezier(0.4, 0, 0.2, 1)'
              : 'none'
          }"
          @transitionend="handleTransitionEnd"
        >
          <div class="hero__carousel-slide" :style="{ backgroundImage: `url(${carouselImages[carouselImages.length - 1]})` }"></div>
          <div v-for="(img, index) in carouselImages" :key="'img-' + index" class="hero__carousel-slide" :style="{ backgroundImage: `url(${img})` }"></div>
          <div class="hero__carousel-slide" :style="{ backgroundImage: `url(${carouselImages[0]})` }"></div>
        </div>
      </div>

      <!-- Overlay -->
      <div class="hero__overlay"></div>

      <!-- Flèches -->
      <button class="hero__arrow hero__arrow--left" @click="prevSlide" :aria-label="$t('carousel.prev')">
        <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M13 4L6 10L13 16"/></svg>
      </button>
      <button class="hero__arrow hero__arrow--right" @click="nextSlide" :aria-label="$t('carousel.next')">
        <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M7 4L14 10L7 16"/></svg>
      </button>

      <!-- Indicateurs -->
      <div class="hero__indicators" role="tablist" :aria-label="$t('carousel.nav')">
        <button v-for="(img, index) in carouselImages" :key="'dot-' + index" :class="['hero__indicator', { 'hero__indicator--active': index === realIndex }]" @click="goToSlide(index)" :aria-label="$t('carousel.goTo', { n: index + 1 })" role="tab"></button>
      </div>

      <!-- Contenu -->
      <div class="hero__container">
        <div class="hero__content">
          <span class="hero__badge">
            <span aria-hidden="true">🚚</span>
            {{ $t('hero.badge') }}
          </span>
          <h1 class="hero__title">
            {{ $t('hero.titleLine1') }}<br>{{ $t('hero.titleLine2') }}<br><em>{{ $t('hero.titleHighlight') }}</em>
          </h1>
          <p class="hero__desc">
            {{ $t('hero.desc') }}
          </p>
          <p class="hero__desc">
            <strong>{{ $t('hero.promo') }}</strong>
          </p>
          <div class="hero__actions">
            <router-link to="/boutique" class="hero__btn hero__btn--primary">
              {{ $t('hero.cta') }}
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 4L11 8L6 12"/></svg>
            </router-link>
            <router-link to="/panier" class="hero__btn hero__btn--outline">
              <span aria-hidden="true">🛒</span>
              {{ $t('hero.cart') }}
            </router-link>
          </div>
        </div>
        <div class="hero__visual">
          <div class="hero__card">
            <span class="hero__card-emoji" aria-hidden="true">🇨🇲️</span>
            <div class="hero__card-info">
              <strong>{{ $t('hero.cardTitle') }}</strong>
              <span></span>
            </div>
          </div>
          <div class="hero__shape"></div>
        </div>
      </div>
    </section>

    <!-- ========================================== -->
    <!-- CATÉGORIES -->
    <!-- ========================================== -->
    <section class="section section--categories">
      <div class="section__bg" :style="{ backgroundImage: `url(${bgCategories})` }"></div>
      <div class="section__overlay"></div>
      <div class="section__container">
        <div class="section__header">
          <h2 class="section__title">{{ $t('home.categories') }}</h2>
          <router-link to="/boutique" class="section__link">
            {{ $t('home.seeAll') }}
            <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M5 3L9 7L5 11"/></svg>
          </router-link>
        </div>
        <div v-if="loadingCats" class="categories-grid">
          <div v-for="i in 4" :key="i" class="skeleton skeleton--cat"></div>
        </div>
        <div v-else class="categories-grid">
          <router-link
            v-for="cat in categories"
            :key="cat.id"
            :to="{ path: '/boutique', query: { cat: cat.id } }"
            class="category-card"
          >
            <span class="category-card__icon" aria-hidden="true">🏷️</span>
            <span class="category-card__name">{{ cat.nom }}</span>
          </router-link>
        </div>
      </div>
    </section>

    <!-- ========================================== -->
    <!-- PRODUITS VEDETTES - NOUVEAUTÉS CORRIGÉES   -->
    <!-- ========================================== -->
    <section class="nouveautes">
      <!-- Fond décoratif -->
      <div class="nouveautes__bg">
        <div class="nouveautes__bg-gradient"></div>
        <div class="nouveautes__bg-pattern"></div>
      </div>

      <!-- Particules animées -->
      <div class="nouveautes__particles">
        <span v-for="i in 10" :key="i" class="nouveautes__particle" :style="{ 
          left: (i * 9 + Math.random() * 8) + '%', 
          animationDelay: Math.random() * 6 + 's',
          animationDuration: (7 + Math.random() * 5) + 's'
        }"></span>
      </div>

      <div class="nouveautes__container">
        
        <!-- En-tête -->
        <div class="nouveautes__header">
          <div class="nouveautes__header-top">
            <span class="nouveautes__badge">
              <span class="nouveautes__badge-dot"></span>
              ✨ Nouveautés
            </span>
            <span v-if="!loadingProds && produits.length" class="nouveautes__count">
              {{ produits.length }} produit{{ produits.length > 1 ? 's' : '' }}
            </span>
          </div>
          
          <h2 class="nouveautes__title">
            Fraîchement arrivés,<br>
            <span class="nouveautes__title-highlight">rien que pour vous</span>
          </h2>
          
          <p class="nouveautes__desc">
            Découvrez nos dernières pépites sélectionnées avec soin.
          </p>

          <router-link to="/boutique" class="nouveautes__link">
            <span>Voir toutes les nouveautés</span>
            <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <path d="M3 9H15M11 5L15 9L11 13"/>
            </svg>
          </router-link>
        </div>

        <!-- Skeleton loading -->
        <div v-if="loadingProds" class="nouveautes__grid">
          <div v-for="i in 5" :key="i" class="nouveautes__skeleton">
            <div class="nouveautes__skeleton-img"></div>
            <div class="nouveautes__skeleton-body">
              <div class="nouveautes__skeleton-line nouveautes__skeleton-line--short"></div>
              <div class="nouveautes__skeleton-line"></div>
              <div class="nouveautes__skeleton-line nouveautes__skeleton-line--medium"></div>
            </div>
          </div>
        </div>

        <!-- Grille produits -->
        <div v-else-if="produits.length" class="nouveautes__grid">
          <TransitionGroup name="nouveautes-list">
            <div 
              v-for="(p, index) in produits" 
              :key="p.id" 
              class="nouveautes__item"
              :style="{ animationDelay: index * 0.1 + 's' }"
            >
              <span class="nouveautes__item-badge">
                <svg width="10" height="10" viewBox="0 0 10 10" fill="currentColor"><path d="M5 0L6 3.5L9.5 4.5L6 5.5L5 9L4 5.5L0.5 4.5L4 3.5Z"/></svg>
                Nouveau
              </span>
              <ProduitCard :produit="p" />
            </div>
          </TransitionGroup>
        </div>

        <!-- État vide -->
        <div v-else class="nouveautes__empty">
          <div class="nouveautes__empty-icon">
            <svg width="48" height="48" viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
              <rect x="6" y="6" width="36" height="36" rx="6"/>
              <path d="M15 21L21 27L33 15"/>
            </svg>
          </div>
          <h3 class="nouveautes__empty-title">Aucune nouveauté pour le moment</h3>
          <p class="nouveautes__empty-desc">Revenez bientôt, nous ajoutons régulièrement de nouveaux produits !</p>
        </div>

      </div>
    </section>

    <!-- ========================================== -->
    <!-- AVANTAGES -->
    <!-- ========================================== -->
    <section class="section section--features">
      <div class="section__bg" :style="{ backgroundImage: `url(${bgFeatures})` }"></div>
      <div class="section__overlay"></div>

      <div class="section__container">
        <div class="section__header section__header--centered">
          <span class="section__badge">💎 Pourquoi nous choisir</span>
          <h2 class="section__title section__title--large">L'excellence à chaque étape</h2>
        </div>

        <div class="features-grid">
          <article class="feature">
            <div class="feature__icon-wrap">
              <div class="feature__icon-circle"></div>
              <span class="feature__icon" aria-hidden="true">🚚</span>
            </div>
            <div class="feature__content">
              <h3 class="feature__title">{{ $t('home.advantages.delivery') }}</h3>
              <p class="feature__desc">{{ $t('home.advantages.deliveryDesc') }}</p>
            </div>
            <div class="feature__hover-line"></div>
          </article>

          <article class="feature">
            <div class="feature__icon-wrap">
              <div class="feature__icon-circle"></div>
              <span class="feature__icon" aria-hidden="true">✅</span>
            </div>
            <div class="feature__content">
              <h3 class="feature__title">{{ $t('home.advantages.verified') }}</h3>
              <p class="feature__desc">{{ $t('home.advantages.verifiedDesc') }}</p>
            </div>
            <div class="feature__hover-line"></div>
          </article>

          <article class="feature">
            <div class="feature__icon-wrap">
              <div class="feature__icon-circle"></div>
              <span class="feature__icon" aria-hidden="true">🔒</span>
            </div>
            <div class="feature__content">
              <h3 class="feature__title">{{ $t('home.advantages.secure') }}</h3>
              <p class="feature__desc">{{ $t('home.advantages.secureDesc') }}</p>
            </div>
            <div class="feature__hover-line"></div>
          </article>

          <article class="feature">
            <div class="feature__icon-wrap">
              <div class="feature__icon-circle"></div>
              <span class="feature__icon" aria-hidden="true">💬</span>
            </div>
            <div class="feature__content">
              <h3 class="feature__title">{{ $t('home.advantages.support') }}</h3>
              <p class="feature__desc">{{ $t('home.advantages.supportDesc') }}</p>
            </div>
            <div class="feature__hover-line"></div>
          </article>
        </div>
      </div>
    </section>

  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import api from '../services/api'
import ProduitCard from '../components/ProduitCard.vue'
import { useSocket } from '../composables/useSocket'

const { on } = useSocket()

// ============================================
// IMAGES
// ============================================
const carouselImages = Array.from({ length: 30 }, (_, i) =>
  `/images/carousel/carousel-${i + 1}.jpg`
)

const bgCategories = '/images/bg-categories.jpg'
const bgProducts   = '/images/bg-products.jpg'
const bgFeatures   = '/images/bg-features.jpg'

// ============================================
// CARROUSEL
// ============================================
const currentIndex = ref(1)
const isTransitioning = ref(true)
let autoplayInterval = null
const AUTOPLAY_DELAY = 2500

const realIndex = computed(() => {
  if (currentIndex.value === 0) return carouselImages.length - 1
  if (currentIndex.value === carouselImages.length + 1) return 0
  return currentIndex.value - 1
})

on('produit:added', (nouveauProduit) => {
  if (!produits.value.find(p => p.id === nouveauProduit.id)) {
    produits.value.unshift(nouveauProduit)
    // Garder seulement les 5 plus récents
    if (produits.value.length > 5) {
      produits.value = produits.value.slice(0, 5)
    }
  }
})

const goToSlide = (index) => {
  isTransitioning.value = true
  currentIndex.value = index + 1
  resetAutoplay()
}

const nextSlide = () => {
  if (currentIndex.value >= carouselImages.length + 1) return
  isTransitioning.value = true
  currentIndex.value++
  resetAutoplay()
}

const prevSlide = () => {
  if (currentIndex.value <= 0) return
  isTransitioning.value = true
  currentIndex.value--
  resetAutoplay()
}

const handleTransitionEnd = () => {
  if (currentIndex.value === carouselImages.length + 1) {
    isTransitioning.value = false
    currentIndex.value = 1
  } else if (currentIndex.value === 0) {
    isTransitioning.value = false
    currentIndex.value = carouselImages.length
  }
}

const startAutoplay = () => { autoplayInterval = setInterval(nextSlide, AUTOPLAY_DELAY) }
const pauseAutoplay = () => { if (autoplayInterval) clearInterval(autoplayInterval) }
const resetAutoplay = () => { pauseAutoplay(); startAutoplay() }

// ============================================
// DONNÉES API
// ============================================
const categories  = ref([])
const produits    = ref([])
const loadingCats = ref(true)
const loadingProds = ref(true)

const loadData = async () => {
  try {
    const [cats, prods] = await Promise.all([
      api.get('/categories'),
      api.get('/produits')
    ])
    categories.value = cats.data.filter(c => c.actif).slice(0, 8)
    // Trier par date décroissante et prendre les 5 plus récents
    produits.value = prods.data.produits
      .filter(p => p.actif)
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
      .slice(0, 5)
  } catch (error) {
    console.error('Erreur de chargement:', error)
  } finally {
    loadingCats.value  = false
    loadingProds.value = false
  }
}

onMounted(() => { startAutoplay(); loadData() })
onUnmounted(() => { pauseAutoplay() })
</script>

<style scoped>
/* ============================================
   HERO
   ============================================ */
.hero {
  position: relative;
  min-height: 550px;
  display: flex;
  align-items: center;
  overflow: hidden;
}

@media (min-width: 768px) { .hero { min-height: 600px; } }
@media (min-width: 1024px) { .hero { min-height: 650px; } }

.hero__carousel { position: absolute; inset: 0; z-index: 0; }
.hero__carousel-track { display: flex; height: 100%; will-change: transform; }
.hero__carousel-slide { min-width: 100%; height: 100%; background-size: cover; background-position: center; background-repeat: no-repeat; }

.hero__overlay {
  position: absolute; inset: 0;
  background: linear-gradient(135deg, rgba(0,0,0,0.8) 0%, rgba(0,0,0,0.5) 50%, rgba(0,0,0,0.75) 100%);
  z-index: 1; pointer-events: none;
}
:global(.dark) .hero__overlay { background: linear-gradient(135deg, rgba(0,0,0,0.85) 0%, rgba(0,0,0,0.55) 50%, rgba(0,0,0,0.8) 100%); }
:global(:root:not(.dark)) .hero__overlay { background: linear-gradient(135deg, rgba(255,255,255,0.75) 0%, rgba(255,255,255,0.6) 50%, rgba(255,255,255,0.72) 100%); }

.hero__arrow {
  position: absolute; top: 50%; z-index: 3;
  width: 44px; height: 44px; border-radius: 50%;
  border: 2px solid rgba(255,255,255,0.3); background: rgba(0,0,0,0.25);
  backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px);
  color: #fff; display: flex; align-items: center; justify-content: center;
  cursor: pointer; opacity: 0; transform: translateY(-50%); transition: all 0.25s ease;
}
.hero:hover .hero__arrow, .hero__arrow:focus { opacity: 1; }
.hero__arrow--left  { left: 12px; }
.hero__arrow--right { right: 12px; }
.hero__arrow:hover { background: rgba(255,255,255,0.25); border-color: rgba(255,255,255,0.6); transform: translateY(-50%) scale(1.05); }
:global(:root:not(.dark)) .hero__arrow { background: rgba(0,0,0,0.05); border-color: rgba(0,0,0,0.15); color: #333; }
:global(:root:not(.dark)) .hero__arrow:hover { background: rgba(0,0,0,0.1); border-color: var(--accent); }
@media (max-width: 768px) { .hero__arrow { display: none; } }

.hero__indicators {
  position: absolute; bottom: 20px; left: 50%; transform: translateX(-50%);
  display: flex; gap: 4px; z-index: 3; max-width: 80%; overflow-x: auto;
  padding: 6px 10px; border-radius: 20px; background: rgba(0,0,0,0.2);
  backdrop-filter: blur(6px); -webkit-backdrop-filter: blur(6px); scrollbar-width: none;
}
.hero__indicators::-webkit-scrollbar { display: none; }
.hero__indicator {
  min-width: 6px; width: 6px; height: 6px; border-radius: 50%;
  border: 1.5px solid rgba(255,255,255,0.5); background: transparent;
  cursor: pointer; transition: all 0.25s ease; padding: 0; flex-shrink: 0;
}
.hero__indicator--active { background: #fff; border-color: #fff; transform: scale(1.4); box-shadow: 0 0 8px rgba(255,255,255,0.4); }

.hero__container {
  position: relative; z-index: 2; width: 100%; max-width: 1200px;
  margin: 0 auto; padding: 0 20px;
  display: grid; grid-template-columns: 1fr; gap: 32px; align-items: center;
}
@media (min-width: 768px) { .hero__container { grid-template-columns: 1fr 1fr; gap: 40px; } }

.hero__badge {
  display: inline-flex; align-items: center; gap: 6px;
  background: rgba(255,255,255,0.15); backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px);
  color: #fff; padding: 8px 16px; border-radius: 999px; font-size: 13px; font-weight: 600;
  margin-bottom: 16px; border: 1px solid rgba(255,255,255,0.2);
}
:global(:root:not(.dark)) .hero__badge { background: rgba(0,0,0,0.04); color: #111827; border-color: rgba(0,0,0,0.1); }

.hero__title { font-size: clamp(28px, 4.5vw, 52px); font-weight: 800; line-height: 1.1; letter-spacing: -0.02em; color: #fff; margin-bottom: 14px; text-shadow: 0 2px 10px rgba(0,0,0,0.3); }
:global(:root:not(.dark)) .hero__title { color: #111827; text-shadow: none; }
.hero__title em { color: #60a5fa; font-style: normal; }
:global(:root:not(.dark)) .hero__title em { color: var(--accent); }

.hero__desc { color: rgba(255,255,255,0.9); font-size: 16px; line-height: 1.6; max-width: 420px; margin-bottom: 24px; }
:global(:root:not(.dark)) .hero__desc { color: #374151; }

.hero__actions { display: flex; gap: 10px; flex-wrap: wrap; }

.hero__btn { display: inline-flex; align-items: center; gap: 6px; padding: 13px 26px; border-radius: 999px; font-weight: 600; font-size: 14px; text-decoration: none; transition: all 0.3s ease; }
.hero__btn--primary { background: #3b82f6; color: #fff; box-shadow: 0 4px 15px rgba(59,130,246,0.35); }
.hero__btn--primary:hover { background: #2563eb; transform: translateY(-2px); box-shadow: 0 6px 20px rgba(59,130,246,0.45); }
.hero__btn--outline { background: rgba(255,255,255,0.1); backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px); color: #fff; border: 2px solid rgba(255,255,255,0.3); }
.hero__btn--outline:hover { background: rgba(255,255,255,0.2); border-color: #fff; transform: translateY(-2px); }
:global(:root:not(.dark)) .hero__btn--outline { background: rgba(0,0,0,0.03); color: #374151; border-color: rgba(0,0,0,0.15); }
:global(:root:not(.dark)) .hero__btn--outline:hover { background: rgba(0,0,0,0.06); border-color: var(--accent); color: var(--accent); }

.hero__visual { position: relative; display: flex; align-items: center; justify-content: center; min-height: 200px; }
@media (min-width: 768px) { .hero__visual { min-height: 280px; } }
.hero__shape { position: absolute; width: 200px; height: 200px; background: radial-gradient(circle, rgba(59,130,246,0.15) 0%, transparent 70%); border-radius: 50%; animation: pulse 4s ease-in-out infinite; }
@media (min-width: 768px) { .hero__shape { width: 280px; height: 280px; } }

.hero__card { position: relative; z-index: 1; background: rgba(255,255,255,0.12); backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px); border-radius: 16px; padding: 20px 26px; display: flex; align-items: center; gap: 14px; border: 1px solid rgba(255,255,255,0.18); transition: all 0.3s ease; }
.hero__card:hover { transform: translateY(-3px); }
:global(:root:not(.dark)) .hero__card { background: rgba(255,255,255,0.9); border-color: rgba(0,0,0,0.06); box-shadow: 0 10px 30px rgba(0,0,0,0.05); }
.hero__card-emoji { font-size: 32px; animation: bounce 2s ease-in-out infinite; }
@media (min-width: 768px) { .hero__card-emoji { font-size: 40px; } }
.hero__card-info strong { font-size: 16px; font-weight: 700; color: #fff; }
:global(:root:not(.dark)) .hero__card-info strong { color: #111827; }
.hero__card-info span { color: rgba(255,255,255,0.7); font-size: 12px; margin-top: 2px; }
:global(:root:not(.dark)) .hero__card-info span { color: #6b7280; }

/* ============================================
   SECTIONS COMMUNES
   ============================================ */
.section { position: relative; padding: 60px 0; overflow: hidden; }
@media (min-width: 768px) { .section { padding: 70px 0; } }

.section__bg { position: absolute; inset: 0; background-size: cover; background-position: center; background-repeat: no-repeat; z-index: 0; }
.section__overlay { position: absolute; inset: 0; z-index: 1; pointer-events: none; background: rgba(0,0,0,0.65); }
.section__overlay--lighter { background: rgba(0,0,0,0.5); }
:global(:root:not(.dark)) .section__overlay { background: rgba(255,255,255,0.8); }
:global(:root:not(.dark)) .section__overlay--lighter { background: rgba(255,255,255,0.72); }

.section__container { position: relative; z-index: 2; max-width: 1200px; margin: 0 auto; padding: 0 20px; }

.section__header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 28px; flex-wrap: wrap; gap: 10px; }
.section__header--centered { justify-content: center; text-align: center; flex-direction: column; }
.section__header-left { display: flex; flex-direction: column; gap: 6px; }

.section__badge {
  display: inline-block; background: rgba(255,255,255,0.15); backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px);
  color: #fff; padding: 5px 14px; border-radius: 999px; font-size: 12px; font-weight: 700;
  text-transform: uppercase; letter-spacing: 0.05em; border: 1px solid rgba(255,255,255,0.2); width: fit-content;
}
:global(:root:not(.dark)) .section__badge { background: rgba(0,0,0,0.04); color: var(--accent); border-color: rgba(0,0,0,0.08); }

.section__title { font-size: 24px; font-weight: 700; color: #fff; text-shadow: 0 1px 4px rgba(0,0,0,0.3); }
:global(:root:not(.dark)) .section__title { color: #111827; text-shadow: none; }
@media (min-width: 768px) { .section__title { font-size: 28px; } }
.section__title--large { font-size: 28px !important; }
@media (min-width: 768px) { .section__title--large { font-size: 34px !important; } }

.section__link { display: inline-flex; align-items: center; gap: 4px; font-size: 14px; font-weight: 600; color: #93c5fd; text-decoration: none; transition: all 0.2s ease; }
:global(:root:not(.dark)) .section__link { color: var(--accent); }
.section__link:hover { gap: 8px; color: #fff; }
:global(:root:not(.dark)) .section__link:hover { color: var(--accent-hover); }

/* Particules */
.section__particles { position: absolute; inset: 0; z-index: 1; pointer-events: none; overflow: hidden; }
.particle { position: absolute; bottom: -20px; width: 4px; height: 4px; background: rgba(255,255,255,0.3); border-radius: 50%; animation: particleFloat 6s ease-in-out infinite; }
@keyframes particleFloat { 0%{transform:translateY(0) scale(1);opacity:0} 20%{opacity:1} 80%{opacity:1} 100%{transform:translateY(-400px) scale(0);opacity:0} }

/* ============================================
   CATÉGORIES
   ============================================ */
.categories-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (min-width: 540px) { .categories-grid { grid-template-columns: repeat(3, 1fr); gap: 14px; } }
@media (min-width: 768px) { .categories-grid { grid-template-columns: repeat(4, 1fr); gap: 16px; } }

.category-card { background: rgba(255,255,255,0.12); backdrop-filter: blur(12px); -webkit-backdrop-filter: blur(12px); border: 1px solid rgba(255,255,255,0.18); border-radius: 16px; padding: 24px 16px; display: flex; flex-direction: column; align-items: center; gap: 10px; text-decoration: none; color: #fff; font-weight: 600; font-size: 14px; transition: all 0.3s ease; text-shadow: 0 1px 3px rgba(0,0,0,0.2); }
.category-card:hover { background: rgba(255,255,255,0.22); border-color: rgba(255,255,255,0.4); transform: translateY(-4px); box-shadow: 0 12px 28px rgba(0,0,0,0.2); }
:global(:root:not(.dark)) .category-card { background: rgba(255,255,255,0.8); border-color: rgba(0,0,0,0.06); color: #374151; text-shadow: none; }
:global(:root:not(.dark)) .category-card:hover { background: #fff; border-color: var(--accent); color: var(--accent); box-shadow: 0 12px 28px rgba(0,0,0,0.08); }
.category-card__icon { font-size: 30px; }
.category-card__name { text-align: center; font-size: 14px; }

/* ============================================
   PRODUITS (ANCIENNE SECTION - GARDÉE POUR COMPATIBILITÉ)
   ============================================ */
.products-grid { display: grid; grid-template-columns: repeat(1, 1fr); gap: 20px; }
@media (min-width: 500px) { .products-grid { grid-template-columns: repeat(2, 1fr); gap: 24px; } }
@media (min-width: 900px) { .products-grid { grid-template-columns: repeat(4, 1fr); gap: 24px; } }

.product-wrapper { transition: all 0.3s ease; }
.products-list-enter-active { transition: all 0.5s cubic-bezier(0.4,0,0.2,1); }
.products-list-leave-active { transition: all 0.3s ease; }
.products-list-enter-from { opacity: 0; transform: translateY(20px) scale(0.95); }
.products-list-leave-to { opacity: 0; transform: scale(0.9); }

/* ============================================
   NOUVEAUTÉS - CORRIGÉ - TAILLES UNIFORMES
   ============================================ */
.nouveautes {
  position: relative;
  padding: 80px 0 100px;
  overflow: hidden;
  background: var(--bg-primary);
}

@media (min-width: 768px) {
  .nouveautes { padding: 100px 0 120px; }
}

/* Fond décoratif */
.nouveautes__bg {
  position: absolute;
  inset: 0;
  z-index: 0;
  pointer-events: none;
}

.nouveautes__bg-gradient {
  position: absolute;
  inset: 0;
  background: 
    radial-gradient(ellipse at 20% 20%, rgba(59,130,246,0.04) 0%, transparent 50%),
    radial-gradient(ellipse at 80% 80%, rgba(147,51,234,0.03) 0%, transparent 50%);
}

:global(.dark) .nouveautes__bg-gradient {
  background: 
    radial-gradient(ellipse at 20% 20%, rgba(59,130,246,0.08) 0%, transparent 50%),
    radial-gradient(ellipse at 80% 80%, rgba(147,51,234,0.06) 0%, transparent 50%);
}

.nouveautes__bg-pattern {
  position: absolute;
  inset: 0;
  background-image: radial-gradient(circle at 1px 1px, rgba(0,0,0,0.02) 1px, transparent 0);
  background-size: 32px 32px;
}

:global(.dark) .nouveautes__bg-pattern {
  background-image: radial-gradient(circle at 1px 1px, rgba(255,255,255,0.02) 1px, transparent 0);
}

/* Particules */
.nouveautes__particles {
  position: absolute;
  inset: 0;
  z-index: 1;
  pointer-events: none;
  overflow: hidden;
}

.nouveautes__particle {
  position: absolute;
  bottom: -10px;
  width: 3px;
  height: 3px;
  background: var(--accent);
  border-radius: 50%;
  opacity: 0.1;
  animation: nouveautesFloat 8s ease-in-out infinite;
}

@keyframes nouveautesFloat {
  0% { transform: translateY(0) scale(1); opacity: 0; }
  10% { opacity: 0.12; }
  90% { opacity: 0.12; }
  100% { transform: translateY(-500px) scale(0); opacity: 0; }
}

/* Container */
.nouveautes__container {
  position: relative;
  z-index: 2;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

@media (min-width: 768px) {
  .nouveautes__container { padding: 0 32px; }
}

/* Header */
.nouveautes__header {
  text-align: center;
  margin-bottom: 48px;
}

.nouveautes__header-top {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.nouveautes__badge {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 5px 14px;
  background: rgba(59,130,246,0.08);
  color: var(--accent);
  border-radius: 999px;
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  border: 1px solid rgba(59,130,246,0.12);
}

.nouveautes__badge-dot {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: var(--accent);
  animation: dotPulse 2s ease-in-out infinite;
}

@keyframes dotPulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.4; transform: scale(1.6); }
}

.nouveautes__count {
  font-size: 12px;
  font-weight: 600;
  color: var(--text-muted);
  padding: 4px 12px;
  background: var(--bg-secondary);
  border-radius: 999px;
  border: 1px solid var(--border);
}

.nouveautes__title {
  font-size: clamp(28px, 3.5vw, 42px);
  font-weight: 800;
  color: var(--text-primary);
  line-height: 1.15;
  letter-spacing: -0.03em;
  margin-bottom: 12px;
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
}

.nouveautes__title-highlight {
  background: linear-gradient(135deg, var(--accent) 0%, #8b5cf6 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.nouveautes__desc {
  font-size: 15px;
  color: var(--text-muted);
  margin-bottom: 24px;
}

.nouveautes__link {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  font-weight: 600;
  color: var(--accent);
  text-decoration: none;
  transition: all 0.3s ease;
  padding: 10px 22px;
  border-radius: 999px;
  border: 2px solid var(--accent);
}

.nouveautes__link:hover {
  background: var(--accent);
  color: #fff;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(59,130,246,0.25);
}

.nouveautes__link:hover svg {
  transform: translateX(4px);
  transition: transform 0.3s ease;
}

/* ============================================
   GRILLE NOUVEAUTÉS - TAILLES 100% UNIFORMES
   ============================================ */
.nouveautes__grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
  align-items: stretch; /* ✅ FORCE LA MÊME HAUTEUR */
}

@media (min-width: 640px) {
  .nouveautes__grid { grid-template-columns: repeat(3, 1fr); gap: 20px; }
}

@media (min-width: 900px) {
  .nouveautes__grid { grid-template-columns: repeat(4, 1fr); gap: 24px; }
}

@media (min-width: 1200px) {
  .nouveautes__grid { grid-template-columns: repeat(5, 1fr); gap: 24px; }
}

/* ============================================
   ITEM NOUVEAUTÉ - 100% HAUTEUR UNIFORME
   ============================================ */
.nouveautes__item {
  position: relative;
  height: 100%; /* ✅ PREND TOUTE LA HAUTEUR */
  display: flex; /* ✅ FLEX POUR QUE LA CARTE REMPLISSE */
  animation: itemIn 0.5s cubic-bezier(0.4, 0, 0.2, 1) both;
}

@keyframes itemIn {
  from { opacity: 0; transform: translateY(30px) scale(0.95); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}

/* ✅ LA CARTE PRODUIT DOIT REMPLIR TOUT L'ESPACE */
.nouveautes__item :deep(.prod-card) {
  width: 100%;
  height: 100%;
}

/* Badge Nouveau */
.nouveautes__item-badge {
  position: absolute;
  top: 10px;
  right: 10px;
  z-index: 5;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  background: linear-gradient(135deg, #10b981, #059669);
  color: #fff;
  border-radius: 6px;
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  box-shadow: 0 3px 10px rgba(16,185,129,0.3);
  animation: badgeIn 0.4s ease 0.3s both;
  pointer-events: none;
}

@keyframes badgeIn {
  from { opacity: 0; transform: scale(0) rotate(-90deg); }
  to { opacity: 1; transform: scale(1) rotate(0); }
}

.nouveautes__item-badge svg {
  animation: starSpin 4s linear infinite;
}

@keyframes starSpin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

/* ============================================
   TRANSITIONS NOUVEAUTÉS
   ============================================ */
.nouveautes-list-enter-active {
  transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
}

.nouveautes-list-leave-active {
  transition: all 0.3s ease;
}

.nouveautes-list-enter-from {
  opacity: 0;
  transform: translateY(30px) scale(0.95);
}

.nouveautes-list-leave-to {
  opacity: 0;
  transform: scale(0.9);
}

.nouveautes-list-move {
  transition: transform 0.5s ease;
}

/* ============================================
   SKELETON NOUVEAUTÉS
   ============================================ */
.nouveautes__skeleton {
  background: var(--surface);
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid var(--border);
  height: 100%;
}

.nouveautes__skeleton-img {
  aspect-ratio: 1/1;
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg-tertiary) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.8s ease-in-out infinite;
}

.nouveautes__skeleton-body {
  padding: 14px 16px 16px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.nouveautes__skeleton-line {
  height: 14px;
  border-radius: 6px;
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg-tertiary) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.8s ease-in-out infinite;
}

.nouveautes__skeleton-line--short { width: 40%; }
.nouveautes__skeleton-line--medium { width: 70%; }

/* ============================================
   ÉTAT VIDE NOUVEAUTÉS
   ============================================ */
.nouveautes__empty {
  text-align: center;
  padding: 60px 24px;
}

.nouveautes__empty-icon {
  color: var(--text-muted);
  margin-bottom: 16px;
  opacity: 0.4;
}

.nouveautes__empty-title {
  font-size: 18px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.nouveautes__empty-desc {
  color: var(--text-muted);
  font-size: 14px;
}

/* ============================================
   SKELETONS COMMUNS
   ============================================ */
.skeleton { 
  position: relative; 
  background: linear-gradient(90deg, rgba(255,255,255,0.04) 25%, rgba(255,255,255,0.1) 50%, rgba(255,255,255,0.04) 75%); 
  background-size: 200% 100%; 
  animation: shimmer 1.5s ease-in-out infinite; 
  border-radius: 16px; 
  overflow: hidden; 
}

:global(:root:not(.dark)) .skeleton { 
  background: linear-gradient(90deg, #e5e7eb 25%, #f3f4f6 50%, #e5e7eb 75%); 
}

.skeleton__shine { 
  position: absolute; 
  inset: 0; 
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.1), transparent); 
  animation: shine 2s ease-in-out infinite; 
}

@keyframes shine { 
  0% { transform: translateX(-100%); } 
  100% { transform: translateX(100%); } 
}

@keyframes shimmer { 
  0% { background-position: 200% 0; } 
  100% { background-position: -200% 0; } 
}

.skeleton--cat  { height: 100px; }
.skeleton--prod { height: 300px; }

/* ============================================
   FEATURES
   ============================================ */
.features-grid { display: grid; grid-template-columns: repeat(1, 1fr); gap: 20px; }
@media (min-width: 540px) { .features-grid { grid-template-columns: repeat(2, 1fr); gap: 24px; } }
@media (min-width: 900px) { .features-grid { grid-template-columns: repeat(4, 1fr); gap: 24px; } }

.feature { position: relative; text-align: center; padding: 40px 24px 32px; border-radius: 20px; background: rgba(255,255,255,0.08); backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px); border: 1px solid rgba(255,255,255,0.12); transition: all 0.4s cubic-bezier(0.4,0,0.2,1); overflow: hidden; cursor: default; }
.feature::before { content: ''; position: absolute; top: 0; left: 50%; transform: translateX(-50%); width: 0; height: 3px; background: linear-gradient(90deg, transparent, var(--accent), transparent); border-radius: 0 0 3px 3px; transition: width 0.4s ease; }
.feature:hover::before { width: 80%; }
.feature:hover { background: rgba(255,255,255,0.14); border-color: rgba(255,255,255,0.25); transform: translateY(-6px); box-shadow: 0 20px 40px rgba(0,0,0,0.2); }
:global(:root:not(.dark)) .feature { background: rgba(255,255,255,0.75); border-color: rgba(0,0,0,0.06); box-shadow: 0 2px 8px rgba(0,0,0,0.03); }
:global(:root:not(.dark)) .feature:hover { background: #fff; border-color: var(--accent); box-shadow: 0 20px 40px rgba(0,0,0,0.08); }

.feature__icon-wrap { position: relative; width: 70px; height: 70px; margin: 0 auto 20px; display: flex; align-items: center; justify-content: center; }
.feature__icon-circle { position: absolute; inset: 0; background: var(--accent-light); border-radius: 50%; opacity: 0.3; transition: all 0.4s ease; }
.feature:hover .feature__icon-circle { transform: scale(1.2); opacity: 0.5; }
.feature__icon { font-size: 32px; position: relative; z-index: 1; transition: transform 0.4s ease; }
.feature:hover .feature__icon { transform: scale(1.15) rotate(-5deg); }
.feature__content { position: relative; z-index: 1; }
.feature__title { font-size: 17px; font-weight: 700; color: #fff; margin-bottom: 8px; letter-spacing: -0.01em; }
:global(:root:not(.dark)) .feature__title { color: #111827; }
.feature__desc { font-size: 13px; color: rgba(255,255,255,0.75); line-height: 1.6; }
:global(:root:not(.dark)) .feature__desc { color: #4b5563; }
.feature__hover-line { position: absolute; bottom: 0; left: 50%; transform: translateX(-50%); width: 0; height: 2px; background: var(--accent); border-radius: 2px 2px 0 0; transition: width 0.4s ease; }
.feature:hover .feature__hover-line { width: 60%; }

/* ============================================
   ANIMATIONS GLOBALES
   ============================================ */
@keyframes pulse { 0%,100%{transform:scale(1);opacity:0.5} 50%{transform:scale(1.04);opacity:0.7} }
@keyframes bounce { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-6px)} }

/* ============================================
   RESPONSIVE GLOBAL
   ============================================ */
@media (max-width: 480px) {
  .hero { min-height: 440px; }
  .hero__title { font-size: 26px; }
  .hero__desc { font-size: 14px; }
  .hero__btn { padding: 10px 18px; font-size: 13px; width: 100%; justify-content: center; }
  .hero__actions { flex-direction: column; width: 100%; }
  .hero__card { padding: 14px 18px; gap: 10px; }
  .hero__card-emoji { font-size: 26px; }
  .hero__indicators { bottom: 10px; gap: 3px; }
  .hero__indicator { width: 5px; height: 5px; }
  .section { padding: 40px 0; }
  .section__title { font-size: 20px; }
  .category-card { padding: 18px 12px; font-size: 13px; }
  .category-card__icon { font-size: 24px; }
  .feature { padding: 28px 16px 24px; }
  .feature__icon-wrap { width: 56px; height: 56px; margin-bottom: 14px; }
  .feature__icon { font-size: 26px; }
  .feature__title { font-size: 15px; }
  .feature__desc { font-size: 12px; }
  
  /* Nouveautés responsive */
  .nouveautes { padding: 56px 0 72px; }
  .nouveautes__header { margin-bottom: 32px; }
  .nouveautes__title { font-size: 26px; }
  .nouveautes__grid { grid-template-columns: repeat(2, 1fr); gap: 12px; }
  .nouveautes__item-badge { top: 6px; right: 6px; padding: 3px 7px; font-size: 9px; }
  .nouveautes__skeleton-body { padding: 10px 12px 12px; }
}

@media (max-width: 380px) {
  .nouveautes__grid {
    grid-template-columns: 1fr;
    max-width: 300px;
    margin: 0 auto;
  }
}

@media (prefers-reduced-motion: reduce) {
  .hero__carousel-track, .hero__arrow, .hero__btn, .category-card, .feature, .hero__card { transition: none !important; }
  .hero__shape, .hero__card-emoji { animation: none !important; }
  .nouveautes__item,
  .nouveautes__item-badge,
  .nouveautes-list-enter-active,
  .nouveautes__particle {
    animation: none !important;
    transition: none !important;
  }
}
</style>