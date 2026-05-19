<template>
  <div>
    <h2 class="page-title">Dashboard</h2>
    <div v-if="loading" class="loading">Chargement...</div>
    <div v-else>
      <div class="stats-grid">
        <div class="stat-card">
          <div class="stat-icon" style="background:#ebf4ff">📦</div>
          <div>
            <p class="stat-label">Total commandes</p>
            <p class="stat-value">{{ stats.commandes?.total || 0 }}</p>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#fff7ed">⏳</div>
          <div>
            <p class="stat-label">En attente</p>
            <p class="stat-value orange">{{ stats.commandes?.en_attente || 0 }}</p>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#f0fff4">✅</div>
          <div>
            <p class="stat-label">Livrées</p>
            <p class="stat-value green">{{ stats.commandes?.livrees || 0 }}</p>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#f0f4ff">👥</div>
          <div>
            <p class="stat-label">Clients</p>
            <p class="stat-value">{{ stats.clients || 0 }}</p>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#fdf2f8">🛍️</div>
          <div>
            <p class="stat-label">Produits actifs</p>
            <p class="stat-value">{{ stats.produits || 0 }}</p>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#f0fff4">💰</div>
          <div>
            <p class="stat-label">Ventes ce mois</p>
            <p class="stat-value green">{{ formatPrice(stats.ventes?.ce_mois) }}</p>
          </div>
        </div>
      </div>

      <div class="section">
        <h3>Dernières commandes</h3>
        <table>
          <thead>
            <tr>
              <th>Référence</th><th>Client</th><th>Total</th><th>Statut</th><th>Date</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="c in stats.dernieres_commandes" :key="c.id">
              <td><strong>{{ c.reference }}</strong></td>
              <td>{{ c.nom_client }}</td>
              <td>{{ formatPrice(c.total) }}</td>
              <td><span :class="['badge', c.statut]">{{ c.statut }}</span></td>
              <td>{{ formatDate(c.createdAt) }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '../../services/api'

const stats = ref({})
const loading = ref(true)

onMounted(async () => {
  const { data } = await api.get('/dashboard/stats')
  stats.value = data
  loading.value = false
})

const formatPrice = (v) => v ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '0 FCFA'
const formatDate  = (d) => new Date(d).toLocaleDateString('fr-FR')
</script>

<style scoped>
.page-title { font-size: 24px; font-weight: 700; margin-bottom: 24px; }
.loading { text-align: center; padding: 40px; color: #718096; }
.stats-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 32px; }
.stat-card {
  background: white; border-radius: 12px; padding: 20px;
  display: flex; align-items: center; gap: 16px;
  box-shadow: 0 1px 3px rgba(0,0,0,0.08);
}
.stat-icon { width: 48px; height: 48px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 22px; }
.stat-label { font-size: 13px; color: #718096; margin-bottom: 4px; }
.stat-value { font-size: 22px; font-weight: 700; }
.stat-value.green { color: var(--success); }
.stat-value.orange { color: var(--warning); }
.section { background: white; border-radius: 12px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
.section h3 { font-size: 16px; font-weight: 600; margin-bottom: 16px; }
table { width: 100%; border-collapse: collapse; }
th { text-align: left; padding: 10px 12px; font-size: 13px; color: #718096; border-bottom: 2px solid var(--border); }
td { padding: 12px; font-size: 14px; border-bottom: 1px solid var(--border); }
.badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge.en_attente { background: #fff7ed; color: var(--warning); }
.badge.confirmee  { background: #ebf4ff; color: var(--info); }
.badge.livree     { background: #f0fff4; color: var(--success); }
.badge.annulee    { background: #fff5f5; color: var(--danger); }
</style>
