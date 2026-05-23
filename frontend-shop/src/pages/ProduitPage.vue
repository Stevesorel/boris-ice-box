<template>
  <div class="produit-page">
    <div class="produit-page__container">
      
      <!-- Loading -->
      <div v-if="loading" class="produit-loading">
        <div class="produit-loading__gallery">
          <div class="skeleton skeleton--main"></div>
          <div class="produit-loading__thumbs">
            <div v-for="i in 4" :key="i" class="skeleton skeleton--thumb"></div>
          </div>
        </div>
        <div class="produit-loading__info">
          <div class="skeleton skeleton--cat"></div>
          <div class="skeleton skeleton--title"></div>
          <div class="skeleton skeleton--price"></div>
          <div class="skeleton skeleton--text"></div>
          <div class="skeleton skeleton--text-short"></div>
          <div class="skeleton skeleton--btn"></div>
        </div>
      </div>

      <!-- Erreur -->
      <div v-else-if="erreur" class="produit-error">
        <div class="produit-error__icon-wrap">
          <span aria-hidden="true">😕</span>
          <div class="produit-error__circle"></div>
        </div>
        <h2 class="produit-error__title">{{ $t('product.notFound') }}</h2>
        <p class="produit-error__desc">{{ erreur }}</p>
        <router-link to="/boutique" class="produit-error__btn">
          <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
            <path d="M11 4L5 10M5 4L11 10"/>
          </svg>
          {{ $t('product.backToShop') }}
        </router-link>
      </div>

      <!-- Contenu -->
      <template v-else-if="produit">
        
        <!-- Fil d'Ariane -->
        <nav class="breadcrumb" aria-label="Fil d'Ariane">
          <router-link to="/">
            <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M1 7L7 1L13 7"/><path d="M3 5V13H8V10H10V13H11V5"/></svg>
            {{ $t('nav.home') }}
          </router-link>
          <span class="breadcrumb__sep">/</span>
          <router-link to="/boutique">{{ $t('nav.shop') }}</router-link>
          <span class="breadcrumb__sep">/</span>
          <span v-if="produit.Categorie">{{ produit.Categorie.nom }}</span>
          <span class="breadcrumb__sep">/</span>
          <span class="breadcrumb__current">{{ produit.nom }}</span>
        </nav>

        <div class="produit-layout">
          
          <!-- Galerie -->
          <div class="produit-gallery">
            <div class="produit-gallery__main" @click="openLightbox">
              <img
                v-if="imgActive"
                :src="imgActive"
                :alt="produit.nom"
                class="produit-gallery__main-img"
              />
              <div v-else class="produit-gallery__placeholder">
                <span aria-hidden="true">📷</span>
              </div>
              <span v-if="produit.prix_promo" class="produit-gallery__badge">
                Promo
              </span>
              <button class="produit-gallery__zoom" :aria-label="$t('product.zoom')">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                  <circle cx="8" cy="8" r="6"/><path d="M12 12L17 17"/><path d="M8 5V11M5 8H11"/>
                </svg>
              </button>
            </div>

            <div v-if="images.length > 1" class="produit-gallery__thumbs">
              <button
                v-for="(img, i) in images"
                :key="i"
                :class="['produit-gallery__thumb', { 'produit-gallery__thumb--active': imgActive === img }]"
                @click="imgActive = img"
              >
                <img :src="img" :alt="`${produit.nom} - Image ${i + 1}`" />
              </button>
            </div>
          </div>

          <!-- Infos -->
          <div class="produit-info">
            
            <span v-if="produit.Categorie" class="produit-info__cat">
              {{ produit.Categorie.nom }}
            </span>

            <h1 class="produit-info__title">{{ produit.nom }}</h1>
            
            <p v-if="produit.marque" class="produit-info__marque">
              {{ $t('product.by') }} <strong>{{ produit.marque }}</strong>
            </p>

            <div class="produit-info__prix">
              <template v-if="produit.prix_promo">
                <span class="produit-info__prix-old">{{ formatPrice(produit.prix_base) }}</span>
                <strong class="produit-info__prix-current produit-info__prix-current--promo">
                  {{ formatPrice(produit.prix_promo) }}
                </strong>
              </template>
              <template v-else>
                <strong class="produit-info__prix-current">{{ formatPrice(produit.prix_base) }}</strong>
              </template>
            </div>

            <div v-if="produit.description" class="produit-info__desc">
              <h3>{{ $t('product.description') }}</h3>
              <p>{{ produit.description }}</p>
            </div>

            <!-- ============================================ -->
            <!-- PERSONNALISATION -->
            <!-- ============================================ -->
            <!-- <div class="produit-info__perso">
              <div class="perso-header">
                <h3>
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                    <path d="M5 3L2 6L5 9M11 3L14 6L11 9"/><circle cx="8" cy="8" r="1"/>
                  </svg>
                  {{ $t('product.personalization') }}
                </h3>
                <span class="perso-badge">{{ $t('product.optional') }}</span>
              </div>
              <p class="perso-desc">{{ $t('product.personalizationDesc') }}</p>
              <textarea
                v-model="personnalisation"
                :placeholder="$t('product.personalizationPlaceholder')"
                rows="4"
                class="perso-textarea"
                maxlength="500"
              ></textarea>
              <div class="perso-footer">
                <span class="perso-counter">{{ personnalisation.length }}/500</span>
                <span v-if="personnalisation.length > 0" class="perso-info">
                  {{ $t('product.personalizationInfo') }}
                </span>
              </div>
            </div> -->

            <div class="produit-info__qty">
              <label>{{ $t('product.quantity') }}</label>
              <div class="qty-selector">
                <button 
                  class="qty-selector__btn" 
                  @click="qty > 1 ? qty-- : null"
                  :disabled="qty <= 1"
                  :aria-label="$t('product.decrease')"
                >
                  <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 7H11"/></svg>
                </button>
                <span class="qty-selector__value">{{ qty }}</span>
                <button 
                  class="qty-selector__btn" 
                  @click="qty++"
                  :aria-label="$t('product.increase')"
                >
                  <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M7 3V11M3 7H11"/></svg>
                </button>
              </div>
            </div>

            <div class="produit-info__actions">
              <button class="btn-add-cart" @click="addToCart">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                  <path d="M3 3H5L6 7M6 7H15L13 13H5L6 7Z"/><circle cx="7" cy="16" r="1.5"/><circle cx="14" cy="16" r="1.5"/>
                </svg>
                {{ $t('product.addToCart') }}
              </button>
              <router-link to="/panier" class="btn-go-cart">
                {{ $t('product.viewCart') }}
                <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 4L11 8L6 12"/></svg>
              </router-link>
            </div>

            <Transition name="toast">
              <div v-if="added" class="produit-info__toast">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M3 9L7 13L15 5"/></svg>
                {{ $t('product.added') }}
              </div>
            </Transition>
          </div>
        </div>
      </template>
    </div>
  </div>
