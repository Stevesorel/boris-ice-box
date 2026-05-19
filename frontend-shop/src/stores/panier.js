import { defineStore } from 'pinia'

export const usePanierStore = defineStore('panier', {
  state: () => ({
    items: JSON.parse(localStorage.getItem('panier') || '[]')
  }),
  getters: {
    count:     (s) => s.items.reduce((acc, i) => acc + i.quantite, 0),
    sousTotal: (s) => s.items.reduce((acc, i) => acc + i.prix * i.quantite, 0)
  },
  actions: {
    ajouter(produit, quantite = 1) {
      const exist = this.items.find(i => i.id === produit.id)
      if (exist) {
        exist.quantite += quantite
      } else {
        this.items.push({
          id:       produit.id,
          nom:      produit.nom,
          prix:     Number(produit.prix_base),
          image:    produit.image_principale,
          quantite
        })
      }
      this._save()
    },
    retirer(id) {
      this.items = this.items.filter(i => i.id !== id)
      this._save()
    },
    setQuantite(id, q) {
      const item = this.items.find(i => i.id === id)
      if (item) { item.quantite = q; this._save() }
    },
    vider() { this.items = []; this._save() },
    _save() { localStorage.setItem('panier', JSON.stringify(this.items)) }
  }
})
