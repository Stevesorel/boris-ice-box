<template>
  <div class="panier-page">
    <div class="panier-page__container">
      
      <!-- Header -->
      <div class="panier-page__header">
        <h1 class="panier-page__title">Mon panier</h1>
        <p v-if="panier.items.length > 0" class="panier-page__count">
          {{ panier.items.length }} article{{ panier.items.length > 1 ? 's' : '' }}
        </p>
      </div>

      <!-- Panier vide -->
      <div v-if="panier.items.length === 0" class="empty-cart">
        <div class="empty-cart__illustration">
          <span class="empty-cart__emoji" aria-hidden="true">🛒</span>
          <div class="empty-cart__circle"></div>
        </div>
        <h2 class="empty-cart__title">Votre panier est vide</h2>
        <p class="empty-cart__desc">Ajoutez des produits pour commencer vos achats.</p>
        <router-link to="/boutique" class="empty-cart__btn">
          <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
            <path d="M3 3H5L6 8M6 8H15L17 14H7L6 8Z"/>
          </svg>
          Voir la boutique
        </router-link>
      </div>

      <!-- Panier rempli -->
      <div v-else class="cart-layout">
        
        <!-- Liste des items -->
        <div class="cart-items">
          <div 
            v-for="item in panier.items" 
            :key="item.id" 
            class="cart-item"
          >
            <!-- Image -->
            <div class="cart-item__img">
              <img 
                v-if="item.image" 
                :src="imgUrl(item.image)" 
                :alt="item.nom" 
              />
              <span v-else class="cart-item__img-placeholder" aria-hidden="true">📦</span>
            </div>

            <!-- Infos -->
            <div class="cart-item__info">
              <h4 class="cart-item__name">{{ item.nom }}</h4>
              <p class="cart-item__price">{{ formatPrice(item.prix) }}</p>
            </div>

            <!-- Quantité -->
            <div class="cart-item__qty">
              <button 
                class="cart-item__qty-btn"
                @click="decrement(item)" 
                aria-label="Diminuer la quantité"
              >
                <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                  <path d="M3 7H11"/>
                </svg>
              </button>
              <span class="cart-item__qty-value">{{ item.quantite }}</span>
              <button 
                class="cart-item__qty-btn"
                @click="panier.setQuantite(item.id, item.quantite + 1)" 
                aria-label="Augmenter la quantité"
              >
                <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                  <path d="M7 3V11M3 7H11"/>
                </svg>
              </button>
            </div>

            <!-- Total ligne -->
            <strong class="cart-item__total">{{ formatPrice(item.prix * item.quantite) }}</strong>

            <!-- Supprimer -->
            <button 
              class="cart-item__remove" 
              @click="panier.retirer(item.id)" 
              title="Retirer du panier"
              aria-label="Retirer du panier"
            >
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M2 4H14M5 4V2H11V4M6 7V11M10 7V11M3 4L4 14H12L13 4"/>
              </svg>
            </button>
          </div>
        </div>

        <!-- Récapitulatif -->
        <aside class="cart-recap">
          <h3 class="cart-recap__title">Récapitulatif</h3>
          
          <div class="cart-recap__line">
            <span>Sous-total</span>
            <strong>{{ formatPrice(panier.sousTotal) }}</strong>
          </div>
          
          <div class="cart-recap__line">
            <span>Livraison</span>
            <span class="cart-recap__muted">Calculée à la commande</span>
          </div>
          
          <div class="cart-recap__line cart-recap__line--total">
            <span>Total estimé</span>
            <strong>{{ formatPrice(panier.sousTotal) }}</strong>
          </div>

          <div class="cart-recap__actions">
            <router-link to="/commande" class="cart-recap__btn cart-recap__btn--primary">
              Commander
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M6 4L11 8L6 12"/>
              </svg>
            </router-link>
            
            <router-link to="/boutique" class="cart-recap__btn cart-recap__btn--outline">
              Continuer les achats
            </router-link>
            
            <button class="cart-recap__clear" @click="confirmVider">
              <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M2 4H12M5 4V2H9V4M3 4L4 12H10L11 4"/>
              </svg>
              Vider le panier
            </button>
          </div>
        </aside>
      </div>
    </div>
  </div>
