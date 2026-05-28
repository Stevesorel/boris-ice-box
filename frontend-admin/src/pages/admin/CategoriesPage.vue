<template>
  <div class="page">

    <!-- HEADER -->
    <div class="header">
      <div>
        <h1 class="title">📦 Catégories</h1>
        <p class="subtitle">Les grandes familles de produits du magasin</p>
      </div>
      <button class="btn-ajouter" @click="openModal()">
        + Ajouter une catégorie
      </button>
    </div>

    <!-- GRID -->
    <div class="grid" v-if="categories.length > 0">
      <div
        v-for="(cat, i) in categories"
        :key="cat.id"
        class="carte"
        :class="{ 'carte--inactive': !cat.actif }"
        :style="{ animationDelay: i * 0.06 + 's' }"
      >
        <!-- Statut en badge coin -->
        <span class="carte-statut" :class="cat.actif ? 'carte-statut--actif' : 'carte-statut--inactif'">
          {{ cat.actif ? '✅' : '⛔' }}
        </span>

        <!-- Emoji -->
        <div class="carte-emoji">{{ emojis[cat.id % emojis.length] }}</div>

        <!-- Nom -->
        <div class="carte-nom">{{ cat.nom }}</div>

        <!-- Slug -->
        <div class="carte-slug">/{{ cat.slug }}</div>

        <!-- Actions -->
        <div class="carte-actions">
          <button class="btn-edit" @click="openModal(cat)" title="Modifier">✏️</button>
          <button class="btn-del"  @click="remove(cat.id)"  title="Supprimer">🗑️</button>
        </div>
      </div>
    </div>

    <!-- VIDE -->
    <div class="vide" v-if="categories.length === 0">
      <div class="vide-emoji">📭</div>
      <p class="vide-titre">Pas encore de catégorie</p>
      <p class="vide-sub">Cliquez sur le bouton ci-dessus pour en ajouter une !</p>
    </div>

    <!-- MODAL -->
    <Transition name="pop">
      <div v-if="modal" class="overlay" @click.self="modal = false">
        <div class="modal">

          <div class="modal-titre">
            {{ form.id ? '✏️ Modifier la catégorie' : '✨ Nouvelle catégorie' }}
          </div>

          <div class="champ">
            <label>Nom de la catégorie</label>
            <input v-model="form.nom" @input="autoSlug" placeholder="Ex : Parfums" />
          </div>

          <div class="champ">
            <label>Lien URL (slug)</label>
            <input v-model="form.slug" placeholder="Ex : parfums" />
            <span class="champ-hint">Ce texte apparaît dans l'adresse du site</span>
          </div>

          <div class="champ">
            <label>Description <span class="optionnel">(facultatif)</span></label>
            <textarea v-model="form.description" rows="3" placeholder="Décrivez cette catégorie en quelques mots..."></textarea>
          </div>

          <div class="champ champ-row">
            <div class="champ-mini">
              <label>Ordre</label>
              <input v-model="form.ordre" type="number" placeholder="0" />
            </div>

            <div class="champ-mini">
              <label>Statut</label>
              <label class="toggle">
                <input type="checkbox" v-model="form.actif" />
                <span class="toggle-piste">
                  <span class="toggle-rond"></span>
                </span>
                <span class="toggle-texte">{{ form.actif ? '✅ Actif' : '⛔ Inactif' }}</span>
              </label>
            </div>
          </div>

          <div class="modal-actions">
            <button class="btn-annuler" @click="modal = false">Annuler</button>
            <button class="btn-sauver" @click="save">
              {{ form.id ? '💾 Enregistrer' : '✨ Créer' }}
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

const categories = ref([])
const modal = ref(false)
const form = ref({})

const emojis = ['📱','💍','👜','🌸','👟','⌚','💄','🎁','🕶️','👗']

const load = async () => {
  const { data } = await api.get('/categories')
  categories.value = data
}

const openModal = (cat = null) => {
  form.value = cat
    ? { ...cat }
    : { nom: '', slug: '', description: '', ordre: 0, actif: true }
  modal.value = true
}

const autoSlug = () => {
  if (!form.value.id)
    form.value.slug = form.value.nom
      .toLowerCase()
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/\s+/g, '-')
      .replace(/[^a-z0-9-]/g, '')
}

const save = async () => {
  form.value.id
    ? await api.put(`/categories/${form.value.id}`, form.value)
    : await api.post('/categories', form.value)
  modal.value = false
  load()
}

const remove = async (id) => {
  if (confirm('Voulez-vous vraiment supprimer cette catégorie ?')) {
    await api.delete(`/categories/${id}`)
    load()
  }
}

onMounted(load)
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&display=swap');

/* ── BASE ─────────────────────────────────────── */
.page {
  font-family: 'Nunito', sans-serif;
  background: #f5f0eb;
  min-height: 100vh;
  padding: 32px 24px 60px;
  max-width: 900px;
}

/* ── HEADER ─────────────────────────────────────── */
.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 16px;
  margin-bottom: 32px;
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
  margin: 0;
  font-weight: 600;
}

/* ── BOUTON AJOUTER ─────────────────────────────────────── */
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
  box-shadow: 0 6px 20px rgba(255, 107, 53, 0.35);
  transition: transform 0.18s, box-shadow 0.18s;
  white-space: nowrap;
}

