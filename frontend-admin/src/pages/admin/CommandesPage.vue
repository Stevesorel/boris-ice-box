<template>
  <div>
    <div class="page-header">
      <h2 class="page-title">Commandes</h2>
      <select v-model="filtre" @change="load(1)" class="filter-select">
        <option value="">Tous les statuts</option>
        <option value="en_attente">En attente</option>
        <option value="confirmee">Confirmée</option>
        <option value="livree">Livrée</option>
        <option value="annulee">Annulée</option>
      </select>
    </div>

    <div class="card">
      <div class="table-wrap">
        <table>
          <thead>
            <tr><th>Référence</th><th>Client</th><th>Téléphone</th><th>Zone</th><th>Total</th><th>Statut</th><th>Date</th><th></th></tr>
          </thead>
          <tbody>
            <tr v-for="c in commandes" :key="c.id">
              <td><strong>{{ c.reference }}</strong></td>
              <td>{{ c.nom_client }}</td>
              <td>{{ c.telephone }}</td>
              <td>{{ c.ZoneLivraison?.nom || '-' }}</td>
              <td><strong>{{ formatPrice(c.total) }}</strong></td>
              <td>
                <select :value="c.statut" @change="updateStatut(c.id, $event.target.value)" :class="['badge-select', c.statut]">
                  <option value="en_attente">En attente</option>
                  <option value="confirmee">Confirmée</option>
                  <option value="livree">Livrée</option>
                  <option value="annulee">Annulée</option>
                </select>
              </td>
              <td class="text-muted">{{ formatDate(c.createdAt) }}</td>
              <td><button class="btn-icon" @click="voir(c)">👁️</button></td>
            </tr>
          </tbody>
        </table>
      </div>

      <div class="pagination" v-if="totalPages > 1">
        <span class="pagination-info">{{ (page - 1) * limit + 1 }}–{{ Math.min(page * limit, total) }} sur {{ total }}</span>
        <div class="pagination-btns">
          <button :disabled="page === 1" @click="load(page - 1)">←</button>
          <button v-for="p in pages" :key="p" :class="{ active: p === page }" @click="load(p)">{{ p }}</button>
          <button :disabled="page === totalPages" @click="load(page + 1)">→</button>
        </div>
      </div>
    </div>

    <!-- Modal -->
    <div v-if="detail" class="modal-overlay" @click.self="detail=null">
      <div class="modal">
        <div class="modal__header">
          <h3>Commande {{ detail.reference }}</h3>
          <button @click="detail=null" class="modal__close">✕</button>
        </div>
        <div class="detail-info">
          <div><strong>Client :</strong> {{ detail.nom_client }}</div>
          <div><strong>Téléphone :</strong> {{ detail.telephone }}</div>
          <div><strong>Adresse :</strong> {{ detail.adresse }}</div>
          <div><strong>Zone :</strong> {{ detail.ZoneLivraison?.nom }} ({{ formatPrice(detail.ZoneLivraison?.frais) }})</div>
        </div>
        <table class="detail-table">
          <thead><tr><th>Produit</th><th>Prix</th><th>Qté</th><th>Total</th></tr></thead>
          <tbody>
            <tr v-for="d in detail.CommandeDetails" :key="d.id">
              <td>
                {{ d.nom_produit }}
                <div v-if="d.personnalisation" class="perso-badge">🎨 {{ d.personnalisation }}</div>
              </td>
              <td>{{ formatPrice(d.prix_unitaire) }}</td>
              <td>{{ d.quantite }}</td>
              <td>{{ formatPrice(d.prix_total) }}</td>
            </tr>
          </tbody>
          <tfoot>
            <tr><td colspan="3"><strong>Total</strong></td><td><strong>{{ formatPrice(detail.total) }}</strong></td></tr>
          </tfoot>
        </table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api from '../../services/api'

const commandes = ref([])
const filtre = ref('')
const detail = ref(null)
const page = ref(1)
const totalPages = ref(1)
const total = ref(0)
const limit = ref(10)

