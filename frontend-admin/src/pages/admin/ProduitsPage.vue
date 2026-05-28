<template>
  <div class="page">

    <!-- EN-TÊTE -->
    <div class="header">
      <h2 class="header__title">🛍️ Produits <span class="header__count">{{ produitsFiltres.length }}</span></h2>
      <button class="btn-add" @click="openModal()">+ Ajouter</button>
    </div>

    <!-- FILTRES -->
    <div class="filters">
      <input v-model="searchQuery" type="text" placeholder="🔍 Rechercher..." class="input" />
      <select v-model="filtreCat" class="input">
        <option value="">📂 Toutes catégories</option>
        <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.nom }}</option>
      </select>
      <select v-model="filtreStatut" class="input">
        <option value="">Tous statuts</option>
        <option value="actif">✅ Actif</option>
        <option value="inactif">❌ Inactif</option>
      </select>
    </div>

    <!-- LISTE PRODUITS -->
    <div class="grid">
      <div v-for="p in produitsFiltres" :key="p.id" class="card">
        <div class="card__img" @click="openModal(p)">
          <img v-if="p.image_principale" :src="imgUrl(p.image_principale)" :alt="p.nom" />
          <div v-else class="card__img-empty">📷</div>
          <span :class="['card__badge', p.actif ? 'card__badge--on' : 'card__badge--off']">
            {{ p.actif ? 'Actif' : 'Inactif' }}
          </span>
        </div>
        <div class="card__body">
          <p v-if="p.Categorie" class="card__cat">{{ p.Categorie.nom }}</p>
          <h3 class="card__name">{{ p.nom }}</h3>
          <p v-if="p.marque" class="card__brand">{{ p.marque }}</p>
          <p class="card__price">{{ formatPrice(p.prix_base) }}</p>
          <div class="card__actions">
            <button class="btn-edit" @click="openModal(p)">✏️ Modifier</button>
            <button class="btn-del" @click="remove(p.id)">🗑️</button>
          </div>
        </div>
      </div>
    </div>

    <!-- AUCUN RÉSULTAT -->
    <div v-if="produitsFiltres.length === 0 && !loading" class="empty">
      <p>📦 Aucun produit trouvé.</p>
      <button class="btn-add" @click="openModal()">+ Ajouter un produit</button>
    </div>

    <!-- MODALE -->
    <div v-if="modal" class="overlay" @click.self="modal = false">
      <div class="modal">
        <div class="modal__head">
          <h3>{{ form.id ? '✏️ Modifier' : '➕ Ajouter' }} un produit</h3>
          <button class="modal__close" @click="modal = false">✕</button>
        </div>

        <div class="modal__body">
          <div class="row2">
            <div class="field">
              <label>Nom <span class="req">*</span></label>
              <input v-model="form.nom" @input="autoSlug" placeholder="Ex : Jus de mangue" class="input" />
            </div>
            <div class="field">
              <label>Slug</label>
              <input v-model="form.slug" placeholder="auto-généré" class="input" />
            </div>
            <div class="field">
              <label>Catégorie <span class="req">*</span></label>
              <select v-model="form.categorie_id" class="input">
                <option value="">— Choisir —</option>
                <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.nom }}</option>
              </select>
            </div>
            <div class="field">
              <label>Marque</label>
              <input v-model="form.marque" placeholder="Optionnel" class="input" />
            </div>
            <div class="field">
              <label>Prix (FCFA) <span class="req">*</span></label>
              <input v-model="form.prix_base" type="number" placeholder="15000" class="input" />
            </div>
            <div class="field field--center">
              <label>Statut</label>
              <label class="toggle">
                <input type="checkbox" v-model="form.actif" />
                <span class="toggle__track"><span class="toggle__thumb"></span></span>
                <span>{{ form.actif ? '✅ Actif' : '❌ Inactif' }}</span>
              </label>
            </div>
          </div>

          <div class="field">
            <label>Description</label>
            <textarea v-model="form.description" rows="3" placeholder="Décris le produit..." class="input"></textarea>
          </div>

          <div class="field">
            <label>📸 Images</label>
            <div class="upload" @click="$refs.fi.click()" @dragover.prevent @drop.prevent="onDrop">
              <input ref="fi" type="file" multiple accept="image/*" @change="onFiles" hidden />
              <span>📤 Clique ou glisse des images ici</span>
            </div>
            <div v-if="previews.length" class="previews">
              <div v-for="(u, i) in previews" :key="i" class="preview">
                <img :src="u" />
                <button @click="removePreview(i)">✕</button>
              </div>
            </div>
          </div>
        </div>

        <div class="modal__foot">
          <button class="btn-cancel" @click="modal = false">Annuler</button>
          <button class="btn-save" @click="save" :disabled="saving">
            {{ saving ? 'Enregistrement...' : (form.id ? '✅ Modifier' : '✅ Ajouter') }}
          </button>
        </div>
      </div>
    </div>

  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api from '../../services/api'

