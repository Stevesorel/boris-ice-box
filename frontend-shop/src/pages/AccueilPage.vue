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
      <button class="hero__arrow hero__arrow--left" @click="prevSlide" aria-label="Image précédente">
        <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M13 4L6 10L13 16"/></svg>
      </button>
      <button class="hero__arrow hero__arrow--right" @click="nextSlide" aria-label="Image suivante">
        <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M7 4L14 10L7 16"/></svg>
      </button>

      <!-- Indicateurs -->
      <div class="hero__indicators" role="tablist" aria-label="Navigation du carrousel">
        <button v-for="(img, index) in carouselImages" :key="'dot-' + index" :class="['hero__indicator', { 'hero__indicator--active': index === realIndex }]" @click="goToSlide(index)" :aria-label="'Image ' + (index + 1)" role="tab"></button>
      </div>

      <!-- Contenu -->
      <div class="hero__container">
        <div class="hero__content">
          <span class="hero__badge">
            <span aria-hidden="true">🚚</span>
            Livraison rapide au Cameroun
          </span>
          <h1 class="hero__title">
            Vos produits<br>préférés, livrés<br><em>chez vous</em>
          </h1>
          <p class="hero__desc">
            Découvrez notre sélection de qualité — beauté, tech, maison et plus.
          </p>
          <p class="hero__desc">
           		<strong>Commander vos bijoux personnalise pour vos cherie</strong>
          </p>
          <div class="hero__actions">
            <router-link to="/boutique" class="hero__btn hero__btn--primary">
              Voir la boutique
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 4L11 8L6 12"/></svg>
            </router-link>
            <router-link to="/panier" class="hero__btn hero__btn--outline">
              <span aria-hidden="true">🛒</span>
              Mon panier
            </router-link>
          </div>
        </div>
        <div class="hero__visual">
          <div class="hero__card">
            <span class="hero__card-emoji" aria-hidden="true">🇨🇲️ 🏳️</span>
            <div class="hero__card-info">
              <strong>Cameroun-Yaounde ! Premier boutique a l'entrer de l'agence de voyage </strong>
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
          <h2 class="section__title">Parcourir par catégorie</h2>
          <router-link to="/boutique" class="section__link">
            Voir tout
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
    <!-- PRODUITS VEDETTES -->
    <!-- ========================================== -->
    <section class="section section--products">
      <div class="section__bg" :style="{ backgroundImage: `url(${bgProducts})` }"></div>
      <div class="section__overlay section__overlay--lighter"></div>
      <div class="section__container">
        <div class="section__header">
          <h2 class="section__title">Nouveautés</h2>
          <router-link to="/boutique" class="section__link">
            Voir tout
            <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M5 3L9 7L5 11"/></svg>
          </router-link>
        </div>
        <div v-if="loadingProds" class="products-grid">
          <div v-for="i in 4" :key="i" class="skeleton skeleton--prod"></div>
        </div>
        <div v-else class="products-grid">
          <ProduitCard v-for="p in produits" :key="p.id" :produit="p" />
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
        <div class="features-grid">
          <article class="feature">
            <span class="feature__icon" aria-hidden="true">🚚</span>
            <h3 class="feature__title">Livraison rapide</h3>
            <p class="feature__desc">Partout au Cameroun, dans les meilleurs délais.</p>
          </article>
          <article class="feature">
            <span class="feature__icon" aria-hidden="true">✅</span>
            <h3 class="feature__title">Produits vérifiés</h3>
            <p class="feature__desc">Chaque article est contrôlé avant expédition.</p>
          </article>
          <article class="feature">
            <span class="feature__icon" aria-hidden="true">🔒</span>
            <h3 class="feature__title">Paiement sécurisé</h3>
            <p class="feature__desc">Payez à la livraison, sans risque.</p>
          </article>
          <article class="feature">
            <span class="feature__icon" aria-hidden="true">💬</span>
            <h3 class="feature__title">Support 7j/7</h3>
            <p class="feature__desc">Une équipe à votre écoute.</p>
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

const startAutoplay = () => {
  autoplayInterval = setInterval(nextSlide, AUTOPLAY_DELAY)
}

const pauseAutoplay = () => {
  if (autoplayInterval) clearInterval(autoplayInterval)
}

const resetAutoplay = () => {
  pauseAutoplay()
  startAutoplay()
}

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
produits.value   = prods.data.produits.filter(p => p.actif).slice(0, 8)
  } catch (error) {
    console.error('Erreur de chargement:', error)
  } finally {
    loadingCats.value  = false
    loadingProds.value = false
  }
}

