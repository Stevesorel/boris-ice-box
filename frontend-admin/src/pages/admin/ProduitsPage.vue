<template>
  <div class="produits-page">
    <!-- Header -->
    <div class="page-header">
      <div class="page-header__left">
        <h2 class="page-title">Produits</h2>
        <span class="page-count">{{ produitsFiltres.length }} produit(s)</span>
      </div>
      <div class="page-header__right">
        <div class="search-box">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
          <input v-model="searchQuery" type="text" placeholder="Rechercher..." class="search-input" />
          <button v-if="searchQuery" @click="searchQuery = ''" class="search-clear">✕</button>
        </div>
        <select v-model="filtreCat" class="filter-select">
          <option value="">📂 Toutes les catégories</option>
          <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.nom }}</option>
        </select>
        <select v-model="filtreStatut" class="filter-select">
          <option value="">Statut</option>
          <option value="actif">✅ Actif</option>
          <option value="inactif">❌ Inactif</option>
        </select>
        <button class="btn-primary" @click="openModal()">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
          Ajouter
        </button>
      </div>
    </div>

    <!-- Grille produits -->
    <div class="products-grid">
      <TransitionGroup name="product-card" appear>
        <div v-for="(p, i) in produitsFiltres" :key="p.id" class="product-card" :style="{ animationDelay: i * 0.04 + 's' }">
          <div class="product-card__img" @click="openModal(p)">
            <img v-if="p.image_principale" :src="imgUrl(p.image_principale)" :alt="p.nom" />
            <div v-else class="product-card__img-empty">📷</div>
            <span :class="['product-card__status', p.actif ? 'product-card__status--actif' : 'product-card__status--inactif']">
              {{ p.actif ? 'Actif' : 'Inactif' }}
            </span>
          </div>
          <div class="product-card__body">
            <span v-if="p.Categorie" class="product-card__cat">{{ p.Categorie.nom }}</span>
            <h3 class="product-card__name">{{ p.nom }}</h3>
            <p v-if="p.marque" class="product-card__brand">{{ p.marque }}</p>
            <div class="product-card__footer">
              <strong class="product-card__price">{{ formatPrice(p.prix_base) }}</strong>
              <div class="product-card__actions">
                <button class="btn-icon" @click="openModal(p)" title="Modifier">✏️</button>
                <button class="btn-icon btn-icon--danger" @click="remove(p.id)" title="Supprimer">🗑️</button>
              </div>
            </div>
          </div>
        </div>
      </TransitionGroup>
    </div>

    <!-- État vide -->
    <div v-if="produitsFiltres.length === 0 && !loading" class="empty-state">
      <span class="empty-state__icon">📦</span>
      <h3>Aucun produit trouvé</h3>
      <p>Essayez de modifier vos filtres ou ajoutez un nouveau produit.</p>
      <button class="btn-primary" @click="openModal()">+ Ajouter un produit</button>
    </div>

    <!-- Modal -->
    <Transition name="modal">
      <div v-if="modal" class="modal-overlay" @click.self="modal=false">
        <div class="modal">
          <div class="modal__header">
            <h3>{{ form.id ? '✏️ Modifier' : '✨ Ajouter' }} un produit</h3>
            <button @click="modal=false" class="modal__close">✕</button>
          </div>
          <div class="modal__body">
            <div class="fields-grid">
              <div class="field"><label>Nom <span class="required">*</span></label><input v-model="form.nom" @input="autoSlug" placeholder="Nom du produit" /></div>
              <div class="field"><label>Slug</label><input v-model="form.slug" placeholder="Auto-généré" /></div>
              <div class="field"><label>Catégorie <span class="required">*</span></label><select v-model="form.categorie_id"><option value="">— Choisir —</option><option v-for="c in categories" :key="c.id" :value="c.id">{{ c.nom }}</option></select></div>
              <div class="field"><label>Marque</label><input v-model="form.marque" placeholder="Optionnel" /></div>
              <div class="field"><label>Prix (FCFA) <span class="required">*</span></label><input v-model="form.prix_base" type="number" placeholder="15000" /></div>
              <div class="field field--checkbox"><label class="checkbox-label"><input type="checkbox" v-model="form.actif" /><span class="checkbox-custom"></span>Produit actif</label></div>
            </div>
            <div class="field"><label>Description</label><textarea v-model="form.description" rows="3" placeholder="Décrivez le produit..."></textarea></div>
            <div class="field">
              <label>{{ form.id ? '📸 Ajouter des images' : '📸 Images' }}</label>
              <div class="upload-zone" @click="$refs.fileInput.click()" @dragover.prevent @drop.prevent="onDrop">
                <input ref="fileInput" type="file" multiple accept="image/*" @change="onFiles" hidden />
                <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
                <p>Glissez-déposez ou cliquez pour uploader</p>
                <span>PNG, JPG, WebP — max 10 MB</span>
              </div>
              <div v-if="previews.length" class="preview-grid">
                <div v-for="(url, i) in previews" :key="i" class="preview-item">
                  <img :src="url" class="preview-img" />
                  <button @click="removePreview(i)" class="preview-remove">✕</button>
                </div>
              </div>
            </div>
          </div>
          <div class="modal__footer">
            <button class="btn-secondary" @click="modal=false">Annuler</button>
            <button class="btn-primary" @click="save" :disabled="saving">
              <span v-if="saving" class="btn-spinner"></span>
              {{ saving ? 'Enregistrement...' : form.id ? 'Modifier' : 'Ajouter' }}
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api from '../../services/api'

