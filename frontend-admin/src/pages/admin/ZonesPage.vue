<template>
  <div class="page">

    <!-- Orbs déco -->
    <div class="orb orb--1"></div>
    <div class="orb orb--2"></div>

    <!-- HEADER -->
    <div class="header">
      <div>
        <h1 class="title">🛵 Zones de livraison</h1>
        <p class="subtitle">{{ zones.length }} zone{{ zones.length !== 1 ? 's' : '' }} configurée{{ zones.length !== 1 ? 's' : '' }}</p>
      </div>
      <button class="btn-ajouter" @click="openModal()">
        + Ajouter une zone
      </button>
    </div>

    <!-- GRID -->
    <div class="grid" v-if="zones.length > 0">
      <div
        v-for="(z, i) in zones"
        :key="z.id"
        class="carte"
        :class="{ 'carte--inactive': !z.actif }"
        :style="{ animationDelay: i * 0.07 + 's' }"
      >
        <!-- badge statut -->
        <span class="carte-statut">{{ z.actif ? '✅' : '⛔' }}</span>

        <!-- emoji zone -->
        <div class="carte-emoji">{{ emojis[z.id % emojis.length] }}</div>

        <!-- nom -->
        <div class="carte-nom">{{ z.nom }}</div>

        <!-- frais -->
        <div class="carte-frais">
          <span class="frais-label">Livraison</span>
          <span class="frais-val">{{ formatPrice(z.frais) }}</span>
        </div>

        <!-- actions -->
        <div class="carte-actions">
          <button class="btn-edit" @click="openModal(z)" title="Modifier">✏️</button>
          <button class="btn-del"  @click="remove(z.id)"  title="Supprimer">🗑️</button>
        </div>
      </div>
    </div>

    <!-- VIDE -->
    <div class="vide" v-if="zones.length === 0">
      <div class="vide-emoji">🗺️</div>
      <p class="vide-titre">Aucune zone de livraison</p>
      <p class="vide-sub">Ajoutez votre première zone pour commencer les livraisons !</p>
      <button class="btn-ajouter btn-ajouter--sm" @click="openModal()">+ Ajouter une zone</button>
    </div>

    <!-- MODAL -->
    <Transition name="pop">
      <div v-if="modal" class="overlay" @click.self="modal = false">
        <div class="modal">

          <div class="modal-titre">
            {{ form.id ? '✏️ Modifier la zone' : '✨ Nouvelle zone de livraison' }}
          </div>

          <div class="champ">
            <label>📍 Nom de la zone</label>
            <input v-model="form.nom" placeholder="Ex : Yaoundé Centre" />
          </div>

          <div class="champ">
            <label>💰 Frais de livraison (FCFA)</label>
            <input v-model="form.frais" type="number" placeholder="Ex : 1000" />
            <span class="champ-hint">Montant payé par le client à la livraison</span>
          </div>

          <div class="champ">
            <label>Statut</label>
            <label class="toggle">
              <input type="checkbox" v-model="form.actif" />
              <span class="toggle-piste">
                <span class="toggle-rond"></span>
              </span>
              <span class="toggle-texte">{{ form.actif ? '✅ Zone active' : '⛔ Zone inactive' }}</span>
            </label>
          </div>

          <div class="modal-actions">
            <button class="btn-annuler" @click="modal = false">Annuler</button>
            <button class="btn-sauver" @click="save">
              {{ form.id ? '💾 Enregistrer' : '✨ Créer la zone' }}
            </button>
          </div>

        </div>
      </div>
    </Transition>

  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '../../services/api'

const zones  = ref([])
const modal  = ref(false)
const form   = ref({})

const emojis = ['🏙️','🌆','🏘️','🌍','🏠','🏢','🌇','🏡','🗺️','🌃']

const load = async () => {
  const { data } = await api.get('/zones')
  zones.value = data
}

const openModal = (z = null) => {
  form.value = z ? { ...z } : { nom: '', frais: '', actif: true }
  modal.value = true
}

const save = async () => {
  form.value.id
    ? await api.put(`/zones/${form.value.id}`, form.value)
    : await api.post('/zones', form.value)
  modal.value = false
  load()
}

const remove = async (id) => {
  if (confirm('Voulez-vous vraiment supprimer cette zone ?')) {
    await api.delete(`/zones/${id}`)
    load()
  }
}

const formatPrice = (v) => `${Number(v).toLocaleString('fr-FR')} FCFA`

onMounted(load)
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&display=swap');

/* ── BASE ──────────────────────────────────── */
.page {
  font-family: 'Nunito', sans-serif;
  background: #f5f0eb;
  min-height: 100vh;
  padding: 32px 24px 60px;
  max-width: 1200px;
  position: relative;
  overflow-x: hidden;
}

