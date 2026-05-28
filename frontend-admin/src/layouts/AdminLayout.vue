<template>
  <div class="admin-layout" :class="{ 'sidebar--open': sidebarOpen }">
    <!-- Overlay mobile -->
    <div v-if="sidebarOpen" class="sidebar-overlay" @click="sidebarOpen = false"></div>

    <!-- Sidebar -->
    <aside class="sidebar">
      <div class="sidebar__brand">
        <span class="sidebar__brand-icon">❄️</span>
        <strong>Boris IceBox</strong>
      </div>

      <nav class="sidebar__nav">
        <router-link to="/dashboard" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/></svg>
          Dashboard
        </router-link>

           <router-link to="/commandes" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 2L3 6v14a2 2 0 002 2h14a2 2 0 002-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 01-8 0"/></svg>
          Commandes
        </router-link>
        
          <router-link to="/whatsapp" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 2L3 6v14a2 2 0 002 2h14a2 2 0 002-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 01-8 0"/></svg>
          WhatsApp
        </router-link>
         











        <router-link to="/produits" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="2" y="2" width="20" height="20" rx="2"/><path d="M7 2v20M17 2v20M2 12h20"/></svg>
          Produits
        </router-link>
        <router-link to="/categories" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="2" y="2" width="20" height="8" rx="2"/><rect x="2" y="14" width="20" height="8" rx="2"/></svg>
          Catégories
        </router-link>
        <router-link to="/zones" class="sidebar__link" @click="closeSidebar">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="10" r="3"/><path d="M12 21.7C17.3 17 20 13 20 10a8 8 0 10-16 0c0 3 2.7 7 8 11.7z"/></svg>
          Zones
        </router-link>

      </nav>

      <div class="sidebar__footer">
        <div class="sidebar__user">
          <span class="sidebar__avatar">{{ auth.admin?.nom?.charAt(0) }}</span>
          <div>
            <p class="sidebar__user-name">{{ auth.admin?.nom }}</p>
            <p class="sidebar__user-role">{{ auth.admin?.role }}</p>
          </div>
        </div>
        <button @click="logout" class="sidebar__logout">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
          Déconnexion
        </button>
      </div>
    </aside>

    <!-- Main -->
    <main class="main">
      <!-- Top bar mobile -->
      <div class="topbar">
        <button class="topbar__burger" @click="sidebarOpen = !sidebarOpen">
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
        </button>
        <span class="topbar__title">Boris IceBox</span>
      </div>
      <div class="main__content">
        <router-view />
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const auth = useAuthStore()
const router = useRouter()
const sidebarOpen = ref(false)

const closeSidebar = () => { sidebarOpen.value = false }

const logout = () => {
  auth.logout()
  router.push('/login')
}
</script>

<style scoped>
.admin-layout {
  display: flex;
  min-height: 100vh;
  background: #f1f5f9;
}

/* Sidebar */
.sidebar {
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  width: 250px;
  background: #0f172a;
  color: #e2e8f0;
  display: flex;
  flex-direction: column;
  z-index: 50;
  transform: translateX(-100%);
  transition: transform 0.3s ease;
}

@media (min-width: 900px) {
  .sidebar {
    position: sticky;
    transform: translateX(0);
    height: 100vh;
  }
}

.sidebar--open .sidebar {
  transform: translateX(0);
}

.sidebar-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  z-index: 45;
}

@media (min-width: 900px) {
  .sidebar-overlay { display: none; }
}

.sidebar__brand {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 20px;
  border-bottom: 1px solid rgba(255,255,255,0.08);
  font-size: 17px;
}

.sidebar__brand-icon { font-size: 22px; }

.sidebar__nav {
  flex: 1;
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.sidebar__link {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 11px 14px;
  border-radius: 10px;
  color: #94a3b8;
  text-decoration: none;
  font-size: 14px;
  font-weight: 500;
  transition: all 0.2s;
}

.sidebar__link:hover { background: #1e293b; color: #fff; }
.sidebar__link.router-link-active { background: #3b82f6; color: #fff; }

.sidebar__footer {
  padding: 16px;
  border-top: 1px solid rgba(255,255,255,0.08);
}

.sidebar__user {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}

.sidebar__avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: #3b82f6;
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 14px;
}

.sidebar__user-name { color: #fff; font-size: 13px; font-weight: 600; }
.sidebar__user-role { color: #64748b; font-size: 11px; text-transform: capitalize; }

.sidebar__logout {
  width: 100%;
  padding: 9px;
  background: #1e293b;
  color: #94a3b8;
  border: none;
  border-radius: 8px;
  font-size: 13px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  transition: all 0.2s;
}

.sidebar__logout:hover { background: #dc2626; color: #fff; }

/* Main */
.main {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-width: 0;
}

.topbar {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 20px;
  background: #fff;
  border-bottom: 1px solid #e2e8f0;
}

@media (min-width: 900px) {
  .topbar { display: none; }
}

.topbar__burger {
  background: none;
  border: none;
  color: #334155;
  cursor: pointer;
  padding: 4px;
}

.topbar__title {
  font-weight: 700;
  font-size: 16px;
  color: #0f172a;
}

.main__content {
  flex: 1;
  padding: 24px;
}

@media (max-width: 600px) {
  .main__content { padding: 16px; }
}
</style>