onMounted(() => {
  startAutoplay()
  loadData()
})

onUnmounted(() => {
  pauseAutoplay()
})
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

@media (min-width: 768px) {
  .hero { min-height: 600px; }
}

@media (min-width: 1024px) {
  .hero { min-height: 650px; }
}

/* Carrousel */
.hero__carousel {
  position: absolute;
  inset: 0;
  z-index: 0;
}

.hero__carousel-track {
  display: flex;
  height: 100%;
  will-change: transform;
}

.hero__carousel-slide {
  min-width: 100%;
  height: 100%;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
}

/* Overlay */
.hero__overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, rgba(0,0,0,0.8) 0%, rgba(0,0,0,0.5) 50%, rgba(0,0,0,0.75) 100%);
  z-index: 1;
  pointer-events: none;
}

:global(.dark) .hero__overlay {
  background: linear-gradient(135deg, rgba(0,0,0,0.85) 0%, rgba(0,0,0,0.55) 50%, rgba(0,0,0,0.8) 100%);
}

:global(:root:not(.dark)) .hero__overlay {
  background: linear-gradient(135deg, rgba(255,255,255,0.75) 0%, rgba(255,255,255,0.6) 50%, rgba(255,255,255,0.72) 100%);
}

/* Flèches */
.hero__arrow {
  position: absolute;
  top: 50%;
  z-index: 3;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  border: 2px solid rgba(255,255,255,0.3);
  background: rgba(0,0,0,0.25);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  opacity: 0;
  transform: translateY(-50%);
  transition: all 0.25s ease;
}

.hero:hover .hero__arrow,
.hero__arrow:focus {
  opacity: 1;
}

.hero__arrow--left  { left: 12px; }
.hero__arrow--right { right: 12px; }

.hero__arrow:hover {
  background: rgba(255,255,255,0.25);
  border-color: rgba(255,255,255,0.6);
  transform: translateY(-50%) scale(1.05);
}

:global(:root:not(.dark)) .hero__arrow {
  background: rgba(0,0,0,0.05);
  border-color: rgba(0,0,0,0.15);
  color: #333;
}

:global(:root:not(.dark)) .hero__arrow:hover {
  background: rgba(0,0,0,0.1);
  border-color: var(--accent);
}

@media (max-width: 768px) {
  .hero__arrow { display: none; }
}

/* Indicateurs */
.hero__indicators {
  position: absolute;
  bottom: 20px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 4px;
  z-index: 3;
  max-width: 80%;
  overflow-x: auto;
  padding: 6px 10px;
  border-radius: 20px;
  background: rgba(0,0,0,0.2);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  scrollbar-width: none;
}

.hero__indicators::-webkit-scrollbar { display: none; }

.hero__indicator {
  min-width: 6px;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  border: 1.5px solid rgba(255,255,255,0.5);
  background: transparent;
  cursor: pointer;
  transition: all 0.25s ease;
  padding: 0;
  flex-shrink: 0;
}

.hero__indicator--active {
  background: #fff;
  border-color: #fff;
  transform: scale(1.4);
  box-shadow: 0 0 8px rgba(255,255,255,0.4);
}

/* Contenu */
.hero__container {
  position: relative;
  z-index: 2;
  width: 100%;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
  display: grid;
  grid-template-columns: 1fr;
  gap: 32px;
  align-items: center;
}

@media (min-width: 768px) {
  .hero__container {
    grid-template-columns: 1fr 1fr;
    gap: 40px;
  }
}

.hero__badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  background: rgba(255,255,255,0.15);
  backdrop-filter: blur(10px);
  -webkit-backdrop-filter: blur(10px);
  color: #fff;
  padding: 8px 16px;
  border-radius: 999px;
  font-size: 13px;
  font-weight: 600;
  margin-bottom: 16px;
  border: 1px solid rgba(255,255,255,0.2);
}

:global(:root:not(.dark)) .hero__badge {
  background: rgba(0,0,0,0.04);
  color: #111827;
  border-color: rgba(0,0,0,0.1);
}

.hero__title {
  font-size: clamp(28px, 4.5vw, 52px);
  font-weight: 800;
  line-height: 1.1;
  letter-spacing: -0.02em;
  color: #fff;
  margin-bottom: 14px;
  text-shadow: 0 2px 10px rgba(0,0,0,0.3);
}

:global(:root:not(.dark)) .hero__title {
  color: #111827;
  text-shadow: none;
}

