<template>
  <div class="produit-page">
    <div class="produit-page__container">
      
      <!-- Loading -->
      <div v-if="loading" class="produit-loading">
        <div class="produit-loading__gallery">
          <div class="skeleton skeleton--main"></div>
          <div class="produit-loading__thumbs">
            <div class="skeleton skeleton--thumb"></div>
            <div class="skeleton skeleton--thumb"></div>
            <div class="skeleton skeleton--thumb"></div>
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
        <h2 class="produit-error__title">Produit introuvable</h2>
        <p class="produit-error__desc">{{ erreur }}</p>
        <router-link to="/boutique" class="produit-error__btn">
          <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
            <path d="M11 4L5 10M5 4L11 10"/>
          </svg>
          Retour à la boutique
        </router-link>
      </div>

      <!-- Contenu -->
      <template v-else-if="produit">
        
        <!-- Fil d'Ariane -->
        <nav class="breadcrumb" aria-label="Fil d'Ariane">
          <router-link to="/" class="breadcrumb__link">
            <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M1 7L7 1L13 7"/><path d="M3 5V13H8V10H10V13H11V5"/></svg>
            Accueil
          </router-link>
          <svg width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" class="breadcrumb__sep"><path d="M4 2L8 6L4 10"/></svg>
          <router-link to="/boutique" class="breadcrumb__link">Boutique</router-link>
          <svg width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" class="breadcrumb__sep"><path d="M4 2L8 6L4 10"/></svg>
          <span v-if="produit.Categorie" class="breadcrumb__link">{{ produit.Categorie.nom }}</span>
          <svg v-if="produit.Categorie" width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" class="breadcrumb__sep"><path d="M4 2L8 6L4 10"/></svg>
          <span class="breadcrumb__current">{{ produit.nom }}</span>
        </nav>

        <div class="produit-layout">
          
          <!-- Galerie -->
          <div class="produit-gallery">
            <div class="produit-gallery__main">
              <img
                v-if="imgActive"
                :src="imgActive"
                :alt="produit.nom"
                class="produit-gallery__main-img"
                @error="handleImageError"
              />
              <div v-else class="produit-gallery__placeholder">
                <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
                  <rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="M21 15l-5-5L5 21"/>
                </svg>
              </div>
              
              <!-- Badges -->
              <div class="produit-gallery__badges">
                <span v-if="produit.prix_promo" class="produit-gallery__badge produit-gallery__badge--promo">
                  -{{ Math.round((1 - produit.prix_promo / produit.prix_base) * 100) }}%
                </span>
                <span v-if="produit.nouveau" class="produit-gallery__badge produit-gallery__badge--new">
                  Nouveau
                </span>
              </div>

              <!-- Zoom indicator -->
              <div class="produit-gallery__zoom-hint">
                <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="9" r="5"/><path d="M13 13L18 18M9 6V12M6 9H12"/></svg>
              </div>
            </div>

            <!-- Miniatures -->
            <div v-if="produit.images_secondaires?.length" class="produit-gallery__thumbs">
              <button
                v-for="(img, idx) in produit.images_secondaires"
                :key="idx"
                class="produit-gallery__thumb"
                :class="{ 'produit-gallery__thumb--active': imgActive === imgUrl(img) }"
                @click="imgActive = imgUrl(img)"
              >
                <img :src="imgUrl(img)" :alt="`${produit.nom} - Image ${idx + 1}`" />
              </button>
            </div>
          </div>

          <!-- Infos -->
          <div class="produit-info">
            
            <!-- En-tête -->
            <div class="produit-info__header">
              <span v-if="produit.Categorie" class="produit-info__cat">{{ produit.Categorie.nom }}</span>
              <div v-if="produit.note" class="produit-info__rating">
                <svg v-for="i in 5" :key="i" width="16" height="16" viewBox="0 0 16 16" :fill="i <= Math.round(produit.note) ? '#f59e0b' : 'none'" stroke="#f59e0b" stroke-width="1.5"><path d="M8 1L10 5.5L15 6L11.5 9.5L12.5 14.5L8 12L3.5 14.5L4.5 9.5L1 6L6 5.5L8 1Z"/></svg>
                <span class="produit-info__rating-text">{{ produit.note }}/5</span>
              </div>
            </div>

            <h1 class="produit-info__title">{{ produit.nom }}</h1>
            <p v-if="produit.marque" class="produit-info__marque">
              par <strong>{{ produit.marque }}</strong>
            </p>

            <!-- Prix -->
            <div class="produit-info__prix">
              <template v-if="produit.prix_promo">
                <span class="produit-info__prix-old">{{ formatPrice(produit.prix_base) }}</span>
                <strong class="produit-info__prix-current produit-info__prix-current--promo">
                  {{ formatPrice(produit.prix_promo) }}
                </strong>
                <span class="produit-info__prix-save">
                  Économisez {{ formatPrice(produit.prix_base - produit.prix_promo) }}
                </span>
              </template>
              <template v-else>
                <strong class="produit-info__prix-current">{{ formatPrice(produit.prix_base) }}</strong>
              </template>
            </div>

            <!-- Stock -->
            <!-- <div class="produit-info__stock" :class="{ 
              'produit-info__stock--low': produit.stock > 0 && produit.stock <= 5, 
              'produit-info__stock--out': produit.stock === 0 
            }">
              <span class="produit-info__stock-dot"></span>
              <span v-if="produit.stock > 5">En stock</span>
              <span v-else-if="produit.stock > 0">Plus que {{ produit.stock }} en stock</span>
              <span v-else>Rupture de stock</span>
            </div> -->

            <!-- Description -->
            <div v-if="produit.description" class="produit-info__desc">
              <h3 class="produit-info__desc-title">
                <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 4H14M2 8H14M2 12H10"/></svg>
                Description
              </h3>
              <p>{{ produit.description }}</p>
            </div>

            <!-- Personnalisation
            <div class="produit-info__perso">
              <div class="perso-header">
                <h3>
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 11L11 2L14 5L5 14L2 14L2 11Z"/></svg>
                  Personnalisation
                </h3>
                <span class="perso-badge">Optionnel</span>
              </div>
              <p class="perso-desc">Décrivez votre demande de personnalisation (gravure, taille, couleur, texte…)</p>
              <textarea
                v-model="personnalisation"
                placeholder="Ex: Je voudrais une gravure &quot;J'aime Marie&quot; sur le bracelet, taille 18cm, couleur or rose…"
                class="perso-textarea"
                rows="3"
                maxlength="200"
              ></textarea>
              <div class="perso-footer">
                <span class="perso-counter">{{ personnalisation.length }}/200</span>
                <span class="perso-info">Votre demande sera vérifiée par notre équipe</span>
              </div>
            </div> -->

            <!-- Quantité -->
            <div class="produit-info__qty">
              <label>Quantité</label>
              <div class="qty-selector">
                <button class="qty-selector__btn" @click="qty > 1 ? qty-- : null" :disabled="qty <= 1 || produit.stock === 0" aria-label="Diminuer">
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 8H13"/></svg>
                </button>
                <span class="qty-selector__value">{{ qty }}</span>
                <button class="qty-selector__btn" @click="qty++" :disabled="produit.stock === 0" aria-label="Augmenter">
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M8 3V13M3 8H13"/></svg>
                </button>
              </div>
            </div>

            <!-- Actions -->
            <div class="produit-info__actions">
              <button class="btn-add-cart" @click="addToCart" :disabled="produit.stock === 0">
                <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <circle cx="7" cy="18" r="1.5"/><circle cx="16" cy="18" r="1.5"/>
                  <path d="M1 1H3.5L6 13H18L20 5H5"/>
                </svg>
                {{ produit.stock === 0 ? 'Indisponible' : 'Ajouter au panier' }}
              </button>
              <button class="btn-wishlist" @click="toggleWishlist" :class="{ 'btn-wishlist--active': isWishlisted }" aria-label="Ajouter aux favoris">
                <svg width="20" height="20" viewBox="0 0 20 20" :fill="isWishlisted ? 'currentColor' : 'none'" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M17 4C15.5 2.5 13 2.5 10 5C7 2.5 4.5 2.5 3 4C1 6 1 9 3 11L10 18L17 11C19 9 19 6 17 4Z"/></svg>
              </button>
            </div>

            <!-- Bouton panier -->
            <router-link to="/panier" class="btn-go-cart">
              Voir le panier
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 8H13M10 5L13 8L10 11"/></svg>
            </router-link>

            <!-- Toast -->
            <Transition name="toast">
              <div v-if="added" class="produit-info__toast">
                <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M3 10L8 15L17 4"/></svg>
                <span>Ajouté au panier avec succès !</span>
              </div>
            </Transition>

            <!-- Infos supplémentaires -->
            <div class="produit-info__extra">
              <div class="produit-info__extra-item">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M16 1L6 11L2 9"/></svg>
                <span>Qualité garantie</span>
              </div>
              <div class="produit-info__extra-item">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="2" y="4" width="14" height="11" rx="2"/><path d="M6 9H12M9 6V12"/></svg>
                <span>Paiement sécurisé</span>
              </div>
              <div class="produit-info__extra-item">
                <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="9" r="7"/><path d="M9 5V9L12 11"/></svg>
                <span>Livraison rapide</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Produits similaires -->
        <div v-if="produitsSimilaires?.length" class="produit-similaires">
          <h2 class="produit-similaires__title">Produits similaires</h2>
          <div class="produit-similaires__grid">
            <ProduitCard v-for="p in produitsSimilaires" :key="p.id" :produit="p" />
          </div>
        </div>
      </template>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import api, { imgUrl, formatPrice } from '../services/api'