const pages = computed(() => Array.from({ length: totalPages.value }, (_, i) => i + 1))

const load = async (p = 1) => {
  page.value = p
  const params = { page: p, limit: limit.value }
  if (filtre.value) params.statut = filtre.value
  const { data } = await api.get('/commandes', { params })
  commandes.value = data.commandes
  total.value = data.total
  totalPages.value = data.pages
}

const updateStatut = async (id, statut) => {
  await api.patch(`/commandes/${id}/statut`, { statut })
  load(page.value)
}

const voir = async (c) => {
  const { data } = await api.get(`/commandes/${c.id}`)
  detail.value = data
}

const formatPrice = (v) => v ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '-'
const formatDate = (d) => new Date(d).toLocaleDateString('fr-FR')

onMounted(() => load(1))
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; flex-wrap: wrap; gap: 12px; }
.page-title { font-size: 26px; font-weight: 700; }
.filter-select { padding: 9px 14px; border: 2px solid #e2e8f0; border-radius: 10px; font-size: 14px; background: #fff; }
.card { background: #fff; border-radius: 16px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
.table-wrap { overflow-x: auto; }
table { width: 100%; border-collapse: collapse; min-width: 700px; }
th { text-align: left; padding: 10px 12px; font-size: 12px; text-transform: uppercase; letter-spacing: 0.05em; color: #64748b; border-bottom: 2px solid #e2e8f0; }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid #f1f5f9; }
.text-muted { color: #94a3b8; font-size: 13px; }
.badge-select { padding: 5px 10px; border-radius: 8px; border: 1px solid #e2e8f0; font-size: 12px; font-weight: 600; }
.badge-select.en_attente { background: #fff7ed; color: #c2410c; }
.badge-select.confirmee { background: #eff6ff; color: #1d4ed8; }
.badge-select.livree { background: #f0fdf4; color: #15803d; }
.badge-select.annulee { background: #fef2f2; color: #dc2626; }
.btn-icon { background: #f1f5f9; border: none; padding: 8px 10px; border-radius: 8px; cursor: pointer; transition: background 0.2s; }
.btn-icon:hover { background: #e2e8f0; }

.pagination { display: flex; justify-content: space-between; align-items: center; margin-top: 20px; padding-top: 16px; border-top: 1px solid #e2e8f0; flex-wrap: wrap; gap: 10px; }
.pagination-info { font-size: 13px; color: #64748b; }
.pagination-btns { display: flex; gap: 6px; }
.pagination-btns button { padding: 7px 12px; border-radius: 8px; border: 1px solid #e2e8f0; background: #fff; font-size: 13px; cursor: pointer; transition: all 0.2s; }
.pagination-btns button:hover:not(:disabled) { background: #3b82f6; color: #fff; border-color: #3b82f6; }
.pagination-btns button:disabled { opacity: 0.4; cursor: not-allowed; }
.pagination-btns button.active { background: #3b82f6; color: #fff; border-color: #3b82f6; }

.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 200; padding: 16px; }
.modal { background: #fff; border-radius: 20px; padding: 28px; width: 100%; max-width: 600px; max-height: 90vh; overflow-y: auto; }
.modal__header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal__header h3 { font-size: 18px; font-weight: 700; }
.modal__close { background: none; border: none; font-size: 20px; cursor: pointer; color: #94a3b8; }
.detail-info { background: #f8fafc; border-radius: 12px; padding: 16px; margin-bottom: 20px; display: flex; flex-direction: column; gap: 8px; font-size: 14px; }
.detail-table { width: 100%; border-collapse: collapse; }
.detail-table th, .detail-table td { padding: 10px 12px; font-size: 14px; border-bottom: 1px solid #e2e8f0; text-align: left; }
.detail-table tfoot td { font-weight: 700; }
.perso-badge { margin-top: 4px; padding: 4px 10px; background: #fef3c7; border-radius: 6px; font-size: 12px; color: #92400e; display: inline-block; }
</style>