</template>
<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import api, { imgUrl, formatPrice } from '../services/api'
import { usePanierStore } from '../stores/panier'

const route   = useRoute()
const panier  = usePanierStore()

const produit  = ref(null)
const loading  = ref(true)
const erreur   = ref('')
const qty      = ref(1)
const added    = ref(false)
const imgActive = ref('')
const personnalisation = ref('')
const images = computed(() => {
  if (!produit.value) return []
  const imgs = []
  if (produit.value.image_principale) imgs.push(imgUrl(produit.value.image_principale))
  if (produit.value.images) {
    produit.value.images.forEach(img => {
      const url = imgUrl(img.url)
      if (!imgs.includes(url)) imgs.push(url)
    })
  }
  return imgs
})

const openLightbox = () => {
  // À implémenter si besoin
}

const load = async () => {
  loading.value = true
  erreur.value = ''
  produit.value = null
  
  try {
    const { data } = await api.get(`/produits/slug/${route.params.slug}`)
    produit.value = data
    if (data.image_principale) imgActive.value = imgUrl(data.image_principale)
    else if (data.images?.length) imgActive.value = imgUrl(data.images[0].url)
  } catch (e) {
    if (e.response?.status === 404) {
      erreur.value = 'Ce produit n\'existe pas ou a été retiré.'
    } else {
      erreur.value = 'Une erreur est survenue lors du chargement du produit.'
    }
  } finally {
    loading.value = false
  }
}

const addToCart = () => {
  panier.ajouter(produit.value, qty.value)
  added.value = true
  setTimeout(() => { added.value = false }, 2500)
}

onMounted(load)
watch(() => route.params.slug, () => {
  qty.value = 1
  load()
})
</script>

<style scoped>
/* ============================================
   LAYOUT
   ============================================ */
.produit-page {
  padding: 32px 0 80px;
  min-height: 60vh;
  background: var(--bg-primary);
  transition: background 0.3s ease;
}

@media (min-width: 768px) {
  .produit-page { padding: 40px 0 100px; }
}

.produit-page__container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

/* ============================================
   BREADCRUMB
   ============================================ */
.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: var(--text-muted);
  margin-bottom: 32px;
  flex-wrap: wrap;
}

.breadcrumb a {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--text-muted);
  text-decoration: none;
  transition: color 0.2s ease;
}

.breadcrumb a:hover {
  color: var(--accent);
}