</template>

<script setup>
import { usePanierStore } from '../stores/panier'
import { imgUrl, formatPrice } from '../services/api'

const panier = usePanierStore()

const decrement = (item) => {
  if (item.quantite <= 1) {
    panier.retirer(item.id)
  } else {
    panier.setQuantite(item.id, item.quantite - 1)
  }
}

const confirmVider = () => {
  if (confirm('Vider tout le panier ?')) {
    panier.vider()
  }
}
</script>

<style scoped>
/* ============================================
   LAYOUT
   ============================================ */
.panier-page {
  padding: 40px 0 80px;
  min-height: 60vh;
  background: var(--bg-primary);
  transition: background 0.3s ease;
}

@media (min-width: 768px) {
  .panier-page { padding: 56px 0 100px; }
}

.panier-page__container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

/* Header */
.panier-page__header {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  margin-bottom: 36px;
  flex-wrap: wrap;
  gap: 8px;
}

.panier-page__title {
  font-size: 28px;
  font-weight: 800;
  letter-spacing: -0.02em;
  color: var(--text-primary);
}

@media (min-width: 768px) {
  .panier-page__title { font-size: 36px; }
}

.panier-page__count {
  color: var(--text-muted);
  font-size: 14px;
}

/* ============================================
   PANIER VIDE
   ============================================ */
.empty-cart {
  text-align: center;
  padding: 80px 20px;
}

.empty-cart__illustration {
  position: relative;
  width: 120px;
  height: 120px;
  margin: 0 auto 24px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.empty-cart__emoji {
  font-size: 56px;
  position: relative;
  z-index: 1;
  animation: float 3s ease-in-out infinite;
}

.empty-cart__circle {
  position: absolute;
  width: 100%;
  height: 100%;
  background: var(--accent-light);
  border-radius: 50%;
  opacity: 0.5;
  animation: pulse 3s ease-in-out infinite;
}

.empty-cart__title {
  font-size: 22px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.empty-cart__desc {
  color: var(--text-muted);
  margin-bottom: 28px;
  font-size: 14px;
}

.empty-cart__btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 14px 28px;
  background: var(--accent);
  color: #fff;
  border-radius: 999px;
  font-weight: 600;
  font-size: 15px;
  text-decoration: none;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(59, 130, 246, 0.3);
}

.empty-cart__btn:hover {
  background: var(--accent-hover);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(59, 130, 246, 0.4);
}

/* ============================================
   LAYOUT PANIER REMPLI
   ============================================ */
.cart-layout {
  display: grid;
  grid-template-columns: 1fr;
  gap: 28px;
  align-items: start;
}

@media (min-width: 900px) {
  .cart-layout {
    grid-template-columns: 1fr 360px;
    gap: 36px;
  }
}

/* ============================================
   ITEMS
   ============================================ */
.cart-items {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.cart-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  transition: all 0.3s ease;
  flex-wrap: wrap;
}

@media (min-width: 600px) {
  .cart-item {
    gap: 16px;
    padding: 16px 20px;
    flex-wrap: nowrap;
  }
}

.cart-item:hover {
  box-shadow: var(--shadow-md);
  border-color: var(--accent);
}

/* Image */
.cart-item__img {
  width: 72px;
  height: 72px;
  border-radius: 12px;
  overflow: hidden;
  background: var(--bg-secondary);
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
}

@media (min-width: 600px) {
  .cart-item__img {
    width: 80px;
    height: 80px;
  }
}

.cart-item__img img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.cart-item__img-placeholder {
  font-size: 28px;
}

/* Infos */
.cart-item__info {
  flex: 1;
  min-width: 120px;
}

.cart-item__name {
  font-size: 15px;
  font-weight: 600;
  color: var(--text-primary);
  margin-bottom: 4px;
  line-height: 1.3;
}

.cart-item__price {
  font-size: 13px;
  color: var(--text-muted);
}

/* Quantité */
.cart-item__qty {
  display: flex;
  align-items: center;
  border: 2px solid var(--border);
  border-radius: 999px;
  overflow: hidden;
  flex-shrink: 0;
}

.cart-item__qty-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 34px;
  height: 34px;
  background: var(--bg-secondary);
  border: none;
  color: var(--text-primary);
  cursor: pointer;
  transition: all 0.2s ease;
}

