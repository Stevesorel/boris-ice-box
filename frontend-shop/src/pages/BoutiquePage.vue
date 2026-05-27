<template>
  <div class="boutique">
    <div class="boutique__container">
      
      <!-- Header -->
      <div class="boutique__header">
        <div>
          <h1 class="boutique__title">{{ $t('boutique.title') }}</h1>
          <p class="boutique__count">{{ produitsFiltres.length }} {{ $t('boutique.available') }}</p>
        </div>
        
        <!-- Bouton filtre mobile -->
        <button 
          class="boutique__filter-toggle"
          @click="showFilters = !showFilters"
          :aria-label="$t('boutique.filters')"
        >
          <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
            <path d="M3 5H17M6 10H14M8 15H12"/>
          </svg>
          {{ $t('boutique.filters') }}
          <span v-if="activeFiltersCount > 0" class="boutique__filter-badge">{{ activeFiltersCount }}</span>
        </button>
      </div>

      <div class="boutique__body">
        
        <!-- Overlay mobile -->
        <div 
          v-if="showFilters" 
          class="boutique__overlay" 
          @click="showFilters = false"
        ></div>

        <!-- Sidebar filtres -->
        <aside 
          class="filters" 
          :class="{ 'filters--open': showFilters }"
        >
          <div class="filters__header">
            <h3>{{ $t('boutique.filters') }}</h3>
            <button 
              class="filters__close"
              @click="showFilters = false"
              :aria-label="$t('nav.close')"
            >
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M5 5L15 15M5 15L15 5"/>
              </svg>
            </button>
          </div>

          <!-- Recherche -->
          <div class="filter-block">
            <h4 class="filter-block__title">
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2"><circle cx="7" cy="7" r="5"/><path d="M11 11L14 14"/></svg>
              {{ $t('boutique.search') }}
            </h4>
            <div class="filter-block__search-wrap">
              <input 
                v-model="search" 
                :placeholder="$t('boutique.searchPlaceholder')" 
                class="filter-block__search" 
              />
              <svg v-if="search" class="filter-block__search-icon" width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" @click="search = ''"><path d="M4 4L12 12M4 12L12 4"/></svg>
            </div>
          </div>

          <!-- Catégories -->
          <div class="filter-block">
            <h4 class="filter-block__title">
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2"><rect x="1" y="1" width="6" height="6" rx="1"/><rect x="9" y="1" width="6" height="6" rx="1"/><rect x="1" y="9" width="6" height="6" rx="1"/><rect x="9" y="9" width="6" height="6" rx="1"/></svg>
              {{ $t('boutique.categories') }}
            </h4>
            <div class="filter-block__options">
              <label 
                class="filter-option" 
                :class="{ 'filter-option--active': catId === null }"
              >
                <input type="radio" v-model="catId" :value="null" />
                <span class="filter-option__dot"></span>
                <span>{{ $t('boutique.all') }}</span>
              </label>
              <label 
                v-for="c in categories" 
                :key="c.id" 
                class="filter-option"
                :class="{ 'filter-option--active': catId === c.id }"
              >
                <input type="radio" v-model="catId" :value="c.id" />
                <span class="filter-option__dot"></span>
                <span>{{ c.nom }}</span>
              </label>
            </div>
          </div>

          <!-- Prix -->
          <div class="filter-block">
            <h4 class="filter-block__title">
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2"><circle cx="8" cy="8" r="7"/><path d="M8 2V14M2 8H14"/></svg>
              {{ $t('boutique.maxPrice') }}
            </h4>
            <div class="filter-block__range-wrap">
              <input 
                type="range" 
                v-model="prixMax" 
                :min="0" 
                :max="maxPrix" 
                step="500" 
                class="filter-block__range" 
              />
              <div class="filter-block__range-labels">
                <span>0 FCFA</span>
                <span class="filter-block__range-val">{{ Number(prixMax).toLocaleString('fr-FR') }} FCFA</span>
              </div>
            </div>
          </div>

          <!-- Reset -->
          <button class="filters__reset" @click="resetFiltres">
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 2V6H6"/><path d="M14 14V10H10"/><path d="M6 2C3.5 2 1.5 4 1.5 6.5M10 14C12.5 14 14.5 12 14.5 9.5"/></svg>
            {{ $t('boutique.reset') }}
          </button>
        </aside>

        <!-- Grille produits -->
        <div class="products-area">
          
          <div v-if="!loading && produitsFiltres.length > 0" class="products-area__toolbar">
            <span class="products-area__result">{{ produitsFiltres.length }} {{ $t('boutique.results') }}</span>
          </div>

          <div v-if="loading" class="products-grid">
            <div v-for="i in 8" :key="i" class="skeleton"></div>
          </div>

          <div v-else-if="produitsFiltres.length === 0" class="empty">
            <span class="empty__icon" aria-hidden="true">🔍</span>
            <h3 class="empty__title">{{ $t('boutique.empty') }}</h3>
            <p class="empty__desc">{{ $t('boutique.emptyDesc') }}</p>
            <button class="empty__btn" @click="resetFiltres">{{ $t('boutique.emptyBtn') }}</button>
          </div>

          <TransitionGroup name="product-list" tag="div" class="products-grid" appear>
            <div v-for="(p, i) in produitsFiltres" :key="p.id" :style="{ animationDelay: i * 0.03 + 's' }" class="product-wrapper">
              <ProduitCard :produit="p" />
            </div>
          </TransitionGroup>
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
import { useSocket } from '../composables/useSocket'