.breadcrumb__sep {
  color: var(--border);
}

.breadcrumb__current {
  color: var(--text-primary);
  font-weight: 600;
}

/* ============================================
   LOADING
   ============================================ */
.produit-loading {
  display: grid;
  grid-template-columns: 1fr;
  gap: 32px;
}

@media (min-width: 768px) {
  .produit-loading {
    grid-template-columns: 1fr 1fr;
    gap: 48px;
  }
}

.produit-loading__thumbs {
  display: flex;
  gap: 10px;
  margin-top: 12px;
}

.skeleton {
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--bg-tertiary) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 200% 100%;
  animation: shimmer 1.5s ease-in-out infinite;
  border-radius: 12px;
}

.skeleton--main {
  aspect-ratio: 1/1;
  border-radius: 16px;
}

.skeleton--thumb {
  width: 64px;
  height: 64px;
  border-radius: 10px;
}

.skeleton--cat {
  width: 100px;
  height: 24px;
  border-radius: 999px;
}

.skeleton--title {
  width: 80%;
  height: 36px;
}

.skeleton--price {
  width: 150px;
  height: 32px;
}

.skeleton--text {
  width: 100%;
  height: 80px;
}

.skeleton--text-short {
  width: 60%;
  height: 18px;
}

.skeleton--btn {
  width: 100%;
  height: 50px;
  border-radius: 14px;
}

.produit-loading__info {
  display: flex;
  flex-direction: column;
  gap: 16px;
  padding-top: 8px;
}

/* ============================================
   ERREUR
   ============================================ */
.produit-error {
  text-align: center;
  padding: 80px 20px;
}

.produit-error__icon-wrap {
  position: relative;
  width: 100px;
  height: 100px;
  margin: 0 auto 24px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.produit-error__icon-wrap span {
  font-size: 48px;
  position: relative;
  z-index: 1;
}

.produit-error__circle {
  position: absolute;
  inset: 0;
  background: var(--accent-light);
  border-radius: 50%;
  opacity: 0.5;
  animation: pulse 2s ease-in-out infinite;
}

.produit-error__title {
  font-size: 22px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.produit-error__desc {
  color: var(--text-muted);
  margin-bottom: 24px;
  font-size: 14px;
}

.produit-error__btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 12px 24px;
  background: var(--surface);
  border: 2px solid var(--border);
  border-radius: 12px;
  font-size: 14px;
  font-weight: 600;
  color: var(--text-primary);
  text-decoration: none;
  transition: all 0.3s ease;
}

.produit-error__btn:hover {
  border-color: var(--accent);
  color: var(--accent);
}

/* ============================================
   LAYOUT PRODUIT
   ============================================ */
.produit-layout {
  display: grid;
  grid-template-columns: 1fr;
  gap: 36px;
  align-items: start;
}

@media (min-width: 768px) {
  .produit-layout {
    grid-template-columns: 1fr 1fr;
    gap: 56px;
  }
}

/* ============================================
   GALERIE
   ============================================ */
.produit-gallery__main {
  position: relative;
  background: var(--bg-secondary);
  border-radius: 20px;
  overflow: hidden;
  aspect-ratio: 1/1;
  cursor: zoom-in;
}

.produit-gallery__main-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}

.produit-gallery__main:hover .produit-gallery__main-img {
  transform: scale(1.03);
}

.produit-gallery__placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 72px;
}

.produit-gallery__badge {
  position: absolute;
  top: 16px;
  left: 16px;
  background: #dc2626;
  color: #fff;
  padding: 6px 14px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
  z-index: 2;
}

.produit-gallery__zoom {
  position: absolute;
  bottom: 16px;
  right: 16px;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: rgba(255,255,255,0.9);
  border: 1px solid var(--border);
  color: var(--text-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  opacity: 0;
  transition: all 0.3s ease;
  z-index: 2;
}

.produit-gallery__main:hover .produit-gallery__zoom {
  opacity: 1;
}

.produit-gallery__zoom:hover {
  background: #fff;
  border-color: var(--accent);
  color: var(--accent);
}

/* Vignettes */
.produit-gallery__thumbs {
  display: flex;
  gap: 10px;
  margin-top: 14px;
  flex-wrap: wrap;
}

.produit-gallery__thumb {
  width: 72px;
  height: 72px;
  border-radius: 12px;
  overflow: hidden;
  border: 2px solid var(--border);
  cursor: pointer;
  padding: 0;
  background: var(--bg-secondary);
  transition: all 0.2s ease;
}

.produit-gallery__thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.produit-gallery__thumb--active {
  border-color: var(--accent);
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2);
}

.produit-gallery__thumb:hover {
  border-color: var(--accent);
}