.cart-item__qty-btn:hover {
  background: var(--border);
  color: var(--accent);
}

.cart-item__qty-value {
  min-width: 40px;
  text-align: center;
  font-weight: 700;
  font-size: 14px;
  color: var(--text-primary);
}

/* Total */
.cart-item__total {
  font-size: 16px;
  font-weight: 700;
  color: var(--text-primary);
  min-width: 100px;
  text-align: right;
  flex-shrink: 0;
}

/* Remove */
.cart-item__remove {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  background: none;
  border: 1px solid transparent;
  border-radius: 10px;
  color: var(--text-muted);
  cursor: pointer;
  transition: all 0.2s ease;
  flex-shrink: 0;
}

.cart-item__remove:hover {
  color: #dc2626;
  background: #fef2f2;
  border-color: #fecaca;
}

/* ============================================
   RÉCAPITULATIF
   ============================================ */
.cart-recap {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 28px;
  position: sticky;
  top: calc(64px + 24px);
}

.cart-recap__title {
  font-size: 18px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 20px;
  padding-bottom: 16px;
  border-bottom: 1px solid var(--border);
}

.cart-recap__line {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 0;
  font-size: 14px;
  color: var(--text-secondary);
}

.cart-recap__line strong {
  color: var(--text-primary);
  font-weight: 600;
}

.cart-recap__line:not(:last-of-type) {
  border-bottom: 1px solid var(--border);
}

.cart-recap__muted {
  color: var(--text-muted);
  font-size: 13px;
  font-style: italic;
}

.cart-recap__line--total {
  padding: 18px 0;
  font-size: 16px;
  font-weight: 600;
  color: var(--text-primary);
}

.cart-recap__line--total strong {
  font-size: 22px;
  color: var(--accent);
}

/* Actions */
.cart-recap__actions {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid var(--border);
}

.cart-recap__btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  width: 100%;
  padding: 14px 20px;
  border-radius: 12px;
  font-weight: 600;
  font-size: 15px;
  text-decoration: none;
  transition: all 0.3s ease;
}

.cart-recap__btn--primary {
  background: var(--accent);
  color: #fff;
  box-shadow: 0 4px 12px rgba(59, 130, 246, 0.3);
}

.cart-recap__btn--primary:hover {
  background: var(--accent-hover);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(59, 130, 246, 0.4);
}

.cart-recap__btn--outline {
  background: var(--surface);
  color: var(--text-primary);
  border: 2px solid var(--border);
}

.cart-recap__btn--outline:hover {
  border-color: var(--accent);
  color: var(--accent);
  transform: translateY(-2px);
}

.cart-recap__clear {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  width: 100%;
  padding: 10px;
  background: none;
  border: 1px solid transparent;
  border-radius: 12px;
  color: var(--text-muted);
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
}

.cart-recap__clear:hover {
  color: #dc2626;
  background: #fef2f2;
  border-color: #fecaca;
}

/* ============================================
   ANIMATIONS
   ============================================ */
@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-8px); }
}

@keyframes pulse {
  0%, 100% { transform: scale(1); opacity: 0.5; }
  50% { transform: scale(1.1); opacity: 0.3; }
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 599px) {
  .cart-item {
    padding: 12px;
    gap: 10px;
  }

  .cart-item__img {
    width: 60px;
    height: 60px;
  }

  .cart-item__name {
    font-size: 13px;
  }

  .cart-item__qty {
    order: 1;
  }

  .cart-item__total {
    order: 2;
    min-width: auto;
    margin-left: auto;
  }

  .cart-item__remove {
    order: 3;
  }

  .cart-item__info {
    flex: 1 1 60%;
  }

  .cart-recap {
    position: static;
  }
}

@media (max-width: 380px) {
  .cart-item__qty-btn {
    width: 28px;
    height: 28px;
  }

  .cart-item__qty-value {
    min-width: 32px;
    font-size: 12px;
  }

  .cart-item__total {
    font-size: 14px;
  }
}
</style>