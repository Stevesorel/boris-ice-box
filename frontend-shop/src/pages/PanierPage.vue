<template>
  <div class="panier-page">
    <div class="panier-page__container">
      
      <!-- Header -->
      <div class="panier-page__header">
        <h1 class="panier-page__title">{{ $t('cart.title') }}</h1>
        <p v-if="panier.items.length > 0" class="panier-page__count">
          {{ panier.items.length }} {{ $t('cart.item', panier.items.length) }}
        </p>
      </div>

      <!-- Panier vide -->
      <div v-if="panier.items.length === 0" class="empty-cart">
        <div class="empty-cart__illustration">
          <span class="empty-cart__emoji" aria-hidden="true">🛒</span>
          <div class="empty-cart__circle"></div>
        </div>
        <h2 class="empty-cart__title">{{ $t('cart.empty') }}</h2>
        <p class="empty-cart__desc">{{ $t('cart.emptyDesc') }}</p>
        <router-link to="/boutique" class="empty-cart__btn">
          <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
            <path d="M3 3H5L6 8M6 8H15L17 14H7L6 8Z"/>
          </svg>
          {{ $t('cart.emptyCta') }}
        </router-link>
      </div>

      <!-- Panier rempli -->
      <div v-else class="cart-layout">
        
        <div class="cart-items">
          <div 
            v-for="item in panier.items" 
            :key="item.id" 
            class="cart-item"
          >
            <div class="cart-item__img">
              <img v-if="item.image" :src="imgUrl(item.image)" :alt="item.nom" />
              <span v-else class="cart-item__img-placeholder" aria-hidden="true">📦</span>
            </div>

            <div class="cart-item__info">
              <h4 class="cart-item__name">{{ item.nom }}</h4>
              <p class="cart-item__price">{{ formatPrice(item.prix) }}</p>
            </div>

            <div class="cart-item__qty">
              <button class="cart-item__qty-btn" @click="decrement(item)" :aria-label="$t('cart.decrease')">
                <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 7H11"/></svg>
              </button>
              <span class="cart-item__qty-value">{{ item.quantite }}</span>
              <button class="cart-item__qty-btn" @click="panier.setQuantite(item.id, item.quantite + 1)" :aria-label="$t('cart.increase')">
                <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M7 3V11M3 7H11"/></svg>
              </button>
            </div>

            <strong class="cart-item__total">{{ formatPrice(item.prix * item.quantite) }}</strong>

            <button class="cart-item__remove" @click="panier.retirer(item.id)" :title="$t('cart.remove')" :aria-label="$t('cart.remove')">
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 4H14M5 4V2H11V4M6 7V11M10 7V11M3 4L4 14H12L13 4"/></svg>
            </button>
          </div>
        </div>

        <aside class="cart-recap">
          <h3 class="cart-recap__title">{{ $t('cart.summary') }}</h3>
          
          <div class="cart-recap__line"><span>{{ $t('cart.subtotal') }}</span><strong>{{ formatPrice(panier.sousTotal) }}</strong></div>
          <div class="cart-recap__line"><span>{{ $t('cart.delivery') }}</span><span class="cart-recap__muted">{{ $t('cart.deliveryCalc') }}</span></div>
          <div class="cart-recap__line cart-recap__line--total"><span>{{ $t('cart.total') }}</span><strong>{{ formatPrice(panier.sousTotal) }}</strong></div>

          <div class="cart-recap__actions">
            <router-link to="/commande" class="cart-recap__btn cart-recap__btn--primary">
              {{ $t('cart.order') }}
              <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 4L11 8L6 12"/></svg>
            </router-link>
            
            <!-- Bouton WhatsApp -->
            <button class="cart-recap__btn cart-recap__btn--whatsapp" @click="showWaForm = true">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
              Commander par WhatsApp
            </button>
            
            <router-link to="/boutique" class="cart-recap__btn cart-recap__btn--outline">{{ $t('cart.continue') }}</router-link>
            
            <button class="cart-recap__clear" @click="confirmVider">
              <svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 4H12M5 4V2H9V4M3 4L4 12H10L11 4"/></svg>
              {{ $t('cart.clear') }}
            </button>
          </div>
        </aside>
      </div>

      <!-- Modal WhatsApp -->
      <Transition name="modal">
        <div v-if="showWaForm" class="modal-overlay" @click.self="showWaForm = false">
          <div class="modal-wa">
            <h3>📱 Commander par WhatsApp</h3>
            <p>Remplissez vos infos pour qu'on vous recontacte rapidement.</p>
            
            <div class="field">
              <label>Votre nom <span class="required">*</span></label>
              <input v-model="waForm.nom" placeholder="Ex: Jean Dupont" />
            </div>
            
            <div class="field">
              <label>Votre téléphone <span class="required">*</span></label>
              <input v-model="waForm.telephone" placeholder="Ex: 6XX XXX XXX" type="tel" />
            </div>
            
            <div class="modal-wa__actions">
              <button class="btn-secondary" @click="showWaForm = false">Annuler</button>
              <button class="cart-recap__btn cart-recap__btn--whatsapp" @click="commanderWhatsapp" :disabled="!waForm.nom || !waForm.telephone">
                📱 Envoyer sur WhatsApp
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { usePanierStore } from '../stores/panier'
import { imgUrl, formatPrice } from '../services/api'
import api from '../services/api'