/* ============================================
   INFOS
   ============================================ */
.produit-info {
  padding-top: 4px;
}

.produit-info__cat {
  display: inline-block;
  background: var(--accent-light);
  color: var(--accent);
  padding: 6px 14px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  margin-bottom: 16px;
}

.produit-info__title {
  font-size: 28px;
  font-weight: 800;
  letter-spacing: -0.02em;
  line-height: 1.15;
  color: var(--text-primary);
  margin-bottom: 8px;
}

@media (min-width: 768px) {
  .produit-info__title { font-size: 34px; }
}

.produit-info__marque {
  font-size: 14px;
  color: var(--text-muted);
  margin-bottom: 20px;
}

.produit-info__marque strong {
  color: var(--text-primary);
}

.produit-info__prix {
  margin-bottom: 24px;
  display: flex;
  align-items: baseline;
  gap: 12px;
  flex-wrap: wrap;
}

.produit-info__prix-current {
  font-size: 32px;
  font-weight: 800;
  color: var(--text-primary);
}

.produit-info__prix-current--promo {
  color: #dc2626;
}

.produit-info__prix-old {
  font-size: 18px;
  color: var(--text-muted);
  text-decoration: line-through;
}

.produit-info__desc {
  margin-bottom: 28px;
}

.produit-info__desc h3 {
  font-size: 14px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-muted);
  margin-bottom: 10px;
}

.produit-info__desc p {
  font-size: 15px;
  color: var(--text-secondary);
  line-height: 1.7;
}

.produit-info__qty {
  margin-bottom: 24px;
}

.produit-info__qty label {
  font-size: 12px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-muted);
  display: block;
  margin-bottom: 10px;
}

.qty-selector {
  display: inline-flex;
  align-items: center;
  border: 2px solid var(--border);
  border-radius: 999px;
  overflow: hidden;
}

.qty-selector__btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 42px;
  height: 42px;
  background: var(--bg-secondary);
  border: none;
  color: var(--text-primary);
  cursor: pointer;
  transition: all 0.2s ease;
}

.qty-selector__btn:hover:not(:disabled) {
  background: var(--border);
  color: var(--accent);
}

.qty-selector__btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.qty-selector__value {
  min-width: 56px;
  text-align: center;
  font-weight: 700;
  font-size: 16px;
  color: var(--text-primary);
}

/* Actions */
.produit-info__actions {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 16px;
}

.btn-add-cart {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  flex: 1;
  min-width: 200px;
  padding: 15px 24px;
  background: var(--accent);
  color: #fff;
  border: none;
  border-radius: 14px;
  font-weight: 700;
  font-size: 15px;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(59, 130, 246, 0.3);
}

.btn-add-cart:hover {
  background: var(--accent-hover);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(59, 130, 246, 0.4);
}

.btn-go-cart {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 15px 20px;
  background: var(--surface);
  color: var(--text-primary);
  border: 2px solid var(--border);
  border-radius: 14px;
  font-weight: 600;
  font-size: 14px;
  text-decoration: none;
  transition: all 0.3s ease;
}

.btn-go-cart:hover {
  border-color: var(--accent);
  color: var(--accent);
  transform: translateY(-2px);
}

/* Toast */
.produit-info__toast {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: #f0fdf4;
  color: #166534;
  border: 1px solid #bbf7d0;
  border-radius: 12px;
  padding: 12px 18px;
  font-size: 14px;
  font-weight: 600;
}

:global(.dark) .produit-info__toast {
  background: rgba(34, 197, 94, 0.1);
  color: #4ade80;
  border-color: rgba(34, 197, 94, 0.3);
}

.toast-enter-active {
  transition: all 0.3s ease;
}

.toast-leave-active {
  transition: all 0.2s ease;
}

.toast-enter-from {
  opacity: 0;
  transform: translateY(10px);
}

.toast-leave-to {
  opacity: 0;
}

/* ============================================
   ANIMATIONS
   ============================================ */
@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

@keyframes pulse {
  0%, 100% { transform: scale(1); opacity: 0.5; }
  50% { transform: scale(1.1); opacity: 0.3; }
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 480px) {
  .produit-page {
    padding: 20px 0 60px;
  }

  .breadcrumb {
    font-size: 12px;
    margin-bottom: 20px;
  }

  .produit-info__title {
    font-size: 24px;
  }

  .produit-info__prix-current {
    font-size: 26px;
  }

  .produit-gallery__thumb {
    width: 56px;
    height: 56px;
    border-radius: 10px;
  }

  .btn-add-cart,
  .btn-go-cart {
    width: 100%;
    flex: auto;
  }

  .produit-info__actions {
    flex-direction: column;
  }
}
</style>