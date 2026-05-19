import { defineStore } from 'pinia'
import { ref, watch } from 'vue'

export const useThemeStore = defineStore('theme', () => {
  // Récupérer le thème sauvegardé ou utiliser la préférence système
  const getInitialTheme = () => {
    // 1. Vérifier le localStorage
    const saved = localStorage.getItem('theme')
    if (saved === 'dark' || saved === 'light') return saved

    // 2. Vérifier la préférence système
    if (window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches) {
      return 'dark'
    }

    // 3. Défaut : light
    return 'light'
  }

  const theme = ref(getInitialTheme())

  // Appliquer le thème au DOM
  const applyTheme = () => {
    const root = document.documentElement
    if (theme.value === 'dark') {
      root.classList.add('dark')
    } else {
      root.classList.remove('dark')
    }
    localStorage.setItem('theme', theme.value)
  }

  // Basculer le thème
  const toggleTheme = () => {
    theme.value = theme.value === 'light' ? 'dark' : 'light'
  }

  // Appliquer au changement
  watch(theme, applyTheme, { immediate: true })

  // Écouter les changements de préférence système
  if (window.matchMedia) {
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
      // Ne changer que si l'utilisateur n'a pas explicitement choisi
      if (!localStorage.getItem('theme')) {
        theme.value = e.matches ? 'dark' : 'light'
      }
    })
  }

  return { theme, toggleTheme }
})