.hero__title em {
  color: #60a5fa;
  font-style: normal;
}

:global(:root:not(.dark)) .hero__title em {
  color: var(--accent);
}

.hero__desc {
  color: rgba(255,255,255,0.9);
  font-size: 16px;
  line-height: 1.6;
  max-width: 420px;
  margin-bottom: 24px;
}

:global(:root:not(.dark)) .hero__desc {
  color: #374151;
}

.hero__actions {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.hero__btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 13px 26px;
  border-radius: 999px;
  font-weight: 600;
  font-size: 14px;
  text-decoration: none;
  transition: all 0.3s ease;
}

.hero__btn--primary {
  background: #3b82f6;
  color: #fff;
  box-shadow: 0 4px 15px rgba(59,130,246,0.35);
}

.hero__btn--primary:hover {
  background: #2563eb;
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(59,130,246,0.45);
}

.hero__btn--outline {
  background: rgba(255,255,255,0.1);
  backdrop-filter: blur(10px);
  -webkit-backdrop-filter: blur(10px);
  color: #fff;
  border: 2px solid rgba(255,255,255,0.3);
}

.hero__btn--outline:hover {
  background: rgba(255,255,255,0.2);
  border-color: #fff;
  transform: translateY(-2px);
}

:global(:root:not(.dark)) .hero__btn--outline {
  background: rgba(0,0,0,0.03);
  color: #374151;
  border-color: rgba(0,0,0,0.15);
}

:global(:root:not(.dark)) .hero__btn--outline:hover {
  background: rgba(0,0,0,0.06);
  border-color: var(--accent);
  color: var(--accent);
}

/* Visuel */
.hero__visual {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 200px;
}

@media (min-width: 768px) {
  .hero__visual { min-height: 280px; }
}

.hero__shape {
  position: absolute;
  width: 200px;
  height: 200px;
  background: radial-gradient(circle, rgba(59,130,246,0.15) 0%, transparent 70%);
  border-radius: 50%;
  animation: pulse 4s ease-in-out infinite;
}

@media (min-width: 768px) {
  .hero__shape { width: 280px; height: 280px; }
}

.hero__card {
  position: relative;
  z-index: 1;
  background: rgba(255,255,255,0.12);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border-radius: 16px;
  padding: 20px 26px;
  display: flex;
  align-items: center;
  gap: 14px;
  border: 1px solid rgba(255,255,255,0.18);
  transition: all 0.3s ease;
}

.hero__card:hover {
  transform: translateY(-3px);
}

:global(:root:not(.dark)) .hero__card {
  background: rgba(255,255,255,0.9);
  border-color: rgba(0,0,0,0.06);
  box-shadow: 0 10px 30px rgba(0,0,0,0.05);
}

.hero__card-emoji {
  font-size: 32px;
  animation: bounce 2s ease-in-out infinite;
}

@media (min-width: 768px) {
  .hero__card-emoji { font-size: 40px; }
}

.hero__card-info strong {
  font-size: 16px;
  font-weight: 700;
  color: #fff;
}

:global(:root:not(.dark)) .hero__card-info strong {
  color: #111827;
}

.hero__card-info span {
  color: rgba(255,255,255,0.7);
  font-size: 12px;
  margin-top: 2px;
}

:global(:root:not(.dark)) .hero__card-info span {
  color: #6b7280;
}

/* ============================================
   SECTIONS
   ============================================ */
.section {
  position: relative;
  padding: 60px 0;
  overflow: hidden;
}

@media (min-width: 768px) {
  .section { padding: 70px 0; }
}

.section__bg {
  position: absolute;
  inset: 0;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
  z-index: 0;
}

.section__overlay {
  position: absolute;
  inset: 0;
  z-index: 1;
  pointer-events: none;
}

/* Overlay sombre par défaut (dark mode) */
.section__overlay {
  background: rgba(0,0,0,0.65);
}

.section__overlay--lighter {
  background: rgba(0,0,0,0.5);
}

/* Overlay clair */
:global(:root:not(.dark)) .section__overlay {
  background: rgba(255,255,255,0.8);
}

:global(:root:not(.dark)) .section__overlay--lighter {
  background: rgba(255,255,255,0.72);
}

.section__container {
  position: relative;
  z-index: 2;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

.section__header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 28px;
  flex-wrap: wrap;
  gap: 10px;
}

/* Titre - Toujours lisible */
.section__title {
  font-size: 24px;
  font-weight: 700;
  color: #fff;
  text-shadow: 0 1px 4px rgba(0,0,0,0.3);
}