const produits = ref([])
const categories = ref([])
const modal = ref(false)
const form = ref({})
const files = ref([])
const previews = ref([])
const saving = ref(false)
const loading = ref(true)
const filtreCat = ref('')
const filtreStatut = ref('')
const searchQuery = ref('')
const BASE_URL = import.meta.env.VITE_API_URL?.replace('/api', '') || 'http://localhost:5000'

const produitsFiltres = computed(() => {
  let result = produits.value
  if (filtreCat.value) result = result.filter(p => p.categorie_id === Number(filtreCat.value))
  if (filtreStatut.value === 'actif') result = result.filter(p => p.actif)
  if (filtreStatut.value === 'inactif') result = result.filter(p => !p.actif)
  if (searchQuery.value.trim()) {
    const q = searchQuery.value.toLowerCase()
    result = result.filter(p => p.nom.toLowerCase().includes(q) || p.marque?.toLowerCase().includes(q))
  }
  return result
})

const load = async () => {
  loading.value = true
  try {
    const [p, c] = await Promise.all([api.get('/produits'), api.get('/categories')])
    produits.value = p.data.produits
    categories.value = c.data
  } finally { loading.value = false }
}

const openModal = (p = null) => {
  form.value = p ? { ...p, categorie_id: p.Categorie?.id } : { nom: '', slug: '', categorie_id: '', marque: '', description: '', prix_base: '', actif: true }
  files.value = []
  previews.value = []
  modal.value = true
}

const autoSlug = () => {
  if (!form.value.id) form.value.slug = form.value.nom.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '')
}

const onFiles = (e) => {
  const newFiles = Array.from(e.target.files)
  files.value = [...files.value, ...newFiles]
  previews.value = files.value.map(f => URL.createObjectURL(f))
}

const onDrop = (e) => {
  const newFiles = Array.from(e.dataTransfer.files)
  files.value = [...files.value, ...newFiles]
  previews.value = files.value.map(f => URL.createObjectURL(f))
}

const removePreview = (i) => { files.value.splice(i, 1); previews.value.splice(i, 1) }