const route       = useRoute()
const produits    = ref([])
const categories  = ref([])
const loading     = ref(true)
const search      = ref('')
const catId       = ref(null)
const prixMax     = ref(500000)
const showFilters = ref(false)

const { on } = useSocket()

on('produit:added', (nouveauProduit) => {
  if (!produits.value.find(p => p.id === nouveauProduit.id)) {
    produits.value.unshift(nouveauProduit)
  }
})

const maxPrix = computed(() => {
  if (!produits.value.length) return 500000
  return Math.max(...produits.value.map(p => Number(p.prix_base)))
})

const activeFiltersCount = computed(() => {
  let count = 0
  if (search.value) count++
  if (catId.value) count++
  if (Number(prixMax.value) < maxPrix.value) count++
  return count
})

onMounted(async () => {
  try {
    const [pr, cats] = await Promise.all([
      api.get('/produits'),
      api.get('/categories')
    ])
    produits.value   = pr.data.produits.filter(p => p.actif)
    categories.value = cats.data.filter(c => c.actif)
    prixMax.value    = maxPrix.value

    if (route.query.q)   search.value = route.query.q
    if (route.query.cat) catId.value  = Number(route.query.cat)
  } catch (error) {
    console.error('Erreur de chargement:', error)
  } finally {
    loading.value = false
  }
})

watch(() => route.query, (q) => {
  if (q.q)   search.value = q.q
  if (q.cat) catId.value  = Number(q.cat)
})

const produitsFiltres = computed(() => {
  return produits.value.filter(p => {
    const s = search.value.toLowerCase().trim()
    const matchSearch = !s || p.nom.toLowerCase().includes(s)
    const matchCat    = !catId.value || p.Categorie?.id === catId.value
    const matchPrix   = Number(p.prix_base) <= Number(prixMax.value)
    return matchSearch && matchCat && matchPrix
  })
})

const resetFiltres = () => {
  search.value  = ''
  catId.value   = null
  prixMax.value = maxPrix.value
}

watch(catId, () => {
  if (window.innerWidth < 900) {
    showFilters.value = false
  }
})
</script>

<style scoped>
/* ============================================
   LAYOUT - Pleine largeur TOTALE
   ============================================ */
.boutique {
  padding: 40px 0 80px;
  min-height: 60vh;
  background: var(--bg-primary);
  transition: background 0.3s ease;
  width: 100%;
}

@media (min-width: 768px) {
  .boutique { padding: 56px 0 100px; }
}

.boutique__container {
  width: 100%;
  margin: 0;
  padding: 0 16px;
}

@media (min-width: 768px) {
  .boutique__container { padding: 0 24px; }
}

/* ============================================
   HEADER
   ============================================ */
.boutique__header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 32px;
  flex-wrap: wrap;
  gap: 16px;
}