import { usePanierStore } from '../stores/panier'
import ProduitCard from '../components/ProduitCard.vue'

const route   = useRoute()
const panier  = usePanierStore()

const produit            = ref(null)
const produitsSimilaires = ref([])
const loading            = ref(true)
const erreur             = ref('')
const qty                = ref(1)
const added              = ref(false)
const imgActive          = ref('')
const personnalisation   = ref('')
const isWishlisted       = ref(false)
const imageVersion       = ref(Date.now())

const load = async () => {
  loading.value = true
  erreur.value = ''
  produit.value = null
  imageVersion.value = Date.now()
  
  try {
    const { data } = await api.get(`/produits/slug/${route.params.slug}`)
    produit.value = data
    
    if (data.image_principale) {
      imgActive.value = imgUrl(data.image_principale) + '?v=' + imageVersion.value
    }
    
    // Charger les produits similaires
    if (data.Categorie?.id) {
      try {
        const similaires = await api.get(`/produits?categorie=${data.Categorie.id}&limit=4&exclude=${data.id}`)
        produitsSimilaires.value = similaires.data.produits || similaires.data || []
      } catch {
        produitsSimilaires.value = []
      }
    }
    
    // Vérifier wishlist
    checkWishlist(data.id)
    
  } catch (e) {
    if (e.response?.status === 404) {
      erreur.value = "Ce produit n'existe pas ou a été retiré."
    } else {
      erreur.value = 'Une erreur est survenue lors du chargement du produit.'
    }
  } finally {
    loading.value = false
  }
}