const produits     = ref([])
const categories   = ref([])
const modal        = ref(false)
const form         = ref({})
const files        = ref([])
const previews     = ref([])
const saving       = ref(false)
const loading      = ref(true)
const filtreCat    = ref('')
const filtreStatut = ref('')
const searchQuery  = ref('')
const BASE_URL     = import.meta.env.VITE_API_URL?.replace('/api', '') || 'http://localhost:5000'

const produitsFiltres = computed(() => {
  let r = produits.value
  if (filtreCat.value)                  r = r.filter(p => p.categorie_id === Number(filtreCat.value))
  if (filtreStatut.value === 'actif')   r = r.filter(p => p.actif)
  if (filtreStatut.value === 'inactif') r = r.filter(p => !p.actif)
  if (searchQuery.value.trim()) {
    const q = searchQuery.value.toLowerCase()
    r = r.filter(p => p.nom.toLowerCase().includes(q) || p.marque?.toLowerCase().includes(q))
  }
  return r
})

const load = async () => {
  loading.value = true
  try {
    const [p, c] = await Promise.all([api.get('/produits'), api.get('/categories')])
    produits.value   = p.data.produits
    categories.value = c.data
  } finally { loading.value = false }
}

const openModal = (p = null) => {
  form.value     = p ? { ...p, categorie_id: p.Categorie?.id } : { nom: '', slug: '', categorie_id: '', marque: '', description: '', prix_base: '', actif: true }
  files.value    = []
  previews.value = []
  modal.value    = true
}

const autoSlug = () => {
  if (!form.value.id)
    form.value.slug = form.value.nom.toLowerCase().normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '').replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '')
}

const onFiles = (e) => {
  files.value    = [...files.value, ...Array.from(e.target.files)]
  previews.value = files.value.map(f => URL.createObjectURL(f))
}

const onDrop = (e) => {
  files.value    = [...files.value, ...Array.from(e.dataTransfer.files)]
  previews.value = files.value.map(f => URL.createObjectURL(f))
}

const removePreview = (i) => { files.value.splice(i, 1); previews.value.splice(i, 1) }