.boutique__title {
  font-size: 28px;
  font-weight: 800;
  letter-spacing: -0.02em;
  color: var(--text-primary);
}

@media (min-width: 768px) {
  .boutique__title { font-size: 36px; }
}

.boutique__count {
  color: var(--text-muted);
  margin-top: 4px;
  font-size: 14px;
}

.boutique__filter-toggle {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 18px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  font-size: 14px;
  font-weight: 600;
  color: var(--text-primary);
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
}

.boutique__filter-toggle:hover {
  border-color: var(--accent);
  color: var(--accent);
}

.boutique__filter-badge {
  position: absolute;
  top: -6px;
  right: -6px;
  min-width: 18px;
  height: 18px;
  background: var(--accent);
  color: #fff;
  font-size: 10px;
  font-weight: 700;
  border-radius: 999px;
  display: flex;
  align-items: center;
  justify-content: center;
}

@media (min-width: 900px) {
  .boutique__filter-toggle { display: none; }
}

/* ============================================
   BODY
   ============================================ */
.boutique__body {
  display: grid;
  grid-template-columns: 1fr;
  gap: 24px;
  align-items: start;
  position: relative;
}

@media (min-width: 900px) {
  .boutique__body {
    grid-template-columns: 260px 1fr;
    gap: 24px;
  }
}

.boutique__overlay {
  display: none;
}

@media (max-width: 899px) {
  .boutique__overlay {
    display: block;
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.5);
    z-index: 40;
    backdrop-filter: blur(2px);
  }
}

/* ============================================
   FILTRES
   ============================================ */
.filters {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 24px;
  position: static;
  transition: all 0.3s ease;
}

@media (max-width: 899px) {
  .filters {
    position: fixed;
    top: 64px;
    left: 0;
    bottom: 0;
    width: 320px;
    max-width: 85vw;
    z-index: 60;
    border-radius: 0 16px 16px 0;
    transform: translateX(-100%);
    overflow-y: auto;
    box-shadow: var(--shadow-lg);
  }

  .filters--open { transform: translateX(0); }
}

@media (min-width: 900px) {
  .filters { position: sticky; top: calc(64px + 24px); }
}

.filters__header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding-bottom: 16px;
  border-bottom: 1px solid var(--border);
}

.filters__header h3 { font-size: 18px; font-weight: 700; color: var(--text-primary); }

.filters__close {
  display: flex; align-items: center; justify-content: center;
  width: 32px; height: 32px; border-radius: 8px; border: none;
  background: var(--bg-secondary); color: var(--text-secondary);
  cursor: pointer; transition: all 0.2s ease;
}

.filters__close:hover { background: var(--border); color: var(--text-primary); }

@media (min-width: 900px) {
  .filters__header, .filters__close { display: none; }
}

.filter-block {
  margin-bottom: 24px; padding-bottom: 24px;
  border-bottom: 1px solid var(--border);
}

.filter-block:last-of-type { border-bottom: none; margin-bottom: 20px; padding-bottom: 0; }

.filter-block__title {
  display: flex; align-items: center; gap: 8px;
  font-size: 12px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.06em; color: var(--text-muted); margin-bottom: 14px;
}

.filter-block__search-wrap { position: relative; }

.filter-block__search {
  width: 100%; padding: 11px 36px 11px 14px;
  border: 2px solid var(--border); border-radius: 12px;
  font-size: 14px; background: var(--input-bg); color: var(--text-primary);
  transition: all 0.2s ease;
}

.filter-block__search:focus {
  border-color: var(--accent); outline: none;
  box-shadow: 0 0 0 3px rgba(59,130,246,0.1);
}

.filter-block__search::placeholder { color: var(--text-muted); }

.filter-block__search-icon {
  position: absolute; right: 12px; top: 50%;
  transform: translateY(-50%); cursor: pointer;
  color: var(--text-muted); transition: color 0.2s;
}

.filter-block__search-icon:hover { color: var(--text-primary); }

.filter-block__options {
  display: flex; flex-direction: column; gap: 2px;
  max-height: 200px; overflow-y: auto;
}

.filter-option {
  display: flex; align-items: center; gap: 10px;
  padding: 9px 12px; border-radius: 10px; cursor: pointer;
  font-size: 14px; color: var(--text-secondary); transition: all 0.2s ease;
}