const handleImageError = () => {
  imgActive.value = ''
}

const checkWishlist = (produitId) => {
  try {
    const wishlist = JSON.parse(localStorage.getItem('wishlist') || '[]')
    isWishlisted.value = wishlist.includes(produitId)
  } catch {
    isWishlisted.value = false
  }
}

const toggleWishlist = () => {
  try {
    const wishlist = JSON.parse(localStorage.getItem('wishlist') || '[]')
    if (isWishlisted.value) {
      const index = wishlist.indexOf(produit.value.id)
      if (index > -1) wishlist.splice(index, 1)
    } else {
      wishlist.push(produit.value.id)
    }
    localStorage.setItem('wishlist', JSON.stringify(wishlist))
    isWishlisted.value = !isWishlisted.value
  } catch {}
}

const addToCart = () => {
  if (produit.value.stock === 0) return
  panier.ajouter({ ...produit.value, personnalisation: personnalisation.value || null }, qty.value)
  added.value = true
  setTimeout(() => { added.value = false }, 2500)
}

onMounted(load)
watch(() => route.params.slug, () => { 
  qty.value = 1
  personnalisation.value = '' 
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

@media (min-width: 768px) {
  .produit-page__container { padding: 0 32px; }
}

/* ============================================
   BREADCRUMB
   ============================================ */
.breadcrumb { 
  display: flex; 
  align-items: center; 
  gap: 6px; 
  font-size: 13px; 
  color: var(--text-muted); 
  margin-bottom: 32px; 
  flex-wrap: wrap; 
}

.breadcrumb__link { 
  display: inline-flex; 
  align-items: center; 
  gap: 4px; 
  color: var(--text-muted); 
  text-decoration: none; 
  transition: color 0.2s ease; 
  white-space: nowrap;
}

.breadcrumb__link:hover { 
  color: var(--accent); 
}

.breadcrumb__sep { 
  color: var(--border); 
  flex-shrink: 0;
}

.breadcrumb__current { 
  color: var(--text-primary); 
  font-weight: 600; 
  white-space: nowrap; 
  overflow: hidden; 
  text-overflow: ellipsis; 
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
  gap: 8px;
  margin-top: 12px;
}

.skeleton { 
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg-tertiary) 50%, var(--bg-secondary) 75%); 
  background-size: 200% 100%; 
  animation: shimmer 1.5s ease-in-out infinite; 
  border-radius: 12px; 
}

