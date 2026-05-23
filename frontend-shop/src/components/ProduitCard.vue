<template>
  <div class="prod-card" @click="goDetail">
    <!-- Image -->
    <div class="prod-card__img-wrap">
      <img
        v-if="produit.image_principale"
        :src="imgUrl(produit.image_principale)"
        :alt="produit.nom"
        class="prod-card__img"
      />
      <div v-else class="prod-card__img-empty">
        <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
          <rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="M21 15l-5-5L5 21"/>
        </svg>
      </div>

      <!-- Badge catégorie -->
      <span v-if="produit.Categorie" class="prod-card__badge">
        {{ produit.Categorie.nom }}
      </span>

      <!-- Quick cart -->
      <button class="prod-card__quick" @click.stop="addToCart" :title="'Ajouter ' + produit.nom + ' au panier'">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <path d="M12 5v14M5 12h14"/>
        </svg>
      </button>
    </div>

    <!-- Infos -->
    <div class="prod-card__body">
      <span v-if="produit.Categorie" class="prod-card__cat">{{ produit.Categorie.nom }}</span>
      <h3 class="prod-card__name">{{ produit.nom }}</h3>
      <span v-if="produit.marque" class="prod-card__brand">{{ produit.marque }}</span>

      <div class="prod-card__footer">
        <strong class="prod-card__price">{{ formatPrice(produit.prix_base) }}</strong>
        <button class="prod-card__btn" @click.stop="addToCart">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round">
            <path d="M12 5v14M5 12h14"/>
          </svg>
          Panier
        </button>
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
/* ============================================
   CARD
   ============================================ */
.prod-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  overflow: hidden;
  cursor: pointer;
  transition: all 0.35s cubic-bezier(0.4, 0, 0.2, 1);
  display: flex;
  flex-direction: column;
}

.prod-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.12);
  border-color: var(--accent);
}

:global(.dark) .prod-card:hover {
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.5);
}

/* ============================================
   IMAGE
   ============================================ */
.prod-card__img-wrap {
  position: relative;
  aspect-ratio: 1/1;
  overflow: hidden;
  background: var(--bg-secondary);
}

.prod-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.prod-card:hover .prod-card__img {
  transform: scale(1.08);
}

.prod-card__img-empty {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--text-muted);
}

/* Badge */
.prod-card__badge {
  position: absolute;
  top: 10px;
  left: 10px;
  background: var(--accent);
  color: #fff;
  padding: 4px 10px;
  border-radius: 999px;
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  z-index: 1;
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.15);
}

/* Quick cart */
.prod-card__quick {
  position: absolute;
  bottom: 10px;
  right: 10px;
  width: 38px;
  height: 38px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--text-primary);
  cursor: pointer;
  opacity: 0;
  transform: translateY(8px) scale(0.9);
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  z-index: 2;
}

.prod-card:hover .prod-card__quick {
  opacity: 1;
  transform: translateY(0) scale(1);
}

.prod-card__quick:hover {
  background: var(--accent);
  border-color: var(--accent);
  color: #fff;
  transform: translateY(-2px) scale(1.1) !important;
  box-shadow: 0 6px 16px rgba(59, 130, 246, 0.4);
}

/* ============================================
   BODY
   ============================================ */
.prod-card__body {
  padding: 12px 14px 14px;
  display: flex;
  flex-direction: column;
  flex: 1;
}

@media (min-width: 500px) {
  .prod-card__body {
    padding: 14px 16px 16px;
  }
}

.prod-card__cat {
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--accent);
  margin-bottom: 3px;
}

.prod-card__name {
  font-size: 14px;
  font-weight: 600;
  line-height: 1.3;
  color: var(--text-primary);
  margin-bottom: 2px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

@media (min-width: 500px) {
  .prod-card__name {
    font-size: 15px;
  }
}

.prod-card__brand {
  font-size: 11px;
  color: var(--text-muted);
  margin-bottom: 10px;
}

@media (min-width: 500px) {
  .prod-card__brand {
    font-size: 12px;
    margin-bottom: 12px;
  }
}

/* ============================================
   FOOTER
   ============================================ */
.prod-card__footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: auto;
  gap: 8px;
}

.prod-card__price {
  font-size: 16px;
  font-weight: 700;
  color: var(--text-primary);
}

@media (min-width: 500px) {
  .prod-card__price {
    font-size: 18px;
  }
}

/* Bouton +Panier arrondi */
.prod-card__btn {
  display: flex;
  align-items: center;
  gap: 5px;
  background: var(--accent);
  color: #fff;
  padding: 8px 14px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 600;
  border: none;
  cursor: pointer;
  transition: all 0.25s ease;
  white-space: nowrap;
}

@media (min-width: 500px) {
  .prod-card__btn {
    padding: 9px 16px;
    font-size: 13px;
  }
}

.prod-card__btn:hover {
  background: var(--accent-hover);
  transform: scale(1.05);
  box-shadow: 0 4px 14px rgba(59, 130, 246, 0.35);
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 380px) {
  .prod-card {
    border-radius: 12px;
  }

  .prod-card__body {
    padding: 8px 10px 10px;
  }

  .prod-card__name {
    font-size: 12px;
  }

  .prod-card__price {
    font-size: 14px;
  }

  .prod-card__btn {
    padding: 6px 10px;
    font-size: 11px;
    gap: 3px;
  }

  .prod-card__btn svg {
    width: 12px;
    height: 12px;
  }

  .prod-card__quick {
    width: 32px;
    height: 32px;
    bottom: 6px;
    right: 6px;
  }

  .prod-card__badge {
    top: 6px;
    left: 6px;
    font-size: 9px;
    padding: 3px 7px;
  }

  .prod-card__cat {
    font-size: 9px;
  }

  .prod-card__brand {
    font-size: 10px;
    margin-bottom: 6px;
  }
}

@media (min-width: 381px) and (max-width: 499px) {
  .prod-card__body {
    padding: 10px 12px 12px;
  }

  .prod-card__name {
    font-size: 13px;
  }

  .prod-card__price {
    font-size: 15px;
  }

  .prod-card__btn {
    padding: 7px 12px;
    font-size: 11px;
  }
}
</style>