:global(:root:not(.dark)) .section__title {
  color: #111827;
  text-shadow: none;
}

@media (min-width: 768px) {
  .section__title { font-size: 28px; }
}

.section__link {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 14px;
  font-weight: 600;
  color: #93c5fd;
  text-decoration: none;
  transition: all 0.2s ease;
}

:global(:root:not(.dark)) .section__link {
  color: var(--accent);
}

.section__link:hover {
  gap: 8px;
  color: #fff;
}

:global(:root:not(.dark)) .section__link:hover {
  color: var(--accent-hover);
}

/* ============================================
   CATÉGORIES - Refait proprement
   ============================================ */
.categories-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

@media (min-width: 540px) {
  .categories-grid { grid-template-columns: repeat(3, 1fr); gap: 14px; }
}

@media (min-width: 768px) {
  .categories-grid { grid-template-columns: repeat(4, 1fr); gap: 16px; }
}

.category-card {
  background: rgba(255,255,255,0.12);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255,255,255,0.18);
  border-radius: 16px;
  padding: 24px 16px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
  text-decoration: none;
  color: #fff;
  font-weight: 600;
  font-size: 14px;
  transition: all 0.3s ease;
  text-shadow: 0 1px 3px rgba(0,0,0,0.2);
}

.category-card:hover {
  background: rgba(255,255,255,0.22);
  border-color: rgba(255,255,255,0.4);
  transform: translateY(-4px);
  box-shadow: 0 12px 28px rgba(0,0,0,0.2);
}

:global(:root:not(.dark)) .category-card {
  background: rgba(255,255,255,0.8);
  border-color: rgba(0,0,0,0.06);
  color: #374151;
  text-shadow: none;
}

:global(:root:not(.dark)) .category-card:hover {
  background: #fff;
  border-color: var(--accent);
  color: var(--accent);
  box-shadow: 0 12px 28px rgba(0,0,0,0.08);
}

.category-card__icon {
  font-size: 30px;
}

.category-card__name {
  text-align: center;
  font-size: 14px;
}

/* ============================================
   PRODUITS - Cartes bien arrangées
   ============================================ */
.products-grid {
  display: grid;
  grid-template-columns: repeat(1, 1fr);
  gap: 16px;
}

@media (min-width: 500px) {
  .products-grid { grid-template-columns: repeat(2, 1fr); gap: 18px; }
}

@media (min-width: 900px) {
  .products-grid { grid-template-columns: repeat(4, 1fr); gap: 20px; }
}

/* Cibler TOUS les éléments texte dans les cartes produit */
:deep(.product-card),
:deep(.produit-card),
:deep([class*="card"]) {
  border-radius: 15px !important;
  overflow: hidden;
  background: rgba(255, 255, 255, 0.12) !important;
  backdrop-filter: blur(12px) !important;
  -webkit-backdrop-filter: blur(12px) !important;
  border: 1px solid rgba(255, 255, 255, 0.18) !important;
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1) !important;
  transition: all 0.3s ease !important;
}

:deep(.product-card):hover,
:deep(.produit-card):hover,
:deep([class*="card"]):hover {
  transform: translateY(-5px) !important;
  box-shadow: 0 12px 30px rgba(0, 0, 0, 0.25) !important;
  background: rgba(255, 255, 255, 0.2) !important;
  border-color: rgba(255, 255, 255, 0.35) !important;
}

/* Light mode */
:global(:root:not(.dark)) :deep(.product-card),
:global(:root:not(.dark)) :deep(.produit-card),
:global(:root:not(.dark)) :deep([class*="card"]) {
  background: rgba(255, 255, 255, 0.85) !important;
  border-color: rgba(0, 0, 0, 0.08) !important;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06) !important;
}

:global(:root:not(.dark)) :deep(.product-card):hover,
:global(:root:not(.dark)) :deep(.produit-card):hover,
:global(:root:not(.dark)) :deep([class*="card"]):hover {
  background: #fff !important;
  box-shadow: 0 12px 30px rgba(0, 0, 0, 0.12) !important;
  border-color: var(--accent) !important;
}

/* Titres - TOUJOURS LISIBLES */
:deep(.product-card) *,
:deep(.produit-card) *,
:deep([class*="card"]) * {
  color: #fff !important;
  text-shadow: 0 1px 3px rgba(0, 0, 0, 0.3) !important;
}