/* ── ORBS ──────────────────────────────────── */
.orb {
  position: fixed;
  border-radius: 50%;
  filter: blur(70px);
  pointer-events: none;
  z-index: 0;
}
.orb--1 {
  width: 350px; height: 350px;
  background: radial-gradient(circle, rgba(255,107,53,0.12) 0%, transparent 70%);
  top: -80px; right: -60px;
}
.orb--2 {
  width: 260px; height: 260px;
  background: radial-gradient(circle, rgba(255,160,100,0.09) 0%, transparent 70%);
  bottom: 60px; left: -40px;
}

/* ── HEADER ──────────────────────────────────── */
.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 16px;
  margin-bottom: 32px;
  position: relative;
  z-index: 1;
}

.title {
  font-size: 32px;
  font-weight: 900;
  color: #1a1a2e;
  margin: 0 0 4px;
  letter-spacing: -0.5px;
}

.subtitle {
  font-size: 15px;
  color: #7c7c8a;
  font-weight: 600;
  margin: 0;
}

/* ── BOUTON AJOUTER ──────────────────────────────────── */
.btn-ajouter {
  background: #ff6b35;
  color: white;
  border: none;
  padding: 16px 28px;
  border-radius: 16px;
  font-family: 'Nunito', sans-serif;
  font-size: 16px;
  font-weight: 800;
  cursor: pointer;
  box-shadow: 0 6px 20px rgba(255,107,53,0.35);
  transition: transform 0.18s, box-shadow 0.18s;
  white-space: nowrap;
  position: relative;
  z-index: 1;
}
.btn-ajouter:hover {
  transform: translateY(-3px) scale(1.02);
  box-shadow: 0 10px 28px rgba(255,107,53,0.45);
}
.btn-ajouter:active { transform: translateY(0) scale(0.98); }
.btn-ajouter--sm { padding: 13px 22px; font-size: 14px; margin-top: 20px; }

/* ── GRID ──────────────────────────────────── */
.grid {
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  gap: 16px;
  position: relative;
  z-index: 1;
}

/* ── CARTE ──────────────────────────────────── */
.carte {
  background: #ffffff;
  border-radius: 20px;
  padding: 20px 14px 16px;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  gap: 8px;
  position: relative;
  box-shadow: 0 2px 10px rgba(0,0,0,0.06);
  border: 2.5px solid transparent;
  transition: transform 0.22s cubic-bezier(0.34,1.56,0.64,1),
              box-shadow 0.22s ease,
              border-color 0.22s ease;
  animation: entrer 0.4s ease both;
}

@keyframes entrer {
  from { opacity: 0; transform: translateY(16px) scale(0.95); }
  to   { opacity: 1; transform: translateY(0)    scale(1); }
}

.carte:hover {
  transform: translateY(-5px) scale(1.03);
  box-shadow: 0 12px 32px rgba(255,107,53,0.16);
  border-color: #ff6b35;
}

.carte--inactive {
  opacity: 0.5;
  filter: grayscale(40%);
}

/* badge statut coin */
.carte-statut {
  position: absolute;
  top: 10px;
  right: 10px;
  font-size: 14px;
  line-height: 1;
}

/* emoji */
.carte-emoji {
  font-size: 34px;
  width: 64px;
  height: 64px;
  background: #fff5f0;
  border-radius: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 3px 10px rgba(255,107,53,0.14);
  transition: transform 0.22s cubic-bezier(0.34,1.56,0.64,1);
  margin-bottom: 2px;
}
.carte:hover .carte-emoji {
  transform: scale(1.18) rotate(-8deg);
}

/* nom */
.carte-nom {
  font-size: 14px;
  font-weight: 800;
  color: #1a1a2e;
  line-height: 1.2;
  word-break: break-word;
}

/* frais */
.carte-frais {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1px;
  background: #fff8f5;
  border-radius: 10px;
  padding: 6px 10px;
  width: 100%;
}

