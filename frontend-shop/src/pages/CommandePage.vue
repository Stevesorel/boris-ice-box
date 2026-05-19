<template>
  <div class="commande-page">
    <div class="commande-page__container">
      
      <!-- Header -->
      <div class="commande-page__header">
        <h1 class="commande-page__title">Finaliser ma commande</h1>
        <div class="commande-page__steps">
          <span class="commande-page__step commande-page__step--active">1. Informations</span>
          <span class="commande-page__step-separator">→</span>
          <span class="commande-page__step">2. Paiement</span>
          <span class="commande-page__step-separator">→</span>
          <span class="commande-page__step">3. Confirmation</span>
        </div>
      </div>

      <div class="commande-layout">
        
        <!-- Formulaire -->
        <div class="commande-form">

          <!-- Section : Informations -->
          <div class="form-section">
            <div class="form-section__header">
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <circle cx="10" cy="8" r="4"/><path d="M3 18C3 14 6 12 10 12C14 12 17 14 17 18"/>
              </svg>
              <h3>Vos informations</h3>
            </div>

            <div class="form-row">
              <div class="field" :class="{ 'field--error': erreurs.nom_client }">
                <label>Nom complet <span class="field__required">*</span></label>
                <input 
                  v-model="form.nom_client" 
                  placeholder="Ex: Jean Dupont" 
                  class="field__input"
                />
                <span v-if="erreurs.nom_client" class="field__error">{{ erreurs.nom_client }}</span>
              </div>

              <div class="field" :class="{ 'field--error': erreurs.telephone }">
                <label>Téléphone <span class="field__required">*</span></label>
                <input 
                  v-model="form.telephone" 
                  placeholder="Ex: 6XX XXX XXX" 
                  type="tel" 
                  class="field__input"
                />
                <span v-if="erreurs.telephone" class="field__error">{{ erreurs.telephone }}</span>
              </div>
            </div>

            <div class="field" :class="{ 'field--error': erreurs.adresse }">
              <label>Adresse de livraison <span class="field__required">*</span></label>
              <textarea 
                v-model="form.adresse" 
                placeholder="Quartier, rue, point de repère…" 
                rows="3" 
                class="field__input"
              ></textarea>
              <span v-if="erreurs.adresse" class="field__error">{{ erreurs.adresse }}</span>
            </div>

            <div class="form-row">
              <div class="field" :class="{ 'field--error': erreurs.zone_id }">
                <label>Zone de livraison <span class="field__required">*</span></label>
                <select v-model="form.zone_id" class="field__input field__select">
                  <option value="">— Sélectionner une zone —</option>
                  <option v-for="z in zones" :key="z.id" :value="z.id">
                    {{ z.nom }} — {{ formatPrice(z.frais) }}
                  </option>
                </select>
                <span v-if="erreurs.zone_id" class="field__error">{{ erreurs.zone_id }}</span>
              </div>

              <div class="field">
                <label>Note pour le livreur</label>
                <textarea 
                  v-model="form.note" 
                  placeholder="Instructions spéciales…" 
                  rows="2" 
                  class="field__input"
                ></textarea>
              </div>
            </div>
          </div>

          <!-- Section : Paiement -->
          <div class="form-section">
            <div class="form-section__header">
              <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <rect x="2" y="4" width="16" height="12" rx="2"/><path d="M2 8H18"/>
              </svg>
              <h3>Mode de paiement</h3>
            </div>

            <div class="payment-options">
              <label 
                class="payment-option" 
                :class="{ 'payment-option--selected': form.paiement === 'livraison' }"
              >
                <input type="radio" v-model="form.paiement" value="livraison" />
                <span class="payment-option__icon" aria-hidden="true">💵</span>
                <div class="payment-option__info">
                  <strong>Paiement à la livraison</strong>
                  <p>Payez en espèces à la réception</p>
                </div>
                <span class="payment-option__check">
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M3 8L6 11L13 5"/></svg>
                </span>
              </label>

              <label 
                class="payment-option" 
                :class="{ 'payment-option--selected': form.paiement === 'mobile_money' }"
              >
                <input type="radio" v-model="form.paiement" value="mobile_money" />
                <span class="payment-option__icon" aria-hidden="true">📱</span>
                <div class="payment-option__info">
                  <strong>Mobile Money</strong>
                  <p>MTN MoMo / Orange Money</p>
                </div>
                <span class="payment-option__check">
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M3 8L6 11L13 5"/></svg>
                </span>
              </label>
            </div>
          </div>

          <!-- Bouton submit -->
          <button 
            class="submit-btn" 
            @click="passer" 
            :disabled="loading"
          >
            <template v-if="loading">
              <span class="submit-btn__spinner"></span>
              Envoi en cours…
            </template>
            <template v-else>
              <svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M3 10L6 13L15 5"/>
              </svg>
              Passer la commande
            </template>
          </button>
        </div>

        <!-- Récapitulatif -->
        <aside class="commande-recap">
          <h3 class="commande-recap__title">Ma commande</h3>
          
          <div class="commande-recap__items">
            <div v-for="item in panier.items" :key="item.id" class="recap-item">
              <span class="recap-item__qty">{{ item.quantite }}×</span>
              <span class="recap-item__name">{{ item.nom }}</span>
              <strong class="recap-item__price">{{ formatPrice(item.prix * item.quantite) }}</strong>
            </div>
          </div>

          <div class="commande-recap__line">
            <span>Sous-total</span>
            <strong>{{ formatPrice(panier.sousTotal) }}</strong>
          </div>
          
          <div class="commande-recap__line">
            <span>Livraison</span>
            <strong v-if="fraisLivraison !== null" class="commande-recap__livraison">
              {{ formatPrice(fraisLivraison) }}
            </strong>
            <span v-else class="commande-recap__muted">—</span>
          </div>
          
          <div class="commande-recap__total">
            <span>Total</span>
            <strong>{{ formatPrice(panier.sousTotal + (fraisLivraison || 0)) }}</strong>
          </div>
        </aside>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import api, { formatPrice } from '../services/api'
