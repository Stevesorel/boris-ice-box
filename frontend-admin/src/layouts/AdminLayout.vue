<template>
  <div class="layout">
    <aside class="sidebar">
      <div class="sidebar-logo">
        <span>📦</span>
        <strong>Boris iBOX</strong>
      </div>
      <nav>
        <router-link to="/dashboard">  <span>📊</span> Dashboard  </router-link>
        <router-link to="/commandes">  <span>🛒</span> Commandes  </router-link>
        <router-link to="/produits">   <span>📦</span> Produits   </router-link>
        <router-link to="/categories"> <span>🏷️</span> Catégories </router-link>
        <router-link to="/zones">      <span>🚚</span> Zones      </router-link>
      </nav>
      <div class="sidebar-footer">
        <div class="admin-info">
          <span class="avatar">{{ auth.admin?.nom?.charAt(0) }}</span>
          <div>
            <p class="admin-nom">{{ auth.admin?.nom }}</p>
            <p class="admin-role">{{ auth.admin?.role }}</p>
          </div>
        </div>
        <button @click="logout" class="logout-btn">Déconnexion</button>
      </div>
    </aside>
    <main class="content">
      <router-view />
    </main>
  </div>
</template>

<script setup>
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const auth = useAuthStore()
const router = useRouter()

const logout = () => {
  auth.logout()
  router.push('/login')
}
</script>

<style scoped>
.layout { display: flex; min-height: 100vh; }
.sidebar {
  width: 240px; background: var(--sidebar-bg);
  display: flex; flex-direction: column;
  position: fixed; height: 100vh; left: 0; top: 0;
}
.sidebar-logo {
  padding: 24px 20px; display: flex; align-items: center;
  gap: 10px; border-bottom: 1px solid #2d2d4e;
  font-size: 18px; font-weight: 700; color: white;
}
nav { flex: 1; padding: 16px 0; }
nav a {
  display: flex; align-items: center; gap: 12px;
  padding: 12px 20px; color: var(--sidebar-text);
  font-size: 15px; transition: all 0.2s;
}
nav a:hover { background: #2d2d4e; color: white; }
nav a.router-link-active {
  background: var(--primary); color: white;
  border-right: 3px solid white;
}
.sidebar-footer { padding: 16px 20px; border-top: 1px solid #2d2d4e; }
.admin-info { display: flex; align-items: center; gap: 10px; margin-bottom: 12px; }
.avatar {
  width: 36px; height: 36px; border-radius: 50%;
  background: var(--primary); color: white;
  display: flex; align-items: center; justify-content: center;
  font-weight: 700;
}
.admin-nom { color: white; font-size: 14px; font-weight: 600; }
.admin-role { color: var(--sidebar-text); font-size: 12px; }
.logout-btn {
  width: 100%; padding: 8px; background: #2d2d4e;
  color: var(--sidebar-text); border-radius: 6px; font-size: 14px;
  transition: all 0.2s;
}
.logout-btn:hover { background: var(--danger); color: white; }
.content { margin-left: 240px; flex: 1; padding: 32px; }
</style>