const save = async () => {
  saving.value = true
  try {
    if (form.value.id) {
      await api.put(`/produits/${form.value.id}`, form.value)
      if (files.value.length > 0) {
        const fd = new FormData()
        files.value.forEach(f => fd.append('images', f))
        await api.post(`/produits/${form.value.id}/images`, fd, { headers: { 'Content-Type': 'multipart/form-data' } })
      }
    } else {
      const fd = new FormData()
      Object.entries(form.value).forEach(([k, v]) => fd.append(k, v))
      files.value.forEach(f => fd.append('images', f))
      await api.post('/produits', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
    }
    modal.value = false
    load()
  } finally { saving.value = false }
}

const remove = async (id) => {
  if (confirm('Supprimer définitivement ce produit ?')) { await api.delete(`/produits/${id}`); load() }
}

const imgUrl = (url) => `${BASE_URL}${url}`
const formatPrice = (v) => v ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '—'

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 24px; flex-wrap: wrap; gap: 14px; }
.page-header__left { display: flex; align-items: baseline; gap: 10px; }
.page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
.page-count { font-size: 13px; color: #94a3b8; }
.page-header__right { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }

.search-box { position: relative; display: flex; align-items: center; }
.search-box svg { position: absolute; left: 10px; color: #94a3b8; }
.search-input { padding: 8px 32px 8px 32px; border: 2px solid #e2e8f0; border-radius: 8px; font-size: 13px; background: #fff; width: 170px; transition: all 0.2s; }
.search-input:focus { border-color: #3b82f6; outline: none; width: 200px; }
.search-clear { position: absolute; right: 6px; background: none; border: none; color: #94a3b8; cursor: pointer; font-size: 11px; }

.filter-select { padding: 8px 12px; border: 2px solid #e2e8f0; border-radius: 8px; font-size: 13px; background: #fff; cursor: pointer; }
.filter-select:focus { border-color: #3b82f6; outline: none; }

.btn-primary { display: flex; align-items: center; gap: 5px; background: #3b82f6; color: #fff; padding: 9px 16px; border: none; border-radius: 8px; font-weight: 600; font-size: 13px; cursor: pointer; white-space: nowrap; transition: all 0.2s; }
.btn-primary:hover { background: #2563eb; }
.btn-secondary { background: #f1f5f9; color: #475569; padding: 9px 16px; border: none; border-radius: 8px; font-weight: 600; font-size: 13px; cursor: pointer; }

/* /* ============================================
   GRID - Ultra responsive
   ============================================ */
.products-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 14px;
}

@media (min-width: 500px) {
  .products-grid { grid-template-columns: repeat(3, 1fr); }
}

@media (min-width: 768px) {
  .products-grid { grid-template-columns: repeat(4, 1fr); }
}

@media (min-width: 1100px) {
  .products-grid { grid-template-columns: repeat(6, 1fr); }
}

@media (min-width: 1500px) {
  .products-grid { grid-template-columns: repeat(8, 1fr); }
}

.product-card { background: #fff; border-radius: 14px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.04); transition: all 0.3s ease; cursor: pointer; animation: cardIn 0.4s ease both; }
.product-card:hover { transform: translateY(-3px); box-shadow: 0 10px 24px rgba(0,0,0,0.08); }
@keyframes cardIn { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: translateY(0); } }

.product-card__img { position: relative; aspect-ratio: 1/1; overflow: hidden; background: #f8fafc; }
.product-card__img img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.4s; }
.product-card:hover .product-card__img img { transform: scale(1.05); }
.product-card__img-empty { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 36px; }

.product-card__status { position: absolute; top: 8px; right: 8px; padding: 3px 8px; border-radius: 6px; font-size: 10px; font-weight: 700; }
.product-card__status--actif { background: #f0fdf4; color: #15803d; }
.product-card__status--inactif { background: #fef2f2; color: #dc2626; }

.product-card__body { padding: 12px 14px 14px; }
.product-card__cat { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; color: #3b82f6; }
.product-card__name { font-size: 14px; font-weight: 600; margin: 3px 0; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; color: #0f172a; }
.product-card__brand { font-size: 11px; color: #94a3b8; margin-bottom: 6px; }
.product-card__footer { display: flex; justify-content: space-between; align-items: center; }
.product-card__price { font-size: 16px; font-weight: 700; color: #0f172a; }
.product-card__actions { display: flex; gap: 5px; opacity: 0; transition: all 0.3s; }
.product-card:hover .product-card__actions { opacity: 1; }

.btn-icon { width: 30px; height: 30px; border-radius: 6px; border: none; background: #f1f5f9; color: #475569; cursor: pointer; font-size: 12px; display: flex; align-items: center; justify-content: center; transition: all 0.2s; }
.btn-icon:hover { background: #e2e8f0; }
.btn-icon--danger:hover { background: #fef2f2; color: #dc2626; }

.empty-state { text-align: center; padding: 60px 20px; }
.empty-state__icon { font-size: 48px; }
.empty-state h3 { font-size: 18px; font-weight: 700; margin: 12px 0 6px; }
.empty-state p { color: #94a3b8; margin-bottom: 16px; font-size: 14px; }

.modal-overlay { position: fixed; inset: 0; background: rgba(15,23,42,0.5); display: flex; align-items: center; justify-content: center; z-index: 200; padding: 16px; }
.modal { background: #fff; border-radius: 20px; width: 100%; max-width: 620px; max-height: 90vh; overflow-y: auto; }
.modal__header { display: flex; justify-content: space-between; align-items: center; padding: 20px 24px 0; position: sticky; top: 0; background: #fff; }
.modal__header h3 { font-size: 18px; font-weight: 700; }
.modal__close { width: 32px; height: 32px; border-radius: 50%; border: none; background: #f1f5f9; cursor: pointer; font-size: 14px; }
.modal__close:hover { background: #e2e8f0; }
.modal__body { padding: 16px 24px; }
.modal__footer { display: flex; gap: 8px; justify-content: flex-end; padding: 14px 24px 20px; border-top: 1px solid #f1f5f9; }

.fields-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
@media (max-width: 500px) { .fields-grid { grid-template-columns: 1fr; } }
.field { margin-bottom: 14px; }
.field label { display: block; font-size: 12px; font-weight: 600; color: #475569; margin-bottom: 5px; }
.required { color: #dc2626; }
.field input, .field textarea, .field select { width: 100%; padding: 9px 12px; border: 2px solid #e2e8f0; border-radius: 8px; font-size: 14px; background: #fff; transition: all 0.2s; }
.field input:focus, .field textarea:focus, .field select:focus { border-color: #3b82f6; outline: none; box-shadow: 0 0 0 3px rgba(59,130,246,0.08); }
.checkbox-label { display: flex; align-items: center; gap: 8px; cursor: pointer; padding-top: 6px; }
.checkbox-label input { display: none; }
.checkbox-custom { width: 18px; height: 18px; border: 2px solid #e2e8f0; border-radius: 4px; display: flex; align-items: center; justify-content: center; transition: all 0.2s; }
.checkbox-label input:checked + .checkbox-custom { background: #3b82f6; border-color: #3b82f6; }
.checkbox-label input:checked + .checkbox-custom::after { content: '✓'; color: #fff; font-size: 11px; font-weight: 700; }

.upload-zone { border: 2px dashed #e2e8f0; border-radius: 10px; padding: 24px; text-align: center; cursor: pointer; transition: all 0.2s; color: #94a3b8; }
.upload-zone:hover { border-color: #3b82f6; background: #f8fafc; }
.upload-zone p { font-size: 13px; margin-top: 6px; }
.upload-zone span { font-size: 11px; }
.preview-grid { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 8px; }
.preview-item { position: relative; }
.preview-img { width: 56px; height: 56px; object-fit: cover; border-radius: 8px; }
.preview-remove { position: absolute; top: -5px; right: -5px; width: 18px; height: 18px; border-radius: 50%; border: none; background: #dc2626; color: #fff; font-size: 9px; cursor: pointer; }

.btn-spinner { width: 14px; height: 14px; border: 2px solid rgba(255,255,255,0.3); border-top-color: #fff; border-radius: 50%; animation: spin 0.6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }

.modal-enter-active { transition: all 0.25s ease; }
.modal-leave-active { transition: all 0.15s ease; }
.modal-enter-from, .modal-leave-to { opacity: 0; }
.modal-enter-from .modal { transform: scale(0.95); }
.product-card-enter-active { transition: all 0.3s ease; }
.product-card-leave-active { transition: all 0.2s ease; }
.product-card-enter-from { opacity: 0; transform: translateY(16px); }
.product-card-leave-to { opacity: 0; transform: scale(0.9); }

@media (max-width: 640px) {
  .page-header { flex-direction: column; }
  .page-header__right { width: 100%; flex-direction: column; }
  .search-input { width: 100%; }
  .search-input:focus { width: 100%; }
  .filter-select, .btn-primary { width: 100%; }
  .modal { border-radius: 14px; }
  .modal__header { padding: 16px 16px 0; }
  .modal__body { padding: 12px 16px; }
  .modal__footer { padding: 10px 16px 16px; }
}

@media (min-width: 1500px) {
  .product-card__name { font-size: 12px; }
  .product-card__price { font-size: 13px; }
  .product-card__body { padding: 8px 10px 10px; }
  .product-card__cat { font-size: 9px; }
}

</style>