import { usePanierStore } from '../stores/panier'
import { useToastStore } from '../stores/toast'

const panier  = usePanierStore()
const router  = useRouter()
const toast   = useToastStore()
const zones   = ref([])
const loading = ref(false)

const form = ref({
  nom_client: '',
  telephone:  '',
  adresse:    '',
  zone_id:    '',
  note:       '',
  paiement:   'livraison'
})

const erreurs = ref({
  nom_client: '',
  telephone:  '',
  adresse:    '',
  zone_id:    ''
})

const fraisLivraison = computed(() => {
  if (!form.value.zone_id) return null
  const z = zones.value.find(z => z.id === Number(form.value.zone_id))
  return z ? Number(z.frais) : null
})

onMounted(async () => {
  if (!panier.items.length) {
    router.push('/panier')
    return
  }
  try {
    const { data } = await api.get('/zones')
    zones.value = data.filter(z => z.actif)
  } catch {
    toast.error('Impossible de charger les zones de livraison.')
  }
})

const valider = () => {
  erreurs.value = { nom_client: '', telephone: '', adresse: '', zone_id: '' }
  let ok = true

  if (!form.value.nom_client?.trim()) {
    erreurs.value.nom_client = 'Le nom est requis.'
    ok = false
  } else if (form.value.nom_client.trim().length < 3) {
    erreurs.value.nom_client = 'Minimum 3 caractères.'
    ok = false
  }

  if (!form.value.telephone?.trim()) {
    erreurs.value.telephone = 'Le téléphone est requis.'
    ok = false
  } else if (!/^[0-9\s+]{8,15}$/.test(form.value.telephone)) {
    erreurs.value.telephone = 'Numéro invalide (8 à 15 chiffres).'
    ok = false
  }

  if (!form.value.adresse?.trim()) {
    erreurs.value.adresse = "L'adresse est requise."
    ok = false
  } else if (form.value.adresse.trim().length < 5) {
    erreurs.value.adresse = 'Adresse trop courte.'
    ok = false
  }

  if (!form.value.zone_id) {
    erreurs.value.zone_id = 'Veuillez sélectionner une zone.'
    ok = false
  }

  return ok
}

