import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:5000/api',
  timeout: 10000
})

api.interceptors.request.use(config => {
  const token = localStorage.getItem('token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(
  res => res,
  err => {
    // Import dynamique pour éviter la dépendance circulaire
    import('../stores/toast').then(({ useToastStore }) => {
      const toast = useToastStore()

      if (!err.response) {
        // Pas de réponse = réseau coupé ou serveur down
        toast.error('Serveur inaccessible. Vérifiez votre connexion.', 6000)
        return
      }

      const status = err.response?.status
      const msg    = err.response?.data?.message || ''

      if (status === 401) {
        localStorage.removeItem('token')
        toast.warning('Session expirée. Veuillez vous reconnecter.')
        window.location.href = '/login'
      } else if (status === 403) {
        toast.error('Accès refusé.')
      } else if (status === 404) {
        // Silencieux — géré localement dans chaque page
      } else if (status === 400) {
        // Silencieux — géré localement (validation formulaire)
      } else if (status >= 500) {
        toast.error('Erreur serveur. Veuillez réessayer plus tard.', 6000)
      }
    })

    return Promise.reject(err)
  }
)

export default api

export const imgUrl = (path) => {
  if (!path) return ''
  const base = import.meta.env.VITE_API_URL?.replace('/api', '') || 'http://localhost:5000'
  return `${base}${path}`
}

export const formatPrice = (v) =>
  v !== undefined && v !== null ? `${Number(v).toLocaleString('fr-FR')} FCFA` : '-'