.btn-ajouter:hover {
  transform: translateY(-3px) scale(1.02);
  box-shadow: 0 10px 28px rgba(255, 107, 53, 0.45);
}

.btn-ajouter:active {
  transform: translateY(0) scale(0.98);
}

/* ── GRID ─────────────────────────────────────── */
.grid {
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  gap: 16px;
}

/* ── CARTE ─────────────────────────────────────── */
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
  cursor: default;
}

@keyframes entrer {
  from { opacity: 0; transform: translateY(16px) scale(0.95); }
  to   { opacity: 1; transform: translateY(0)   scale(1); }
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

/* ── BADGE STATUT coin haut-droit ─── */
.carte-statut {
  position: absolute;
  top: 10px;
  right: 10px;
  font-size: 14px;
  line-height: 1;
}

/* ── EMOJI ─────────────────────────────────────── */
.carte-emoji {
  font-size: 36px;
  width: 66px;
  height: 66px;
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

/* ── NOM ─────────────────────────────────────── */
.carte-nom {
  font-size: 14px;
  font-weight: 800;
  color: #1a1a2e;
  line-height: 1.2;
  word-break: break-word;
}

/* ── SLUG ─────────────────────────────────────── */
.carte-slug {
  font-size: 10px;
  color: #b0b0c0;
  font-weight: 600;
  background: #f5f5fa;
  padding: 2px 8px;
  border-radius: 5px;
  font-family: monospace;
  max-width: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ── ACTIONS ─────────────────────────────────────── */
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

.btn-edit {
  background: #f0f4ff;
}
.btn-edit:hover {
  background: #dce4ff;
  transform: scale(1.12);
}

.btn-del {
  background: #fff0f0;
}
.btn-del:hover {
  background: #ffe0e0;
  transform: scale(1.12);
}

/* ── VIDE ─────────────────────────────────────── */
.vide {
  text-align: center;
  padding: 64px 20px;
}

.vide-emoji {
  font-size: 60px;
  margin-bottom: 16px;
}

.vide-titre {
  font-size: 22px;
  font-weight: 800;
  color: #1a1a2e;
  margin: 0 0 8px;
}

.vide-sub {
  font-size: 15px;
  color: #7c7c8a;
  font-weight: 600;
  margin: 0;
}

/* ── OVERLAY ─────────────────────────────────────── */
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

/* ── MODAL ─────────────────────────────────────── */
.modal {
  background: #ffffff;
  border-radius: 26px;
  padding: 32px 30px 28px;
  width: 100%;
  max-width: 500px;
  max-height: 92vh;
  overflow-y: auto;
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

/* ── CHAMPS ─────────────────────────────────────── */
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

.optionnel {
  font-size: 12px;
  font-weight: 600;
  color: #a0a0b0;
}

.champ input,
.champ textarea {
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

.champ input:focus,
.champ textarea:focus {
  border-color: #ff6b35;
  box-shadow: 0 0 0 4px rgba(255,107,53,0.12);
  outline: none;
  background: #fff;
}

.champ input::placeholder,
.champ textarea::placeholder {
  color: #c0c0cc;
  font-weight: 600;
}

.champ-hint {
  font-size: 12px;
  color: #a0a0b0;
  font-weight: 600;
  padding-left: 4px;
}

.champ-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 14px;
}

.champ-mini { display: flex; flex-direction: column; gap: 8px; }
.champ-mini label { font-size: 14px; font-weight: 800; color: #1a1a2e; }

/* ── TOGGLE ─────────────────────────────────────── */
.toggle {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  user-select: none;
  margin-top: 4px;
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
  transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.toggle input:checked ~ .toggle-piste .toggle-rond {
  transform: translateX(22px);
}

.toggle-texte {
  font-size: 14px;
  font-weight: 700;
  color: #1a1a2e;
}

/* ── BOUTONS MODAL ─────────────────────────────────────── */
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

.btn-annuler:hover {
  background: #f5f5fa;
  border-color: #ccc;
}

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

/* ── ANIMATION MODAL ─────────────────────────────────────── */
.pop-enter-active { transition: all 0.32s cubic-bezier(0.34, 1.5, 0.64, 1); }
.pop-leave-active { transition: all 0.2s ease; }
.pop-enter-from   { opacity: 0; }
.pop-leave-to     { opacity: 0; }
.pop-enter-from .modal { transform: scale(0.88) translateY(20px); }
.pop-leave-to .modal   { transform: scale(0.94); }

/* ── RESPONSIVE ─────────────────────────────────────── */
@media (max-width: 1100px) {
  .grid { grid-template-columns: repeat(4, 1fr); }
}

@media (max-width: 760px) {
  .page { padding: 20px 14px 48px; }
  .title { font-size: 26px; }
  .grid { grid-template-columns: repeat(3, 1fr); gap: 12px; }
  .champ-row { grid-template-columns: 1fr; }
  .modal { padding: 24px 20px 22px; }
}

@media (max-width: 500px) {
  .grid { grid-template-columns: repeat(2, 1fr); gap: 10px; }
  .carte { padding: 16px 10px 12px; }
  .carte-emoji { width: 54px; height: 54px; font-size: 28px; border-radius: 14px; }
  .carte-nom { font-size: 13px; }
  .btn-edit, .btn-del { width: 30px; height: 30px; font-size: 13px; }
}
</style>