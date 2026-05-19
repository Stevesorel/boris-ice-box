import { defineStore } from 'pinia'
import api from '../services/api'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    token: localStorage.getItem('token') || null,
    admin: JSON.parse(localStorage.getItem('admin') || 'null')
  }),
  getters: {
    isAuthenticated: (state) => !!state.token
  },
  actions: {
    async login(email, password) {
      const { data } = await api.post('/auth/login', { email, password })
      this.token = data.token
      this.admin = data.admin
      localStorage.setItem('token', data.token)
      localStorage.setItem('admin', JSON.stringify(data.admin))
    },
    logout() {
      this.token = null
      this.admin = null
      localStorage.removeItem('token')
      localStorage.removeItem('admin')
    }
  }
})