.filter-option:hover { background: var(--bg-secondary); color: var(--text-primary); }
.filter-option--active { background: var(--accent-light); color: var(--accent); font-weight: 600; }
.filter-option input[type="radio"] { display: none; }

.filter-option__dot {
  width: 16px; height: 16px; border-radius: 50%;
  border: 2px solid var(--border); display: flex;
  align-items: center; justify-content: center;
  flex-shrink: 0; transition: all 0.2s ease;
}

.filter-option__dot::after {
  content: ''; width: 8px; height: 8px; border-radius: 50%;
  background: var(--accent); transform: scale(0); transition: transform 0.2s ease;
}

.filter-option--active .filter-option__dot { border-color: var(--accent); }
.filter-option--active .filter-option__dot::after { transform: scale(1); }

.filter-block__range-wrap { padding: 0 2px; }
.filter-block__range { width: 100%; accent-color: var(--accent); margin-bottom: 8px; cursor: pointer; }

.filter-block__range-labels {
  display: flex; justify-content: space-between;
  font-size: 11px; color: var(--text-muted);
}

.filter-block__range-val { font-weight: 700; color: var(--accent); font-size: 12px; }

.filters__reset {
  width: 100%; padding: 12px;
  background: var(--bg-secondary); border: 1px solid var(--border);
  border-radius: 12px; font-size: 13px; font-weight: 600;
  color: var(--text-secondary); cursor: pointer;
  transition: all 0.2s ease; display: flex;
  align-items: center; justify-content: center; gap: 8px;
}

.filters__reset:hover { background: #fef2f2; border-color: #fca5a5; color: #dc2626; }

/* ============================================
   PRODUCTS AREA
   ============================================ */
.products-area__toolbar { margin-bottom: 12px; }
.products-area__result { font-size: 13px; color: var(--text-muted); }

/* ============================================
   GRID - Écarts réduits entre les cartes
   ============================================ */
.products-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 8px; /* ✅ Écart réduit */
  align-items: stretch;
}

@media (min-width: 500px) {
  .products-grid { 
    grid-template-columns: repeat(3, 1fr);
    gap: 8px; 
  }
}

@media (min-width: 768px) {
  .products-grid { 
    grid-template-columns: repeat(3, 1fr);
    gap: 10px; 
  }
}

@media (min-width: 1024px) {
  .products-grid { 
    grid-template-columns: repeat(4, 1fr);
    gap: 10px; 
  }
}

@media (min-width: 1280px) {
  .products-grid { 
    grid-template-columns: repeat(5, 1fr);
    gap: 12px; 
  }
}

@media (min-width: 1600px) {
  .products-grid { 
    grid-template-columns: repeat(6, 1fr);
    gap: 12px; 
  }
}

@media (min-width: 1920px) {
  .products-grid { 
    grid-template-columns: repeat(7, 1fr);
    gap: 14px; 
  }
}

/* ============================================
   PRODUIT CARD - Style final optimisé
   ============================================ */
.product-wrapper {
  height: 100%;
  animation: cardIn 0.5s cubic-bezier(0.4, 0, 0.2, 1) both;
}

@keyframes cardIn {
  from { opacity: 0; transform: translateY(20px) scale(0.95); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}

:deep(.prod-card) {
  height: 100%;
  display: flex;
  flex-direction: column;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 10px;
  overflow: hidden;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

:deep(.prod-card:hover) {
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0,0,0,0.06);
  border-color: var(--accent);
}

:deep(.prod-img-wrap) {
  aspect-ratio: 1/1;
  background: var(--bg-secondary);
  overflow: hidden;
}

:deep(.prod-img) {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.5s ease;
}

:deep(.prod-card:hover .prod-img) {
  transform: scale(1.04);
}

:deep(.prod-info) {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 10px 10px 6px;
}

/* ✅ Catégorie - discrète en haut */
:deep(.prod-cat) {
  font-size: 9px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--accent);
  margin-bottom: 6px;
  opacity: 0.8;
}

/* ✅ PRIX - Bien visible, bonne taille */
:deep(.prod-prix-wrap) {
  margin-bottom: 8px;
}

