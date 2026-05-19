<template>
  <div class="prod-card" @click="goDetail">
    <div class="prod-img-wrap">
      <img v-if="produit.image_principale" :src="imgUrl(produit.image_principale)" :alt="produit.nom" class="prod-img" />
      <div v-else class="prod-img-placeholder">📷</div>
      <button class="btn-cart-quick" @click.stop="addToCart" title="Ajouter au panier">
        🛒
      </button>
    </div>
    <div class="prod-info">
      <span v-if="produit.Categorie" class="prod-cat">{{ produit.Categorie.nom }}</span>
      <h3 class="prod-nom">{{ produit.nom }}</h3>
      <span v-if="produit.marque" class="prod-marque">{{ produit.marque }}</span>
      <div class="prod-footer">
        <strong class="prod-prix">{{ formatPrice(produit.prix_base) }}</strong>
        <button class="btn-add" @click.stop="addToCart">+ Panier</button>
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
.prod-card {
  background: white; border-radius: var(--radius-md);
  border: 1px solid var(--border); overflow: hidden;
  cursor: pointer; transition: all 0.22s ease;
}
.prod-card:hover { transform: translateY(-4px); box-shadow: var(--shadow-md); border-color: transparent; }
.prod-img-wrap { position: relative; aspect-ratio: 1/1; overflow: hidden; background: var(--bg-alt); }
.prod-img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.35s ease; }
.prod-card:hover .prod-img { transform: scale(1.06); }
.prod-img-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 48px; color: var(--text-light); }
.btn-cart-quick {
  position: absolute; bottom: 10px; right: 10px;
  background: white; border: 1px solid var(--border);
  border-radius: var(--radius-full); padding: 8px 12px; font-size: 15px;
  box-shadow: var(--shadow-sm);
  opacity: 0; transform: translateY(6px); transition: all 0.2s;
}
.prod-card:hover .btn-cart-quick { opacity: 1; transform: translateY(0); }
.btn-cart-quick:hover { background: var(--accent); border-color: var(--accent); }
.prod-info { padding: 14px 16px 16px; }
.prod-cat { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.07em; color: var(--accent); }
.prod-nom { font-family: var(--font-head); font-size: 15px; font-weight: 600; line-height: 1.3; margin: 5px 0 4px; }
.prod-marque { font-size: 12px; color: var(--text-light); }
.prod-footer { display: flex; align-items: center; justify-content: space-between; margin-top: 12px; }
.prod-prix { font-family: var(--font-head); font-size: 16px; font-weight: 700; color: var(--text); }
.btn-add {
  background: var(--primary); color: white;
  padding: 7px 14px; border-radius: var(--radius-full);
  font-size: 12px; font-weight: 600; font-family: var(--font-head);
  transition: all 0.2s;
}
.btn-add:hover { background: var(--accent); }
</style>