.skeleton--main { 
  aspect-ratio: 1/1; 
  border-radius: 16px; 
}

.skeleton--thumb {
  width: 60px;
  height: 60px;
  border-radius: 8px;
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
  transform: translateY(-1px);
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
  transition: transform 0.5s cubic-bezier(0.4, 0, 0.2, 1);
}

.produit-gallery__main:hover .produit-gallery__main-img {
  transform: scale(1.5);
}

.produit-gallery__placeholder { 
  width: 100%; 
  height: 100%; 
  display: flex; 
  align-items: center; 
  justify-content: center; 
  color: var(--text-muted);
  opacity: 0.5;
}

.produit-gallery__badges {
  position: absolute;
  top: 12px;
  left: 12px;
  display: flex;
  gap: 6px;
  z-index: 2;
}

.produit-gallery__badge { 
  padding: 5px 10px; 
  border-radius: 6px; 
  font-size: 11px; 
  font-weight: 700; 
}

.produit-gallery__badge--promo { 
  background: #ef4444; 
  color: #fff; 
}

.produit-gallery__badge--new { 
  background: #10b981; 
  color: #fff; 
}

.produit-gallery__zoom-hint {
  position: absolute;
  bottom: 12px;
  right: 12px;
  background: rgba(0, 0, 0, 0.6);
  backdrop-filter: blur(8px);
  border-radius: 50%;
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  opacity: 0;
  transition: opacity 0.3s ease;
}

.produit-gallery__main:hover .produit-gallery__zoom-hint {
  opacity: 1;
}

/* Miniatures */
.produit-gallery__thumbs {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}

.produit-gallery__thumb {
  width: 64px;
  height: 64px;
  border-radius: 8px;
  overflow: hidden;
  border: 2px solid transparent;
  cursor: pointer;
  padding: 0;
  background: none;
  transition: all 0.2s ease;
  flex-shrink: 0;
}

.produit-gallery__thumb:hover {
  border-color: var(--accent);
  transform: translateY(-2px);
}

.produit-gallery__thumb--active {
  border-color: var(--accent);
  box-shadow: 0 0 0 2px var(--accent-light);
}

.produit-gallery__thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/* ============================================
   INFOS
   ============================================ */
.produit-info { 
  padding-top: 4px; 
}

.produit-info__header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
  flex-wrap: wrap;
  gap: 8px;
}

.produit-info__cat { 
  display: inline-block; 
  background: var(--accent-light); 
  color: var(--accent); 
  padding: 5px 12px; 
  border-radius: 999px; 
  font-size: 11px; 
  font-weight: 700; 
  text-transform: uppercase; 
  letter-spacing: 0.05em; 
}

.produit-info__rating {
  display: flex;
  align-items: center;
  gap: 4px;
}

.produit-info__rating-text {
  font-size: 13px;
  font-weight: 600;
  color: var(--text-primary);
  margin-left: 4px;
}

.produit-info__title { 
  font-size: 28px; 
  font-weight: 800; 
  letter-spacing: -0.02em; 
  line-height: 1.15; 
  color: var(--text-primary); 
  margin-bottom: 8px; 
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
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
  font-weight: 600;
}