const passer = async () => {
  if (!valider()) {
    toast.warning('Veuillez corriger les erreurs avant de continuer.')
    return
  }
  loading.value = true
  try {
    const payload = {
      nom_client: form.value.nom_client,
      telephone:  form.value.telephone,
      adresse:    form.value.adresse,
      zone_id:    Number(form.value.zone_id),
      note:       form.value.note,
      paiement:   form.value.paiement,
      produits:   panier.items.map(i => ({
        produit_id:    i.id,
        nom_produit:   i.nom,
        prix_unitaire: i.prix,
        quantite:      i.quantite,
        prix_total:    i.prix * i.quantite
      }))
    }
    const { data } = await api.post('/commandes', payload)
    panier.vider()
    toast.success('Commande passée avec succès ! 🎉')
    router.push({ path: '/merci', query: { ref: data.reference } })
  } catch (e) {
    const msg = e.response?.data?.message || 'Erreur lors de la commande. Réessayez.'
    toast.error(msg)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
/* ============================================
   LAYOUT
   ============================================ */
.commande-page {
  padding: 40px 0 80px;
  min-height: 60vh;
  background: var(--bg-primary);
  transition: background 0.3s ease;
}

@media (min-width: 768px) {
  .commande-page { padding: 56px 0 100px; }
}

.commande-page__container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

/* Header */
.commande-page__header {
  margin-bottom: 36px;
}

.commande-page__title {
  font-size: 28px;
  font-weight: 800;
  letter-spacing: -0.02em;
  color: var(--text-primary);
  margin-bottom: 12px;
}

@media (min-width: 768px) {
  .commande-page__title { font-size: 36px; }
}

.commande-page__steps {
  display: none;
  align-items: center;
  gap: 12px;
  font-size: 13px;
  color: var(--text-muted);
}

@media (min-width: 600px) {
  .commande-page__steps { display: flex; }
}

.commande-page__step--active {
  color: var(--accent);
  font-weight: 700;
}

.commande-page__step-separator {
  color: var(--border);
}

/* ============================================
   LAYOUT 2 COLONNES
   ============================================ */
.commande-layout {
  display: grid;
  grid-template-columns: 1fr;
  gap: 28px;
  align-items: start;
}

@media (min-width: 900px) {
  .commande-layout {
    grid-template-columns: 1fr 380px;
    gap: 36px;
  }
}

/* ============================================
   FORMULAIRE
   ============================================ */
.commande-form {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.form-section {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 24px;
  transition: all 0.3s ease;
}

@media (min-width: 600px) {
  .form-section { padding: 28px; }
}

.form-section__header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 20px;
  padding-bottom: 16px;
  border-bottom: 1px solid var(--border);
}

.form-section__header svg {
  color: var(--accent);
  flex-shrink: 0;
}

.form-section__header h3 {
  font-size: 17px;
  font-weight: 700;
  color: var(--text-primary);
}

/* Champs */
.form-row {
  display: grid;
  grid-template-columns: 1fr;
  gap: 16px;
}

@media (min-width: 600px) {
  .form-row { grid-template-columns: 1fr 1fr; }
}

.field {
  margin-bottom: 18px;
}

.field label {
  display: block;
  font-size: 12px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--text-muted);
  margin-bottom: 8px;
}

.field__required {
  color: #dc2626;
}

.field__input {
  width: 100%;
  padding: 12px 16px;
  border: 2px solid var(--border);
  border-radius: 12px;
  font-size: 15px;
  font-family: inherit;
  background: var(--input-bg);
  color: var(--text-primary);
  transition: all 0.2s ease;
}

.field__input:focus {
  border-color: var(--accent);
  outline: none;
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}

.field__input::placeholder {
  color: var(--text-muted);
}

.field__select {
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg width='12' height='8' viewBox='0 0 12 8' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M1 1.5L6 6.5L11 1.5' stroke='%236b7280' stroke-width='2' stroke-linecap='round'/%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 16px center;
  padding-right: 40px;
}

.field--error .field__input {
  border-color: #dc2626;
  background: #fef2f2;
}

.field__error {
  display: block;
  color: #dc2626;
  font-size: 12px;
  font-weight: 600;
  margin-top: 6px;
}

/* ============================================
   PAIEMENT
   ============================================ */
.payment-options {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.payment-option {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 16px;
  border: 2px solid var(--border);
  border-radius: 14px;
  cursor: pointer;
  transition: all 0.25s ease;
  position: relative;
}

.payment-option:hover {
  border-color: var(--accent);
  background: var(--bg-secondary);
}

.payment-option--selected {
  border-color: var(--accent);
  background: var(--accent-light);
}

.payment-option input[type="radio"] {
  display: none;
}

.payment-option__icon {
  font-size: 28px;
  flex-shrink: 0;
}

.payment-option__info {
  flex: 1;
}

.payment-option__info strong {
  display: block;
  font-size: 15px;
  font-weight: 600;
  color: var(--text-primary);
  margin-bottom: 2px;
}

.payment-option__info p {
  font-size: 13px;
  color: var(--text-muted);
  margin: 0;
}

.payment-option__check {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  border: 2px solid var(--border);
  display: flex;
  align-items: center;
  justify-content: center;
  color: transparent;
  transition: all 0.25s ease;
  flex-shrink: 0;
}

.payment-option--selected .payment-option__check {
  background: var(--accent);
  border-color: var(--accent);
  color: #fff;
}

/* ============================================
   BOUTON SUBMIT
   ============================================ */
.submit-btn {
  width: 100%;
  padding: 16px 24px;
  background: var(--accent);
  color: #fff;
  border: none;
  border-radius: 14px;
  font-size: 16px;
  font-weight: 700;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(59, 130, 246, 0.3);
}

.submit-btn:hover:not(:disabled) {
  background: var(--accent-hover);
  transform: translateY(-2px);
  box-shadow: 0 6px 25px rgba(59, 130, 246, 0.4);
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.submit-btn__spinner {
  width: 18px;
  height: 18px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

/* ============================================
   RÉCAPITULATIF
   ============================================ */
.commande-recap {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 24px;
  position: sticky;
  top: calc(64px + 24px);
}

@media (min-width: 600px) {
  .commande-recap { padding: 28px; }
}

.commande-recap__title {
  font-size: 18px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 16px;
  padding-bottom: 14px;
  border-bottom: 1px solid var(--border);
}

.commande-recap__items {
  margin-bottom: 16px;
  max-height: 250px;
  overflow-y: auto;
}

.recap-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 0;
  border-bottom: 1px solid var(--border);
  font-size: 14px;
}

.recap-item__qty {
  background: var(--bg-secondary);
  color: var(--text-muted);
  padding: 3px 10px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
  flex-shrink: 0;
}

.recap-item__name {
  flex: 1;
  color: var(--text-primary);
  font-weight: 500;
}

.recap-item__price {
  color: var(--text-primary);
  font-weight: 600;
  flex-shrink: 0;
}

.commande-recap__line {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 0;
  border-bottom: 1px solid var(--border);
  font-size: 14px;
  color: var(--text-secondary);
}

.commande-recap__line strong {
  color: var(--text-primary);
  font-weight: 600;
}

.commande-recap__livraison {
  color: var(--accent);
}

.commande-recap__muted {
  color: var(--text-muted);
}

.commande-recap__total {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 18px 0 0;
  font-size: 16px;
  font-weight: 600;
  color: var(--text-primary);
}

.commande-recap__total strong {
  font-size: 22px;
  color: var(--accent);
}

/* ============================================
   ANIMATIONS
   ============================================ */
@keyframes spin {
  to { transform: rotate(360deg); }
}

/* ============================================
   RESPONSIVE
   ============================================ */
@media (max-width: 599px) {
  .form-section {
    padding: 16px;
    border-radius: 12px;
  }

  .form-section__header h3 {
    font-size: 15px;
  }

  .field__input {
    padding: 10px 14px;
    font-size: 14px;
  }

  .payment-option {
    padding: 12px;
    gap: 10px;
  }

  .payment-option__icon {
    font-size: 24px;
  }

  .payment-option__info strong {
    font-size: 14px;
  }

  .commande-recap {
    position: static;
    border-radius: 12px;
    padding: 16px;
  }

  .submit-btn {
    padding: 14px 20px;
    font-size: 15px;
  }
}

@media (max-width: 380px) {
  .payment-option {
    flex-wrap: wrap;
  }

  .payment-option__check {
    position: absolute;
    top: 12px;
    right: 12px;
  }
}
</style>