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
      { path: '/:pathMatch(.*)*', component: () => import('../pages/NotFoundPage.vue') }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior(to, from, savedPosition) {
    // Si le navigateur a sauvegardé une position (bouton back/forward)
    if (savedPosition) return savedPosition
    // Si on reste sur la même page (changement de query), ne pas scroller
    if (to.path === from.path) return
    // Sinon, remonter en haut
    return { top: 0 }
  }
})

export default router