.frais-label {
  font-size: 10px;
  font-weight: 700;
  color: #b0b0c0;
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

.frais-val {
  font-size: 13px;
  font-weight: 900;
  color: #ff6b35;
  white-space: nowrap;
}

/* actions */
.carte-actions {
  display: flex;
  gap: 6px;
  margin-top: 4px;
}

.btn-edit,
.btn-del {
  border: none;
  border-radius: 9px;
  width: 34px;
  height: 34px;
  font-size: 15px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: transform 0.18s, background 0.18s;
}
.btn-edit { background: #f0f4ff; }
.btn-edit:hover { background: #dce4ff; transform: scale(1.12); }
.btn-del  { background: #fff0f0; }
.btn-del:hover  { background: #ffe0e0; transform: scale(1.12); }

/* ── VIDE ──────────────────────────────────── */
.vide {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  padding: 64px 20px;
  position: relative;
  z-index: 1;
}
.vide-emoji  { font-size: 60px; margin-bottom: 16px; }
.vide-titre  { font-size: 22px; font-weight: 800; color: #1a1a2e; margin: 0 0 8px; }
.vide-sub    { font-size: 15px; color: #7c7c8a; font-weight: 600; margin: 0; }

/* ── OVERLAY ──────────────────────────────────── */
.overlay {
  position: fixed;
  inset: 0;
  background: rgba(26,26,46,0.45);
  backdrop-filter: blur(5px);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 500;
  padding: 20px;
}

/* ── MODAL ──────────────────────────────────── */
.modal {
  background: #ffffff;
  border-radius: 26px;
  padding: 32px 30px 28px;
  width: 100%;
  max-width: 440px;
  box-shadow: 0 24px 64px rgba(0,0,0,0.18);
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.modal-titre {
  font-size: 22px;
  font-weight: 900;
  color: #1a1a2e;
  line-height: 1.2;
}

/* ── CHAMPS ──────────────────────────────────── */
.champ {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.champ label {
  font-size: 14px;
  font-weight: 800;
  color: #1a1a2e;
}

.champ input {
  padding: 13px 16px;
  border: 2.5px solid #e8e8f0;
  border-radius: 14px;
  font-family: 'Nunito', sans-serif;
  font-size: 15px;
  font-weight: 600;
  color: #1a1a2e;
  background: #fafafa;
  transition: border-color 0.2s, box-shadow 0.2s;
  width: 100%;
  box-sizing: border-box;
}
.champ input:focus {
  border-color: #ff6b35;
  box-shadow: 0 0 0 4px rgba(255,107,53,0.12);
  outline: none;
  background: #fff;
}
.champ input::placeholder { color: #c0c0cc; font-weight: 600; }

.champ-hint {
  font-size: 12px;
  color: #a0a0b0;
  font-weight: 600;
  padding-left: 4px;
}

/* ── TOGGLE ──────────────────────────────────── */
.toggle {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  user-select: none;
  margin-top: 2px;
}
.toggle input { display: none; }

.toggle-piste {
  width: 50px;
  height: 28px;
  background: #ddd;
  border-radius: 14px;
  position: relative;
  flex-shrink: 0;
  transition: background 0.3s;
}
.toggle input:checked ~ .toggle-piste { background: #2db84b; }

.toggle-rond {
  position: absolute;
  top: 4px; left: 4px;
  width: 20px; height: 20px;
  background: white;
  border-radius: 50%;
  box-shadow: 0 1px 5px rgba(0,0,0,0.2);
  transition: transform 0.3s cubic-bezier(0.34,1.56,0.64,1);
}
.toggle input:checked ~ .toggle-piste .toggle-rond { transform: translateX(22px); }

.toggle-texte {
  font-size: 14px;
  font-weight: 700;
  color: #1a1a2e;
}

/* ── BOUTONS MODAL ──────────────────────────────────── */
.modal-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 4px;
}

.btn-annuler {
  padding: 13px 22px;
  border-radius: 14px;
  border: 2.5px solid #e8e8f0;
  background: white;
  color: #7c7c8a;
  font-family: 'Nunito', sans-serif;
  font-size: 15px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.18s;
}
.btn-annuler:hover { background: #f5f5fa; border-color: #ccc; }

.btn-sauver {
  padding: 13px 26px;
  border-radius: 14px;
  border: none;
  background: #ff6b35;
  color: white;
  font-family: 'Nunito', sans-serif;
  font-size: 15px;
  font-weight: 800;
  cursor: pointer;
  box-shadow: 0 4px 16px rgba(255,107,53,0.35);
  transition: transform 0.18s, box-shadow 0.18s;
}
.btn-sauver:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 22px rgba(255,107,53,0.45);
}
.btn-sauver:active { transform: translateY(0); }

/* ── ANIMATION MODAL ──────────────────────────────────── */
.pop-enter-active { transition: all 0.32s cubic-bezier(0.34,1.5,0.64,1); }
.pop-leave-active { transition: all 0.2s ease; }
.pop-enter-from, .pop-leave-to { opacity: 0; }
.pop-enter-from .modal { transform: scale(0.88) translateY(20px); }
.pop-leave-to .modal   { transform: scale(0.94); }

/* ── RESPONSIVE ──────────────────────────────────── */
@media (max-width: 1100px) {
  .grid { grid-template-columns: repeat(4, 1fr); }
}

@media (max-width: 760px) {
  .page { padding: 20px 14px 48px; }
  .title { font-size: 26px; }
  .grid { grid-template-columns: repeat(3, 1fr); gap: 12px; }
}

@media (max-width: 500px) {
  .grid { grid-template-columns: repeat(2, 1fr); gap: 10px; }
  .carte { padding: 16px 10px 12px; }
  .carte-emoji { width: 52px; height: 52px; font-size: 26px; }
  .carte-nom { font-size: 12px; }
  .frais-val { font-size: 11px; }
  .btn-edit, .btn-del { width: 30px; height: 30px; font-size: 13px; }
  .header { flex-direction: column; align-items: flex-start; }
  .modal { padding: 24px 18px 20px; }
}
</style>