const save = async () => {
  saving.value = true
  try {
    if (form.value.id) {
      await api.put(`/produits/${form.value.id}`, form.value)
      if (files.value.length) {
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
  if (confirm('Supprimer ce produit ?')) { await api.delete(`/produits/${id}`); load() }
}

const imgUrl      = (url) => `${BASE_URL}${url}`
const formatPrice = (v)   => v ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '—'

onMounted(load)
</script>

<style scoped>
* { box-sizing: border-box; }

.page {
  font-family: 'Nunito', sans-serif;
  background: #F7F9FC;
  min-height: 100vh;
  padding: 28px 24px;
  color: #1E293B;
}

.header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.header__title { font-size: 26px; font-weight: 800; margin: 0; display: flex; align-items: center; gap: 10px; }
.header__count { background: #3B82F6; color: #fff; font-size: 14px; font-weight: 700; padding: 3px 10px; border-radius: 30px; }

.filters { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 24px; }

.input {
  padding: 10px 14px;
  border: 2px solid #E2E8F0;
  border-radius: 10px;
  font-size: 14px;
  font-family: inherit;
  font-weight: 600;
  background: #fff;
  color: #1E293B;
  transition: border-color 0.2s;
  width: 100%;
}
.input:focus { border-color: #3B82F6; outline: none; }
.filters .input { width: auto; flex: 1; min-width: 160px; }

.btn-add {
  background: #3B82F6; color: #fff; border: none; border-radius: 10px;
  padding: 10px 20px; font-size: 15px; font-weight: 700; font-family: inherit; cursor: pointer;
}
.btn-add:hover { background: #2563EB; }

.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 16px; }

.card {
  background: #fff; border-radius: 14px; overflow: hidden;
  border: 2px solid #E2E8F0; transition: box-shadow 0.2s, border-color 0.2s;
}
.card:hover { box-shadow: 0 6px 18px rgba(0,0,0,0.08); border-color: #3B82F6; }

.card__img { position: relative; aspect-ratio: 1; background: #F1F5F9; cursor: pointer; overflow: hidden; }
.card__img img { width: 100%; height: 100%; object-fit: cover; }
.card__img-empty { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 44px; }

.card__badge { position: absolute; top: 8px; right: 8px; padding: 3px 9px; border-radius: 20px; font-size: 11px; font-weight: 700; }
.card__badge--on  { background: #DCFCE7; color: #166534; }
.card__badge--off { background: #FEE2E2; color: #991B1B; }

.card__body { padding: 12px 14px 14px; }
.card__cat   { font-size: 11px; font-weight: 700; color: #3B82F6; text-transform: uppercase; letter-spacing: 0.04em; margin: 0 0 4px; }
.card__name  { font-size: 15px; font-weight: 800; color: #1E293B; margin: 0 0 3px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.card__brand { font-size: 12px; color: #94A3B8; margin: 0 0 6px; }
.card__price { font-size: 16px; font-weight: 800; color: #F97316; margin: 0 0 10px; }
.card__actions { display: flex; gap: 6px; }

.btn-edit {
  flex: 1; background: #EFF6FF; color: #3B82F6; border: 2px solid #BFDBFE;
  border-radius: 8px; padding: 7px; font-size: 13px; font-weight: 700;
  font-family: inherit; cursor: pointer; transition: all 0.15s;
}
.btn-edit:hover { background: #3B82F6; color: #fff; border-color: #3B82F6; }

.btn-del {
  background: #FFF1F2; color: #E11D48; border: 2px solid #FECDD3;
  border-radius: 8px; padding: 7px 10px; font-size: 14px; cursor: pointer; transition: all 0.15s;
}
.btn-del:hover { background: #E11D48; border-color: #E11D48; }

.empty { text-align: center; padding: 60px 20px; background: #fff; border-radius: 14px; border: 2px dashed #E2E8F0; }
.empty p { font-size: 18px; font-weight: 700; color: #94A3B8; margin-bottom: 16px; }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.4); display: flex; align-items: center; justify-content: center; z-index: 100; padding: 16px; }
.modal { background: #fff; border-radius: 18px; width: 100%; max-width: 600px; max-height: 92vh; overflow-y: auto; box-shadow: 0 20px 50px rgba(0,0,0,0.15); }

.modal__head {
  display: flex; justify-content: space-between; align-items: center;
  padding: 20px 22px 16px; border-bottom: 2px solid #F1F5F9;
  position: sticky; top: 0; background: #fff; z-index: 1;
}
.modal__head h3 { font-size: 18px; font-weight: 800; margin: 0; }
.modal__close {
  width: 32px; height: 32px; border-radius: 8px; border: 2px solid #E2E8F0;
  background: #F8FAFC; font-size: 13px; font-weight: 700; cursor: pointer; color: #64748B;
}
.modal__close:hover { background: #FEE2E2; border-color: #E11D48; color: #E11D48; }

.modal__body { padding: 18px 22px; }

.row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 14px; }
@media (max-width: 480px) { .row2 { grid-template-columns: 1fr; } }

.field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 14px; }
.field label { font-size: 13px; font-weight: 700; color: #475569; }
.field--center { justify-content: flex-end; }
.req { color: #E11D48; }

.toggle { display: flex; align-items: center; gap: 10px; cursor: pointer; font-size: 14px; font-weight: 700; }
.toggle input { display: none; }
.toggle__track { width: 46px; height: 26px; border-radius: 30px; background: #E2E8F0; position: relative; transition: background 0.2s; flex-shrink: 0; }
.toggle input:checked ~ .toggle__track { background: #22C55E; }
.toggle__thumb { position: absolute; top: 3px; left: 3px; width: 20px; height: 20px; border-radius: 50%; background: #fff; box-shadow: 0 1px 4px rgba(0,0,0,0.2); transition: transform 0.2s; }
.toggle input:checked ~ .toggle__track .toggle__thumb { transform: translateX(20px); }

.upload {
  border: 2px dashed #CBD5E1; border-radius: 10px; padding: 22px;
  text-align: center; cursor: pointer; font-size: 14px; font-weight: 700;
  color: #64748B; background: #F8FAFC; transition: all 0.2s;
}
.upload:hover { border-color: #3B82F6; background: #EFF6FF; color: #3B82F6; }

.previews { display: flex; gap: 8px; flex-wrap: wrap; margin-top: 10px; }
.preview { position: relative; }
.preview img { width: 64px; height: 64px; object-fit: cover; border-radius: 8px; border: 2px solid #E2E8F0; }
.preview button { position: absolute; top: -6px; right: -6px; width: 20px; height: 20px; border-radius: 50%; border: none; background: #E11D48; color: #fff; font-size: 9px; font-weight: 900; cursor: pointer; }

.modal__foot { display: flex; justify-content: flex-end; gap: 10px; padding: 14px 22px 20px; border-top: 2px solid #F1F5F9; }

.btn-cancel {
  padding: 10px 20px; border: 2px solid #E2E8F0; border-radius: 10px;
  background: #F8FAFC; color: #64748B; font-size: 14px; font-weight: 700; font-family: inherit; cursor: pointer;
}
.btn-cancel:hover { border-color: #94A3B8; }

.btn-save {
  padding: 10px 24px; background: #22C55E; color: #fff; border: none; border-radius: 10px;
  font-size: 14px; font-weight: 700; font-family: inherit; cursor: pointer; transition: background 0.2s;
}
.btn-save:hover:not(:disabled) { background: #16A34A; }
.btn-save:disabled { opacity: 0.6; cursor: not-allowed; }

@media (max-width: 600px) {
  .page { padding: 16px 14px; }
  .filters { flex-direction: column; }
  .filters .input { width: 100%; }
  .grid { grid-template-columns: repeat(2, 1fr); gap: 10px; }
  .modal__head, .modal__body, .modal__foot { padding-left: 14px; padding-right: 14px; }
}
</style>