:global(:root:not(.dark)) :deep(.product-card) *,
:global(:root:not(.dark)) :deep(.produit-card) *,
:global(:root:not(.dark)) :deep([class*="card"]) * {
  color: #111827 !important;
  text-shadow: none !important;
}

/* Prix en bleu */
:deep(.product-card) [class*="price"],
:deep(.produit-card) [class*="price"],
:deep([class*="card"]) [class*="price"] {
  color: #60a5fa !important;
  font-weight: 700 !important;
}

:global(:root:not(.dark)) :deep(.product-card) [class*="price"],
:global(:root:not(.dark)) :deep(.produit-card) [class*="price"],
:global(:root:not(.dark)) :deep([class*="card"]) [class*="price"] {
  color: #2563eb !important;
}

/* ============================================
   FEATURES
   ============================================ */
.features-grid {
  display: grid;
  grid-template-columns: repeat(1, 1fr);
  gap: 14px;
}

@media (min-width: 540px) {
  .features-grid { grid-template-columns: repeat(2, 1fr); }
}

@media (min-width: 900px) {
  .features-grid { grid-template-columns: repeat(4, 1fr); }
}

.feature {
  text-align: center;
  padding: 28px 18px;
  border-radius: 16px;
  background: rgba(255,255,255,0.1);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255,255,255,0.15);
  transition: all 0.3s ease;
}

.feature:hover {
  background: rgba(255,255,255,0.18);
  transform: translateY(-3px);
  box-shadow: 0 10px 25px rgba(0,0,0,0.15);
}

:global(:root:not(.dark)) .feature {
  background: rgba(255,255,255,0.8);
  border-color: rgba(0,0,0,0.05);
}

:global(:root:not(.dark)) .feature:hover {
  background: #fff;
  box-shadow: 0 10px 25px rgba(0,0,0,0.06);
}

.feature__icon {
  font-size: 36px;
  display: block;
  margin-bottom: 12px;
}

.feature__title {
  font-size: 16px;
  font-weight: 700;
  color: #fff;
  margin-bottom: 6px;
  text-shadow: 0 1px 3px rgba(0,0,0,0.2);
}

:global(:root:not(.dark)) .feature__title {
  color: #111827;
  text-shadow: none;
}

.feature__desc {
  font-size: 13px;
  color: rgba(255,255,255,0.8);
  line-height: 1.5;
}

:global(:root:not(.dark)) .feature__desc {
  color: #4b5563;
}

/* ============================================
   SKELETONS
   ============================================ */
.skeleton {
  background: linear-gradient(90deg, rgba(255,255,255,0.06) 25%, rgba(255,255,255,0.12) 50%, rgba(255,255,255,0.06) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s ease-in-out infinite;
  border-radius: 16px;
}

:global(:root:not(.dark)) .skeleton {
  background: linear-gradient(90deg, #e5e7eb 25%, #f3f4f6 50%, #e5e7eb 75%);
}

.skeleton--cat  { height: 100px; }
.skeleton--prod { height: 280px; }

/* ============================================
   ANIMATIONS
   ============================================ */
@keyframes pulse {
  0%, 100% { transform: scale(1); opacity: 0.5; }
  50% { transform: scale(1.04); opacity: 0.7; }
}

@keyframes bounce {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-6px); }
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 480px) {
  .hero {
    min-height: 440px;
  }

  .hero__title {
    font-size: 26px;
  }

  .hero__desc {
    font-size: 14px;
  }

  .hero__btn {
    padding: 10px 18px;
    font-size: 13px;
    width: 100%;
    justify-content: center;
  }

  .hero__actions {
    flex-direction: column;
    width: 100%;
  }

  .hero__card {
    padding: 14px 18px;
    gap: 10px;
  }

  .hero__card-emoji {
    font-size: 26px;
  }

  .hero__indicators {
    bottom: 10px;
    gap: 3px;
  }

  .hero__indicator {
    width: 5px;
    height: 5px;
  }

  .section {
    padding: 40px 0;
  }

  .section__title {
    font-size: 20px;
  }

  .category-card {
    padding: 18px 12px;
    font-size: 13px;
  }

  .category-card__icon {
    font-size: 24px;
  }

  .feature {
    padding: 20px 14px;
  }

  .feature__icon {
    font-size: 28px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .hero__carousel-track,
  .hero__arrow,
  .hero__btn,
  .category-card,
  .feature,
  .hero__card {
    transition: none !important;
  }
  .hero__shape,
  .hero__card-emoji {
    animation: none !important;
  }
}
</style>
