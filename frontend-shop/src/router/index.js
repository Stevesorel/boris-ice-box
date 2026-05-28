import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/',
    component: () => import('../layouts/ShopLayout.vue'),
    children: [
      { path: '',           component: () => import('../pages/AccueilPage.vue') },
      { path: 'boutique',   component: () => import('../pages/BoutiquePage.vue') },
      { path: 'produit/:slug', component: () => import('../pages/ProduitPage.vue') },
      { path: 'panier',     component: () => import('../pages/PanierPage.vue') },
      { path: 'commande',   component: () => import('../pages/CommandePage.vue') },
      { path: 'merci',      component: () => import('../pages/MerciPage.vue') },
      { path: 'suivi', component: () => import('../pages/SuiviPage.vue') },
      { path: '/:pathMatch(.*)*', component: () => import('../pages/NotFoundPage.vue') },
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition
    if (to.path === from.path) return
    return { top: 0 }
  }
})

// 🔥 Google Analytics - tracking des pages
router.afterEach((to) => {
  if (typeof window !== 'undefined' && window.gtag) {
    window.gtag('config', 'G-KCP96L6QLE', {
      page_path: to.fullPath,
      page_title: document.title
    })
  }
})

export default router