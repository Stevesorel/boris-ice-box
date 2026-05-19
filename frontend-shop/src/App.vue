<template>
  <router-view />
</template>

<script setup>
import { useThemeStore } from '@/stores/theme'

// Initialiser le thème au chargement de l'app
// Le watch avec immediate:true dans le store applique déjà le thème
useThemeStore()
</script>