:deep(.prod-prix) {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
}

:deep(.prod-prix-actuel) {
  font-size: 16px;
  font-weight: 700;
  color: var(--text-primary);
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  letter-spacing: -0.01em;
}

:deep(.prod-prix-ancien) {
  font-size: 12px;
  color: var(--text-muted);
  text-decoration: line-through;
  font-weight: 400;
}

:deep(.prod-prix-reduction) {
  font-size: 10px;
  font-weight: 600;
  background: #fee2e2;
  color: #dc2626;
  padding: 2px 6px;
  border-radius: 4px;
}

/* ✅ Nom du produit */
:deep(.prod-nom) {
  font-size: 13px;
  font-weight: 500;
  color: var(--text-primary);
  line-height: 1.4;
  margin-bottom: 4px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
}

/* ✅ Marque */
:deep(.prod-marque) {
  font-size: 11px;
  color: var(--text-muted);
  font-weight: 400;
  margin-bottom: auto;
  opacity: 0.7;
}

/* ✅ Footer avec bouton panier EN BAS */
:deep(.prod-footer) {
  padding: 8px 10px 10px;
  margin-top: auto;
  display: flex;
  justify-content: center;
}

/* ✅ Bouton +Panier - 90% largeur */
:deep(.btn-add) {
  width: 90%; /* ✅ 90% de la largeur de la carte */
  background: var(--accent);
  color: #fff;
  padding: 8px 12px;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 600;
  border: none;
  cursor: pointer;
  transition: all 0.2s ease;
  text-align: center;
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  letter-spacing: 0.02em;
  white-space: nowrap;
}

:deep(.btn-add:hover) {
  background: var(--accent-hover);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(59,130,246,0.2);
}

:deep(.btn-add:active) {
  transform: translateY(0);
}

/* ✅ Cache le bouton panier rapide */
:deep(.btn-cart-quick) {
  display: none;
}

/* ============================================
   EMPTY STATE
   ============================================ */
.empty { 
  text-align: center; 
  padding: 80px 24px; 
  grid-column: 1 / -1;
}

.empty__icon { font-size: 56px; display: block; margin-bottom: 16px; }
.empty__title { font-size: 20px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px; }
.empty__desc { color: var(--text-muted); margin-bottom: 24px; font-size: 14px; }
.empty__btn {
  padding: 12px 24px; background: var(--surface); border: 2px solid var(--border);
  border-radius: 12px; font-size: 14px; font-weight: 600; color: var(--text-primary);
  cursor: pointer; transition: all 0.2s ease;
}
.empty__btn:hover { border-color: var(--accent); color: var(--accent); }

/* ============================================
   SKELETON
   ============================================ */
.skeleton {
  aspect-ratio: 3/4;
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--bg-tertiary) 50%, var(--bg-secondary) 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s ease-in-out infinite;
  border-radius: 10px;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ============================================
   TRANSITIONS
   ============================================ */
.product-list-enter-active { transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1); }
.product-list-leave-active { transition: all 0.3s ease; }
.product-list-enter-from { opacity: 0; transform: translateY(16px) scale(0.95); }
.product-list-leave-to { opacity: 0; transform: scale(0.9); }

/* ============================================
   RESPONSIVE FINAL
   ============================================ */
@media (max-width: 899px) {
  .boutique__header {
    position: sticky;
    top: 64px;
    z-index: 30;
    background: var(--bg-primary);
    padding: 12px 0;
    margin-bottom: 16px;
  }
}

@media (max-width: 640px) {
  .products-grid {
    grid-template-columns: repeat(2, 1fr);
    gap: 6px;
  }
  
  :deep(.btn-add) {
    width: 92%;
  }
}

@media (max-width: 380px) {
  .products-grid {
    grid-template-columns: 1fr;
    max-width: 320px;
    margin: 0 auto;
  }
  
  :deep(.btn-add) {
    width: 90%;
  }
}

@media (max-width: 480px) {
  .boutique { padding: 24px 0 60px; }
  .boutique__title { font-size: 24px; }
  .boutique__filter-toggle { padding: 8px 14px; font-size: 13px; }
  .empty { padding: 48px 16px; }
  .empty__icon { font-size: 40px; }
}
</style>