const panier = usePanierStore()
const showWaForm = ref(false)
const waForm = ref({ nom: '', telephone: '' })

const decrement = (item) => {
  if (item.quantite <= 1) { panier.retirer(item.id) }
  else { panier.setQuantite(item.id, item.quantite - 1) }
}

const whatsappLink = computed(() => {
  const phone = '237656771727'
  let message = '🛒 *NOUVELLE COMMANDE* - Boris IceBox\n\n'
  message += `👤 *Client :* ${waForm.value.nom || ''}\n`
  message += `📞 *Téléphone :* ${waForm.value.telephone || ''}\n\n`
  message += '📦 *Produits :*\n'
  
  panier.items.forEach((item, index) => {
    message += `\n${index + 1}. *${item.nom}*\n`
    message += `   💰 Prix unitaire : ${formatPrice(item.prix)}\n`
    message += `   📦 Quantité : ${item.quantite}\n`
    message += `   💵 Total : ${formatPrice(item.prix * item.quantite)}\n`
    if (item.personnalisation) message += `   🎨 Personnalisation : ${item.personnalisation}\n`
  })
  
  message += '\n──────────────────\n'
  message += `\n💵 *TOTAL : ${formatPrice(panier.sousTotal)}*\n`
  message += `📦 *Articles : ${panier.count}*\n\n`
  message += 'Merci de confirmer ma commande ! 🙏'
  
  return `https://wa.me/${phone}?text=${encodeURIComponent(message)}`
})

const commanderWhatsapp = async () => {
  if (!waForm.value.nom || !waForm.value.telephone) return
  
  try {
    await api.post('/whatsapp-commandes', {
      nom_client: waForm.value.nom,
      telephone: waForm.value.telephone,
      produits: panier.items.map(i => ({
        nom: i.nom, prix: i.prix, quantite: i.quantite,
        total: i.prix * i.quantite, personnalisation: i.personnalisation || null
      })),
      total: panier.sousTotal,
      lien_whatsapp: whatsappLink.value?.substring(0, 500)
    })
  } catch (e) { console.error('Erreur enregistrement WhatsApp:', e) }
  
  window.open(whatsappLink.value, '_blank')
  showWaForm.value = false
  waForm.value = { nom: '', telephone: '' }
}

const confirmVider = () => {
  if (confirm('Vider tout le panier ?')) { panier.vider() }
}
</script>

