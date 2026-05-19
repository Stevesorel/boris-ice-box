<template>
  <div>
    <div class="page-header">
      <h2 class="page-title">Commandes</h2>
      <div class="filters">
        <select v-model="filtre" @change="load(1)">
          <option value="">Tous les statuts</option>
          <option value="en_attente">En attente</option>
          <option value="confirmee">Confirmée</option>
          <option value="livree">Livrée</option>
          <option value="annulee">Annulée</option>
        </select>
      </div>
    </div>

    <div class="card">
      <table>
        <thead>
          <tr><th>Référence</th><th>Client</th><th>Téléphone</th><th>Zone</th><th>Total</th><th>Statut</th><th>Date</th><th>Actions</th></tr>
        </thead>
        <tbody>
          <tr v-for="c in commandes" :key="c.id">
            <td><strong>{{ c.reference }}</strong></td>
            <td>{{ c.nom_client }}</td>
            <td>{{ c.telephone }}</td>
            <td>{{ c.ZoneLivraison?.nom }}</td>
            <td><strong>{{ formatPrice(c.total) }}</strong></td>
            <td>
              <select :value="c.statut" @change="updateStatut(c.id, $event.target.value)" :class="['statut-select', c.statut]">
                <option value="en_attente">En attente</option>
                <option value="confirmee">Confirmée</option>
                <option value="livree">Livrée</option>
                <option value="annulee">Annulée</option>
              </select>
            </td>
            <td>{{ formatDate(c.createdAt) }}</td>
            <td><button class="btn-view" @click="voir(c)">👁️</button></td>
          </tr>
        </tbody>
      </table>

      <!-- Pagination -->
      <div class="pagination">
        <div class="pagination-info">
          {{ (page - 1) * limit + 1 }}–{{ Math.min(page * limit, total) }} sur {{ total }} commandes
        </div>
        <div class="pagination-btns">
          <button :disabled="page === 1" @click="load(page - 1)">← Précédent</button>
          <button
            v-for="p in pages" :key="p"
            :class="['page-btn', { active: p === page }]"
            @click="load(p)"
          >{{ p }}</button>
          <button :disabled="page === totalPages" @click="load(page + 1)">Suivant →</button>
        </div>
      </div>
    </div>

    <!-- Détail commande -->
    <div v-if="detail" class="modal-overlay" @click.self="detail=null">
      <div class="modal">
        <h3>Commande {{ detail.reference }}</h3>
        <div class="detail-info">
          <p><strong>Client :</strong> {{ detail.nom_client }}</p>
          <p><strong>Téléphone :</strong> {{ detail.telephone }}</p>
          <p><strong>Adresse :</strong> {{ detail.adresse }}</p>
          <p><strong>Zone :</strong> {{ detail.ZoneLivraison?.nom }} ({{ formatPrice(detail.ZoneLivraison?.frais) }})</p>
        </div>
        <table class="detail-table">
          <thead><tr><th>Produit</th><th>Prix</th><th>Qté</th><th>Total</th></tr></thead>
          <tbody>
            <tr v-for="d in detail.CommandeDetails" :key="d.id">
              <td>{{ d.nom_produit }}</td>
              <td>{{ formatPrice(d.prix_unitaire) }}</td>
              <td>{{ d.quantite }}</td>
              <td>{{ formatPrice(d.prix_total) }}</td>
            </tr>
          </tbody>
          <tfoot>
            <tr><td colspan="3"><strong>Total</strong></td><td><strong>{{ formatPrice(detail.total) }}</strong></td></tr>
          </tfoot>
        </table>
        <div class="modal-actions">
          <button class="btn-secondary" @click="detail=null">Fermer</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import api from '../../services/api'
                                                       //   const { on } = useSocket()

const commandes  = ref([])
const filtre     = ref('')
const detail     = ref(null)
const page       = ref(1)
const totalPages = ref(1)
const total      = ref(0)
const limit      = ref(10)


