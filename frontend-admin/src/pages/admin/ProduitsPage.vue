<template>
  <div>
    <div class="page-header">
      <h2 class="page-title">Produits</h2>
      <button class="btn-primary" @click="openModal()">+ Ajouter</button>
    </div>

    <div class="card">
      <table>
        <thead>
          <tr><th>Image</th><th>Nom</th><th>Catégorie</th><th>Prix</th><th>Statut</th><th>Actions</th></tr>
        </thead>
        <tbody>
          <tr v-for="p in produits" :key="p.id">
            <td>
              <img v-if="p.image_principale" :src="imgUrl(p.image_principale)" class="thumb" />
              <div v-else class="no-img">📷</div>
            </td>
            <td><strong>{{ p.nom }}</strong><br/><small>{{ p.marque }}</small></td>
            <td>{{ p.Categorie?.nom }}</td>
            <td><strong>{{ formatPrice(p.prix_base) }}</strong></td>
            <td><span :class="['badge', p.actif ? 'actif' : 'inactif']">{{ p.actif ? 'Actif' : 'Inactif' }}</span></td>
            <td class="actions">
              <button class="btn-edit"   @click="openModal(p)">✏️</button>
              <button class="btn-delete" @click="remove(p.id)">🗑️</button>
            </td>
          </tr>
        </tbody>
      </table>
      
    </div>

    <!-- Modal -->
    <div v-if="modal" class="modal-overlay" @click.self="modal=false">
      <div class="modal">
        <h3>{{ form.id ? 'Modifier' : 'Ajouter' }} un produit</h3>
        <div class="fields-grid">
          <div class="field">
            <label>Nom</label>
            <input v-model="form.nom" @input="autoSlug" placeholder="Nom du produit" />
          </div>
          <div class="field">
            <label>Slug</label>
            <input v-model="form.slug" placeholder="nom-du-produit" />
          </div>
          <div class="field">
            <label>Catégorie</label>
            <select v-model="form.categorie_id">
              <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.nom }}</option>
            </select>
          </div>
          <div class="field">
            <label>Marque</label>
            <input v-model="form.marque" placeholder="Marque (optionnel)" />
          </div>
          <div class="field">
            <label>Prix (FCFA)</label>
            <input v-model="form.prix_base" type="number" placeholder="15000" />
          </div>
          <div class="field">
            <label><input type="checkbox" v-model="form.actif" /> Actif</label>
          </div>
        </div>
        <div class="field full">
          <label>Description</label>
          <textarea v-model="form.description" rows="3"></textarea>
        </div>
        <div class="field full" v-if="!form.id">
          <label>Images</label>
          <input type="file" multiple accept="image/*" @change="onFiles" />
          <div class="preview-grid">
            <img v-for="(url, i) in previews" :key="i" :src="url" class="preview-img" />
          </div>
        </div>
        <div class="modal-actions">
          <button class="btn-secondary" @click="modal=false">Annuler</button>
          <button class="btn-primary" @click="save">{{ form.id ? 'Modifier' : 'Ajouter' }}</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '../../services/api'

const produits    = ref([])
const categories  = ref([])
const modal       = ref(false)
const form        = ref({})
const files       = ref([])
const previews    = ref([])
const BASE_URL    = import.meta.env.VITE_API_URL?.replace('/api','') || 'http://localhost:5000'

const load = async () => {
  const [p, c] = await Promise.all([api.get('/produits'), api.get('/categories')])
  produits.value   = p.data.produits   // ← CORRIGÉ ICI
  categories.value = c.data
}
const openModal = (p = null) => {
  form.value = p ? { ...p, categorie_id: p.Categorie?.id } : { nom: '', slug: '', categorie_id: '', marque: '', description: '', prix_base: '', actif: true }
  files.value    = []
  previews.value = []
  modal.value    = true
}

const autoSlug = () => {
  if (!form.value.id) {
    form.value.slug = form.value.nom.toLowerCase()
      .normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      .replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '')
  }
}

const onFiles = (e) => {
  files.value    = Array.from(e.target.files)
  previews.value = files.value.map(f => URL.createObjectURL(f))
}

const save = async () => {
  if (form.value.id) {
    await api.put(`/produits/${form.value.id}`, form.value)
  } else {
    const fd = new FormData()
    Object.entries(form.value).forEach(([k, v]) => fd.append(k, v))
    files.value.forEach(f => fd.append('images', f))
    await api.post('/produits', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
  }
  modal.value = false
  load()
}

const remove = async (id) => {
  if (confirm('Supprimer ce produit ?')) {
    await api.delete(`/produits/${id}`)
    load()
  }
}

const imgUrl      = (url) => `${BASE_URL}${url}`
const formatPrice = (v)  => `${Number(v).toLocaleString('fr-FR')} FCFA`

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.page-title { font-size: 24px; font-weight: 700; }
.card { background: white; border-radius: 12px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
table { width: 100%; border-collapse: collapse; }
th { text-align: left; padding: 10px 12px; font-size: 13px; color: #718096; border-bottom: 2px solid var(--border); }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid var(--border); vertical-align: middle; }
.thumb { width: 50px; height: 50px; object-fit: cover; border-radius: 8px; }
.no-img { width: 50px; height: 50px; background: #f7fafc; border-radius: 8px; display: flex; align-items: center; justify-content: center; }
.actions { display: flex; gap: 8px; }
.btn-primary { background: var(--primary); color: white; padding: 10px 20px; border-radius: 8px; font-weight: 600; }
.btn-secondary { background: #e2e8f0; color: #4a5568; padding: 10px 20px; border-radius: 8px; font-weight: 600; }
.btn-edit { background: #ebf4ff; padding: 6px 10px; border-radius: 6px; }
.btn-delete { background: #fff5f5; padding: 6px 10px; border-radius: 6px; }
.badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge.actif   { background: #f0fff4; color: var(--success); }
.badge.inactif { background: #fff5f5; color: var(--danger); }
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 100; }
.modal { background: white; border-radius: 16px; padding: 32px; width: 600px; max-height: 90vh; overflow-y: auto; }
.modal h3 { font-size: 18px; font-weight: 700; margin-bottom: 20px; }
.fields-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.field { margin-bottom: 16px; }
.field.full { grid-column: 1/-1; }
.field label { display: block; font-size: 14px; font-weight: 600; margin-bottom: 6px; }
.field input, .field textarea, .field select {
  width: 100%; padding: 10px 14px; border: 2px solid var(--border);
  border-radius: 8px; font-size: 14px;
}
.field input:focus, .field textarea:focus, .field select:focus { border-color: var(--primary); }
.preview-grid { display: flex; gap: 8px; flex-wrap: wrap; margin-top: 8px; }
.preview-img { width: 70px; height: 70px; object-fit: cover; border-radius: 8px; }
.modal-actions { display: flex; gap: 12px; justify-content: flex-end; margin-top: 24px; }
</style>