<style scoped>
/* WhatsApp */
.cart-recap__btn--whatsapp { background: #25D366; color: #fff; border: none; box-shadow: 0 4px 12px rgba(37,211,102,0.3); }
.cart-recap__btn--whatsapp:hover { background: #20bd5a; color: #fff; transform: translateY(-2px); box-shadow: 0 6px 20px rgba(37,211,102,0.4); }

/* Modal */
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 200; padding: 16px; }
.modal-wa { background: #fff; border-radius: 20px; padding: 28px; width: 100%; max-width: 420px; }
.modal-wa h3 { font-size: 18px; font-weight: 700; margin-bottom: 6px; }
.modal-wa p { color: #64748b; margin-bottom: 20px; font-size: 14px; }
.field { margin-bottom: 14px; }
.field label { display: block; font-size: 13px; font-weight: 600; margin-bottom: 5px; }
.field input { width: 100%; padding: 10px 14px; border: 2px solid #e2e8f0; border-radius: 10px; font-size: 14px; }
.field input:focus { border-color: #3b82f6; outline: none; }
.required { color: #dc2626; }
.modal-wa__actions { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; flex-wrap: wrap; }
.btn-secondary { background: #f1f5f9; color: #475569; padding: 10px 20px; border: none; border-radius: 10px; font-weight: 600; cursor: pointer; }
.modal-enter-active { transition: all 0.3s ease; }
.modal-leave-active { transition: all 0.2s ease; }
.modal-enter-from, .modal-leave-to { opacity: 0; }
.modal-enter-from .modal-wa { transform: scale(0.95); }

/* Layout */
.panier-page { padding: 40px 0 80px; min-height: 60vh; background: var(--bg-primary); transition: background 0.3s ease; }
@media (min-width: 768px) { .panier-page { padding: 56px 0 100px; } }
.panier-page__container { max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.panier-page__header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 36px; flex-wrap: wrap; gap: 8px; }
.panier-page__title { font-size: 28px; font-weight: 800; letter-spacing: -0.02em; color: var(--text-primary); }
@media (min-width: 768px) { .panier-page__title { font-size: 36px; } }
.panier-page__count { color: var(--text-muted); font-size: 14px; }

.empty-cart { text-align: center; padding: 80px 20px; }
.empty-cart__illustration { position: relative; width: 120px; height: 120px; margin: 0 auto 24px; display: flex; align-items: center; justify-content: center; }
.empty-cart__emoji { font-size: 56px; position: relative; z-index: 1; animation: float 3s ease-in-out infinite; }
.empty-cart__circle { position: absolute; width: 100%; height: 100%; background: var(--accent-light); border-radius: 50%; opacity: 0.5; animation: pulse 3s ease-in-out infinite; }
.empty-cart__title { font-size: 22px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px; }
.empty-cart__desc { color: var(--text-muted); margin-bottom: 28px; font-size: 14px; }
.empty-cart__btn { display: inline-flex; align-items: center; gap: 8px; padding: 14px 28px; background: var(--accent); color: #fff; border-radius: 999px; font-weight: 600; font-size: 15px; text-decoration: none; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(59,130,246,0.3); }
.empty-cart__btn:hover { background: var(--accent-hover); transform: translateY(-2px); box-shadow: 0 6px 20px rgba(59,130,246,0.4); }

.cart-layout { display: grid; grid-template-columns: 1fr; gap: 28px; align-items: start; }
@media (min-width: 900px) { .cart-layout { grid-template-columns: 1fr 360px; gap: 36px; } }
.cart-items { display: flex; flex-direction: column; gap: 12px; }
.cart-item { display: flex; align-items: center; gap: 12px; padding: 16px; background: var(--surface); border: 1px solid var(--border); border-radius: 16px; transition: all 0.3s ease; flex-wrap: wrap; }
@media (min-width: 600px) { .cart-item { gap: 16px; padding: 16px 20px; flex-wrap: nowrap; } }
.cart-item:hover { box-shadow: var(--shadow-md); border-color: var(--accent); }
.cart-item__img { width: 72px; height: 72px; border-radius: 12px; overflow: hidden; background: var(--bg-secondary); flex-shrink: 0; display: flex; align-items: center; justify-content: center; }
@media (min-width: 600px) { .cart-item__img { width: 80px; height: 80px; } }
.cart-item__img img { width: 100%; height: 100%; object-fit: cover; }
.cart-item__img-placeholder { font-size: 28px; }
.cart-item__info { flex: 1; min-width: 120px; }
.cart-item__name { font-size: 15px; font-weight: 600; color: var(--text-primary); margin-bottom: 4px; line-height: 1.3; }
.cart-item__price { font-size: 13px; color: var(--text-muted); }
.cart-item__qty { display: flex; align-items: center; border: 2px solid var(--border); border-radius: 999px; overflow: hidden; flex-shrink: 0; }
.cart-item__qty-btn { display: flex; align-items: center; justify-content: center; width: 34px; height: 34px; background: var(--bg-secondary); border: none; color: var(--text-primary); cursor: pointer; transition: all 0.2s ease; }
.cart-item__qty-btn:hover { background: var(--border); color: var(--accent); }
.cart-item__qty-value { min-width: 40px; text-align: center; font-weight: 700; font-size: 14px; color: var(--text-primary); }
.cart-item__total { font-size: 16px; font-weight: 700; color: var(--text-primary); min-width: 100px; text-align: right; flex-shrink: 0; }
.cart-item__remove { display: flex; align-items: center; justify-content: center; width: 36px; height: 36px; background: none; border: 1px solid transparent; border-radius: 10px; color: var(--text-muted); cursor: pointer; transition: all 0.2s ease; flex-shrink: 0; }
.cart-item__remove:hover { color: #dc2626; background: #fef2f2; border-color: #fecaca; }

.cart-recap { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 28px; position: sticky; top: calc(64px + 24px); }
.cart-recap__title { font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--border); }
.cart-recap__line { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; font-size: 14px; color: var(--text-secondary); }
.cart-recap__line strong { color: var(--text-primary); font-weight: 600; }
.cart-recap__line:not(:last-of-type) { border-bottom: 1px solid var(--border); }
.cart-recap__muted { color: var(--text-muted); font-size: 13px; font-style: italic; }
.cart-recap__line--total { padding: 18px 0; font-size: 16px; font-weight: 600; color: var(--text-primary); }
.cart-recap__line--total strong { font-size: 22px; color: var(--accent); }
.cart-recap__actions { display: flex; flex-direction: column; gap: 10px; margin-top: 20px; padding-top: 20px; border-top: 1px solid var(--border); }
.cart-recap__btn { display: flex; align-items: center; justify-content: center; gap: 8px; width: 100%; padding: 14px 20px; border-radius: 12px; font-weight: 600; font-size: 15px; text-decoration: none; transition: all 0.3s ease; }
.cart-recap__btn--primary { background: var(--accent); color: #fff; box-shadow: 0 4px 12px rgba(59,130,246,0.3); }
.cart-recap__btn--primary:hover { background: var(--accent-hover); transform: translateY(-2px); box-shadow: 0 6px 20px rgba(59,130,246,0.4); }
.cart-recap__btn--outline { background: var(--surface); color: var(--text-primary); border: 2px solid var(--border); }
.cart-recap__btn--outline:hover { border-color: var(--accent); color: var(--accent); transform: translateY(-2px); }
.cart-recap__clear { display: flex; align-items: center; justify-content: center; gap: 6px; width: 100%; padding: 10px; background: none; border: 1px solid transparent; border-radius: 12px; color: var(--text-muted); font-size: 13px; font-weight: 500; cursor: pointer; transition: all 0.2s ease; }
.cart-recap__clear:hover { color: #dc2626; background: #fef2f2; border-color: #fecaca; }

@keyframes float { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-8px)} }
@keyframes pulse { 0%,100%{transform:scale(1);opacity:0.5} 50%{transform:scale(1.1);opacity:0.3} }

@media (max-width: 599px) {
  .cart-item { padding: 12px; gap: 10px; }
  .cart-item__img { width: 60px; height: 60px; }
  .cart-item__name { font-size: 13px; }
  .cart-item__qty { order: 1; }
  .cart-item__total { order: 2; min-width: auto; margin-left: auto; }
  .cart-item__remove { order: 3; }
  .cart-item__info { flex: 1 1 60%; }
  .cart-recap { position: static; }
}
@media (max-width: 380px) {
  .cart-item__qty-btn { width: 28px; height: 28px; }
  .cart-item__qty-value { min-width: 32px; font-size: 12px; }
  .cart-item__total { font-size: 14px; }
}
</style>