const pages = computed(() => {
  const arr = []
  for (let i = 1; i <= totalPages.value; i++) arr.push(i)
  return arr
})

const load = async (p = 1) => {
  page.value = p
  const params = { page: p, limit: limit.value }
  if (filtre.value) params.statut = filtre.value
  const { data } = await api.get('/commandes', { params })
  commandes.value  = data.commandes
  total.value      = data.total
  totalPages.value = data.pages
}


                                                              // on('commande:new', (nouvelleCommande) => {
                                                              //   // Ajouter la commande en haut de la liste
                                                              //   commandes.value.unshift(nouvelleCommande)
                                                              //   // Notification
                                                              //   toast.success(`Nouvelle commande : ${nouvelleCommande.reference}`)
                                                              // })


const updateStatut = async (id, statut) => {
  await api.patch(`/commandes/${id}/statut`, { statut })
  load(page.value)
}

const voir = async (c) => {
  const { data } = await api.get(`/commandes/${c.id}`)
  detail.value = data
}

const formatPrice = (v) => v ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '-'
const formatDate  = (d) => new Date(d).toLocaleDateString('fr-FR')



onMounted(() => load(1))
</script>

<style scoped>
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.page-title  { font-size: 24px; font-weight: 700; }
.filters select { padding: 8px 12px; border: 2px solid var(--border); border-radius: 8px; font-size: 14px; }
.card { background: white; border-radius: 12px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
table { width: 100%; border-collapse: collapse; }
th { text-align: left; padding: 10px 12px; font-size: 13px; color: #718096; border-bottom: 2px solid var(--border); }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid var(--border); }
.statut-select { padding: 4px 8px; border-radius: 6px; border: 1px solid var(--border); font-size: 13px; font-weight: 600; }
.statut-select.en_attente { background: #fff7ed; color: var(--warning); }
.statut-select.confirmee  { background: #ebf4ff; color: var(--info); }
.statut-select.livree     { background: #f0fff4; color: var(--success); }
.statut-select.annulee    { background: #fff5f5; color: var(--danger); }
.btn-view { background: #ebf4ff; padding: 6px 10px; border-radius: 6px; }

/* Pagination */
.pagination { display: flex; justify-content: space-between; align-items: center; margin-top: 20px; padding-top: 16px; border-top: 1px solid var(--border); }
.pagination-info { font-size: 13px; color: #718096; }
.pagination-btns { display: flex; gap: 6px; align-items: center; }
.pagination-btns button { padding: 6px 12px; border-radius: 6px; border: 1px solid var(--border); background: white; font-size: 13px; cursor: pointer; transition: all 0.2s; }
.pagination-btns button:hover:not(:disabled) { background: var(--primary); color: white; border-color: var(--primary); }
.pagination-btns button:disabled { opacity: 0.4; cursor: not-allowed; }
.page-btn.active { background: var(--primary); color: white; border-color: var(--primary); }

/* Modal */
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 100; }
.modal { background: white; border-radius: 16px; padding: 32px; width: 560px; max-height: 90vh; overflow-y: auto; }
.modal h3 { font-size: 18px; font-weight: 700; margin-bottom: 20px; }
.detail-info { background: #f7fafc; border-radius: 8px; padding: 16px; margin-bottom: 20px; }
.detail-info p { margin-bottom: 8px; font-size: 14px; }
.detail-table { width: 100%; border-collapse: collapse; }
.detail-table th, .detail-table td { padding: 10px 12px; font-size: 14px; border-bottom: 1px solid var(--border); text-align: left; }
.detail-table tfoot td { font-weight: 700; }
.modal-actions { display: flex; justify-content: flex-end; margin-top: 20px; }
.btn-secondary { background: #e2e8f0; color: #4a5568; padding: 10px 20px; border-radius: 8px; font-weight: 600; }
</style>
