<template>
  <div>
    <div class="page-header">
      <h2 class="page-title">Catégories</h2>
      <button class="btn-primary" @click="openModal()">+ Ajouter</button>
    </div>

    <div class="card">
      <div class="table-wrap">
        <table>
          <thead><tr><th>Nom</th><th>Slug</th><th>Ordre</th><th>Statut</th><th></th></tr></thead>
          <tbody>
            <tr v-for="cat in categories" :key="cat.id">
              <td><strong>{{ cat.nom }}</strong></td>
              <td><code>{{ cat.slug }}</code></td>
              <td>{{ cat.ordre }}</td>
              <td><span :class="['badge', cat.actif ? 'badge--actif' : 'badge--inactif']">{{ cat.actif ? 'Actif' : 'Inactif' }}</span></td>
              <td>
                <div class="actions">
                  <button class="btn-icon" @click="openModal(cat)">✏️</button>
                  <button class="btn-icon btn-icon--danger" @click="remove(cat.id)">🗑️</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div v-if="modal" class="modal-overlay" @click.self="modal=false">
      <div class="modal">
        <div class="modal__header">
          <h3>{{ form.id ? 'Modifier' : 'Ajouter' }} une catégorie</h3>
          <button @click="modal=false" class="modal__close">✕</button>
        </div>
        <div class="field"><label>Nom</label><input v-model="form.nom" @input="autoSlug" placeholder="Ex: Parfums" /></div>
        <div class="field"><label>Slug</label><input v-model="form.slug" placeholder="Ex: parfums" /></div>
        <div class="field"><label>Description</label><textarea v-model="form.description" rows="3"></textarea></div>
        <div class="field"><label>Ordre</label><input v-model="form.ordre" type="number" /></div>
        <div class="field"><label class="checkbox-label"><input type="checkbox" v-model="form.actif" /> Actif</label></div>
        <div class="modal__actions">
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

const load = async () => { const { data } = await api.get('/categories'); categories.value = data }

const openModal = (cat = null) => {
  form.value = cat ? { ...cat } : { nom: '', slug: '', description: '', ordre: 0, actif: true }
  modal.value = true
}

const autoSlug = () => {
  if (!form.value.id) form.value.slug = form.value.nom.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '')
}

const save = async () => {
  form.value.id ? await api.put(`/categories/${form.value.id}`, form.value) : await api.post('/categories', form.value)
  modal.value = false; load()
}

const remove = async (id) => {
  if (confirm('Supprimer cette catégorie ?')) { await api.delete(`/categories/${id}`); load() }
}

onMounted(load)
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.page-title { font-size: 26px; font-weight: 700; }
.btn-primary { background: #3b82f6; color: #fff; padding: 10px 20px; border: none; border-radius: 10px; font-weight: 600; font-size: 14px; cursor: pointer; }
.btn-primary:hover { background: #2563eb; }
.btn-secondary { background: #f1f5f9; color: #475569; padding: 10px 20px; border: none; border-radius: 10px; font-weight: 600; font-size: 14px; cursor: pointer; }
.card { background: #fff; border-radius: 16px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
.table-wrap { overflow-x: auto; }
table { width: 100%; border-collapse: collapse; min-width: 400px; }
th { text-align: left; padding: 10px 12px; font-size: 12px; text-transform: uppercase; letter-spacing: 0.05em; color: #64748b; border-bottom: 2px solid #e2e8f0; }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid #f1f5f9; }
code { background: #f1f5f9; padding: 3px 8px; border-radius: 4px; font-size: 12px; }
.actions { display: flex; gap: 6px; }
.btn-icon { background: #f1f5f9; border: none; padding: 8px 10px; border-radius: 8px; cursor: pointer; }
.btn-icon:hover { background: #e2e8f0; }
.btn-icon--danger:hover { background: #fef2f2; color: #dc2626; }
.badge { padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }
.badge--actif { background: #f0fdf4; color: #15803d; }
.badge--inactif { background: #fef2f2; color: #dc2626; }
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 200; padding: 16px; }
.modal { background: #fff; border-radius: 20px; padding: 28px; width: 100%; max-width: 500px; }
.modal__header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal__header h3 { font-size: 18px; font-weight: 700; }
.modal__close { background: none; border: none; font-size: 20px; cursor: pointer; color: #94a3b8; }
.field { margin-bottom: 14px; }
.field label { display: block; font-size: 13px; font-weight: 600; color: #475569; margin-bottom: 5px; }
.field input, .field textarea { width: 100%; padding: 10px 14px; border: 2px solid #e2e8f0; border-radius: 10px; font-size: 14px; }
.field input:focus, .field textarea:focus { border-color: #3b82f6; outline: none; }
.checkbox-label { display: flex; align-items: center; gap: 8px; cursor: pointer; }
.checkbox-label input { width: auto; }
.modal__actions { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }
</style>