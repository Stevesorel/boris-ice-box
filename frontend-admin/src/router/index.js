import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const routes = [
  { path: '/login', component: () => import('../pages/LoginPage.vue') },
  {
    path: '/',
    component: () => import('../layouts/AdminLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      { path: '',          redirect: '/dashboard' },
      { path: 'dashboard', component: () => import('../pages/admin/DashboardPage.vue') },
      { path: 'categories',component: () => import('../pages/admin/CategoriesPage.vue') },
      { path: 'produits',  component: () => import('../pages/admin/ProduitsPage.vue') },
      { path: 'commandes', component: () => import('../pages/admin/CommandesPage.vue') },
      { path: 'zones',     component: () => import('../pages/admin/ZonesPage.vue') },
      { path: 'whatsapp', component: () => import('../pages/admin/WhatsappCommandesPage.vue') }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({ history: createWebHistory(), routes })

router.beforeEach((to) => {
  const auth = useAuthStore()
  if (to.meta.requiresAuth && !auth.isAuthenticated) return '/login'
  if (to.path === '/login' && auth.isAuthenticated) return '/dashboard'
})

export default router