.produit-info__prix { 
  margin-bottom: 16px; 
  display: flex; 
  align-items: baseline; 
  gap: 10px; 
  flex-wrap: wrap; 
}

.produit-info__prix-current { 
  font-size: 32px; 
  font-weight: 800; 
  color: var(--text-primary); 
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
  letter-spacing: -0.02em;
}

.produit-info__prix-current--promo { 
  color: #ef4444; 
}

.produit-info__prix-old { 
  font-size: 18px; 
  color: var(--text-muted); 
  text-decoration: line-through; 
}

.produit-info__prix-save {
  display: inline-block;
  padding: 4px 10px;
  background: #fef2f2;
  color: #dc2626;
  border-radius: 999px;
  font-size: 11px;
  font-weight: 600;
}

/* Stock */
.produit-info__stock {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 24px;
  font-size: 13px;
  font-weight: 600;
  color: #10b981;
}

.produit-info__stock--low {
  color: #f59e0b;
}

.produit-info__stock--out {
  color: #ef4444;
}

.produit-info__stock-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: currentColor;
  animation: pulse-dot 2s ease-in-out infinite;
}

@keyframes pulse-dot {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

.produit-info__desc { 
  margin-bottom: 24px; 
}

.produit-info__desc-title {
  font-size: 13px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-muted);
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.produit-info__desc p { 
  font-size: 15px; 
  color: var(--text-secondary); 
  line-height: 1.7; 
}

/* ============================================
   PERSONNALISATION
   ============================================ */
.produit-info__perso { 
  margin-bottom: 24px; 
  padding: 20px; 
  background: var(--bg-secondary); 
  border-radius: 14px; 
  border: 1px solid var(--border); 
  transition: all 0.3s ease; 
}

.produit-info__perso:focus-within { 
  border-color: var(--accent); 
  box-shadow: 0 0 0 3px rgba(59,130,246,0.08); 
}

.perso-header { 
  display: flex; 
  align-items: center; 
  justify-content: space-between; 
  margin-bottom: 6px; 
}

.perso-header h3 { 
  display: flex; 
  align-items: center; 
  gap: 6px; 
  font-size: 14px; 
  font-weight: 700; 
  text-transform: uppercase; 
  letter-spacing: 0.05em; 
  color: var(--text-primary); 
  margin: 0; 
}

.perso-badge { 
  font-size: 10px; 
  font-weight: 600; 
  text-transform: uppercase; 
  padding: 3px 10px; 
  border-radius: 999px; 
  background: var(--accent-light); 
  color: var(--accent); 
}

.perso-desc { 
  font-size: 13px; 
  color: var(--text-muted); 
  margin-bottom: 12px; 
  line-height: 1.4; 
}

.perso-textarea { 
  width: 100%; 
  padding: 12px 16px; 
  border: 2px solid var(--border); 
  border-radius: 12px; 
  font-size: 14px; 
  font-family: inherit; 
  background: var(--input-bg); 
  color: var(--text-primary); 
  resize: vertical; 
  transition: all 0.2s ease; 
  line-height: 1.5; 
}

.perso-textarea:focus { 
  border-color: var(--accent); 
  outline: none; 
}

.perso-textarea::placeholder { 
  color: var(--text-muted); 
}

.perso-footer { 
  display: flex; 
  justify-content: space-between; 
  align-items: center; 
  margin-top: 8px; 
  gap: 10px; 
  flex-wrap: wrap; 
}

.perso-counter { 
  font-size: 11px; 
  color: var(--text-muted); 
  font-weight: 500; 
}

.perso-info { 
  font-size: 11px; 
  color: var(--accent); 
  font-weight: 500; 
}

/* ============================================
   QUANTITÉ
   ============================================ */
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
  background: var(--surface);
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

/* ============================================
   ACTIONS
   ============================================ */
.produit-info__actions { 
  display: flex; 
  gap: 12px; 
  flex-wrap: wrap; 
  margin-bottom: 12px; 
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
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
  box-shadow: 0 4px 15px rgba(59,130,246,0.3);
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
  white-space: nowrap;
}

.btn-add-cart:hover:not(:disabled) { 
  background: var(--accent-hover); 
  transform: translateY(-2px); 
  box-shadow: 0 6px 20px rgba(59,130,246,0.4); 
}

.btn-add-cart:active:not(:disabled) {
  transform: translateY(0);
}

.btn-add-cart:disabled { 
  opacity: 0.5; 
  cursor: not-allowed; 
}

.btn-wishlist {
  width: 50px;
  height: 50px;
  border-radius: 14px;
  border: 2px solid var(--border);
  background: var(--surface);
  color: var(--text-muted);
  cursor: pointer;
  transition: all 0.3s ease;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.btn-wishlist:hover {
  border-color: var(--accent);
  color: var(--accent);
}

.btn-wishlist--active {
  background: #fef2f2;
  border-color: #ef4444;
  color: #ef4444;
}

.btn-go-cart { 
  display: inline-flex; 
  align-items: center; 
  justify-content: center; 
  gap: 8px; 
  padding: 12px 20px; 
  background: var(--surface); 
  color: var(--text-primary); 
  border: 2px solid var(--border); 
  border-radius: 12px; 
  font-weight: 600; 
  font-size: 14px; 
  text-decoration: none; 
  transition: all 0.3s ease; 
  margin-bottom: 16px;
}

.btn-go-cart:hover { 
  border-color: var(--accent); 
  color: var(--accent); 
  transform: translateY(-2px); 
}

.produit-info__toast { 
  display: inline-flex; 
  align-items: center; 
  gap: 10px; 
  background: #f0fdf4; 
  color: #166534; 
  border: 1px solid #bbf7d0; 
  border-radius: 12px; 
  padding: 12px 18px; 
  font-size: 14px; 
  font-weight: 600; 
  margin-bottom: 20px;
}

:global(.dark) .produit-info__toast { 
  background: rgba(34,197,94,0.1); 
  color: #4ade80; 
  border-color: rgba(34,197,94,0.3); 
}

.toast-enter-active { 
  transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1); 
}

.toast-leave-active { 
  transition: all 0.3s ease; 
}

.toast-enter-from { 
  opacity: 0; 
  transform: translateY(-10px); 
}

.toast-leave-to { 
  opacity: 0; 
}

/* Infos supplémentaires */
.produit-info__extra {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
  padding-top: 20px;
  border-top: 1px solid var(--border);
}

.produit-info__extra-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: var(--text-muted);
  font-weight: 500;
}

