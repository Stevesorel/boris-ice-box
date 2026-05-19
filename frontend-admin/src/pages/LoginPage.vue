<template>
  <div class="login-wrap">
    <div class="login-card">
      <div class="login-logo">
        <span class="logo-icon">📦</span>
        <h1>Boris <span>iBOX</span></h1>
        <p>Interface administrateur</p>
      </div>
      <form @submit.prevent="handleLogin">
        <div class="field">
          <label>Email</label>
          <input v-model="email" type="email" placeholder="boris@ibox.cm" required />
        </div>
        <div class="field">
          <label>Mot de passe</label>
          <input v-model="password" type="password" placeholder="••••••••" required />
        </div>
        <p v-if="error" class="error">{{ error }}</p>
        <button type="submit" :disabled="loading">
          {{ loading ? 'Connexion...' : 'Se connecter' }}
        </button>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()
const router = useRouter()
const email = ref('')
const password = ref('')
const error = ref('')
const loading = ref(false)

const handleLogin = async () => {
  loading.value = true
  error.value = ''
  try {
    await auth.login(email.value, password.value)
    router.push('/dashboard')
  } catch {
    error.value = 'Email ou mot de passe incorrect'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-wrap {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
}
.login-card {
  background: white;
  border-radius: 16px;
  padding: 40px;
  width: 100%;
  max-width: 400px;
  box-shadow: 0 20px 60px rgba(0,0,0,0.3);
}
.login-logo { text-align: center; margin-bottom: 32px; }
.logo-icon { font-size: 48px; }
.login-logo h1 { font-size: 28px; font-weight: 700; margin-top: 8px; }
.login-logo h1 span { color: var(--primary); }
.login-logo p { color: #718096; margin-top: 4px; }
.field { margin-bottom: 20px; }
.field label { display: block; font-weight: 600; margin-bottom: 6px; font-size: 14px; }
.field input {
  width: 100%; padding: 12px 16px;
  border: 2px solid var(--border);
  border-radius: 8px; font-size: 15px;
  transition: border 0.2s;
}
.field input:focus { border-color: var(--primary); }
.error { color: var(--danger); font-size: 14px; margin-bottom: 12px; }
button[type=submit] {
  width: 100%; padding: 14px;
  background: var(--primary); color: white;
  border-radius: 8px; font-size: 16px; font-weight: 600;
  transition: background 0.2s;
}
button[type=submit]:hover { background: var(--primary-dark); }
button[type=submit]:disabled { opacity: 0.7; }
</style>
