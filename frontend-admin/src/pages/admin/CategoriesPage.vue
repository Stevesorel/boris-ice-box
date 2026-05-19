<template>
  <div>
    <div class="page-header">
      <h2 class="page-title">Catégories</h2>
      <button class="btn-primary" @click="openModal()">+ Ajouter</button>
    </div>

    <div class="card">
      <table>
        <thead>
          <tr><th>Nom</th><th>Slug</th><th>Ordre</th><th>Statut</th><th>Actions</th></tr>
        </thead>
        <tbody>
          <tr v-for="cat in categories" :key="cat.id">
            <td><strong>{{ cat.nom }}</strong></td>
            <td><code>{{ cat.slug }}</code></td>
            <td>{{ cat.ordre }}</td>
            <td><span :class="['badge', cat.actif ? 'actif' : 'inactif']">{{ cat.actif ? 'Actif' : 'Inactif' }}</span></td>
            <td class="actions">
              <button class="btn-edit"   @click="openModal(cat)">✏️</button>
              <button class="btn-delete" @click="remove(cat.id)">🗑️</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal -->
    <div v-if="modal" class="modal-overlay" @click.self="modal=false">
      <div class="modal">
        <h3>{{ form.id ? 'Modifier' : 'Ajouter' }} une catégorie</h3>
        <div class="field">
          <label>Nom</label>
          <input v-model="form.nom" @input="autoSlug" placeholder="Ex: Parfums" />
        </div>
        <div class="field">
          <label>Slug</label>
          <input v-model="form.slug" placeholder="Ex: parfums" />
        </div>
        <div class="field">
          <label>Description</label>
          <textarea v-model="form.description" rows="3"></textarea>
        </div>
        <div class="field">
          <label>Ordre</label>
          <input v-model="form.ordre" type="number" />
        </div>
        <div class="field">
          <label>
            <input type="checkbox" v-model="form.actif" /> Actif
          </label>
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

const categories = ref([])
const modal = ref(false)
const form = ref({})

const load = async () => {
  const { data } = await api.get('/categories')
  categories.value = data
}

const openModal = (cat = null) => {
  form.value = cat ? { ...cat } : { nom: '', slug: '', description: '', ordre: 0, actif: true }
  modal.value = true
}

const autoSlug = () => {
  if (!form.value.id) {
    form.value.slug = form.value.nom.toLowerCase()
      .normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      .replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '')
  }
}

const save = async () => {
  if (form.value.id) {
    await api.put(`/categories/${form.value.id}`, form.value)
  } else {
    await api.post('/categories', form.value)
  }
  modal.value = false
  load()
}

const remove = async (id) => {
  if (confirm('Supprimer cette catégorie ?')) {
    await api.delete(`/categories/${id}`)
    load()
  }
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.page-title { font-size: 24px; font-weight: 700; }
.card { background: white; border-radius: 12px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
table { width: 100%; border-collapse: collapse; }
th { text-align: left; padding: 10px 12px; font-size: 13px; color: #718096; border-bottom: 2px solid var(--border); }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid var(--border); }
code { background: #f7fafc; padding: 2px 6px; border-radius: 4px; font-size: 13px; }
.actions { display: flex; gap: 8px; }
.btn-primary { background: var(--primary); color: white; padding: 10px 20px; border-radius: 8px; font-weight: 600; }
.btn-secondary { background: #e2e8f0; color: #4a5568; padding: 10px 20px; border-radius: 8px; font-weight: 600; }
.btn-edit { background: #ebf4ff; padding: 6px 10px; border-radius: 6px; }
.btn-delete { background: #fff5f5; padding: 6px 10px; border-radius: 6px; }
.badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge.actif   { background: #f0fff4; color: var(--success); }
.badge.inactif { background: #fff5f5; color: var(--danger); }
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 100; }
.modal { background: white; border-radius: 16px; padding: 32px; width: 480px; }
.modal h3 { font-size: 18px; font-weight: 700; margin-bottom: 20px; }
.field { margin-bottom: 16px; }
.field label { display: block; font-size: 14px; font-weight: 600; margin-bottom: 6px; }
.field input, .field textarea, .field select {
  width: 100%; padding: 10px 14px; border: 2px solid var(--border);
  border-radius: 8px; font-size: 14px; transition: border 0.2s;
}
.field input:focus, .field textarea:focus { border-color: var(--primary); }
.modal-actions { display: flex; gap: 12px; justify-content: flex-end; margin-top: 24px; }
</style>