.produit-info__extra-item svg {
  flex-shrink: 0;
  color: var(--accent);
}

/* ============================================
   PRODUITS SIMILAIRES
   ============================================ */
.produit-similaires {
  margin-top: 80px;
  padding-top: 40px;
  border-top: 1px solid var(--border);
}

.produit-similaires__title {
  font-size: 22px;
  font-weight: 800;
  color: var(--text-primary);
  margin-bottom: 24px;
  letter-spacing: -0.02em;
}

.produit-similaires__grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

@media (min-width: 640px) {
  .produit-similaires__grid {
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
  }
}

@media (min-width: 1024px) {
  .produit-similaires__grid {
    grid-template-columns: repeat(4, 1fr);
    gap: 20px;
  }
}

/* ============================================
   ANIMATIONS
   ============================================ */
@keyframes shimmer { 
  0% { background-position: 200% 0; } 
  100% { background-position: -200% 0; } 
}

@keyframes pulse { 
  0%, 100% { transform:scale(1); opacity:0.5; } 
  50% { transform:scale(1.1); opacity:0.3; } 
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 480px) {
  .produit-page { padding: 20px 0 60px; }
  .breadcrumb { font-size: 12px; margin-bottom: 20px; }
  .produit-info__title { font-size: 24px; }
  .produit-info__prix-current { font-size: 26px; }
  .produit-info__perso { padding: 16px; }
  .perso-textarea { font-size: 13px; }
  .btn-add-cart, .btn-go-cart, .btn-wishlist { width: 100%; flex: auto; }
  .produit-info__actions { flex-direction: column; }
  .produit-similaires { margin-top: 48px; }
  .produit-similaires__grid { grid-template-columns: repeat(2, 1fr); gap: 10px; }
}
</style>