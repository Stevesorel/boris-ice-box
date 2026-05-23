<template>
  <div>
    <!-- Bouton flottant -->
    <button
      class="chat-fab"
      @click="toggleChat"
      :class="{ 'chat-fab--active': isOpen, 'chat-fab--pulse': unread > 0 && !isOpen }"
      :aria-label="$t('chat.open')"
    >
      <div class="chat-fab__icon">
        <svg v-if="!isOpen" width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M21 11.5a8.38 8.38 0 01-.9 3.8 8.5 8.5 0 01-7.6 4.7 8.38 8.38 0 01-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 01-.9-3.8 8.5 8.5 0 014.7-7.6 8.38 8.38 0 013.8-.9h.5a8.48 8.48 0 018 8v.5z"/>
        </svg>
        <svg v-else width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
          <path d="M18 6L6 18M6 6l12 12"/>
        </svg>
      </div>
      <span v-if="unread > 0 && !isOpen" class="chat-fab__badge">{{ unread > 9 ? '9+' : unread }}</span>
    </button>

    <!-- Fenêtre chat -->
    <Transition name="chat-slide">
      <div v-if="isOpen" class="chat-window" role="dialog" aria-label="Chat avec Ice">
        <!-- Header -->
        <div class="chat-window__header">
          <div class="chat-window__agent">
            <div class="chat-window__avatar">
              <span>❄️</span>
              <div class="chat-window__online-dot"></div>
            </div>
            <div class="chat-window__agent-info">
              <strong>Ice</strong>
              <span class="chat-window__agent-role">Assistant Boris Ice Box</span>
            </div>
          </div>
          <div class="chat-window__header-actions">
            <button class="chat-window__action-btn" @click="messages = []; typing = false" title="Nouvelle conversation">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
            </button>
            <!-- Dans chat-window__header-actions, après le bouton nouvelle conversation -->
<a 
  href="https://wa.me/237656771727" 
  target="_blank" 
  class="chat-window__whatsapp-btn"
  title="WhatsApp"
>
  <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
    <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/>
  </svg>
</a>
            <button class="chat-window__close" @click="toggleChat" title="Fermer">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M18 6L6 18M6 6l12 12"/></svg>
            </button>
          </div>
        </div>

        <!-- Messages -->
        <div class="chat-window__messages" ref="messagesContainer" @scroll="onScroll">
          <!-- Welcome -->
          <div v-if="messages.length === 0" class="chat-welcome">
            <div class="chat-welcome__icon">❄️</div>
            <h3>Bonjour ! 👋</h3>
            <p>Je suis <strong>Ice</strong>, votre assistant personnel chez Boris Ice Box. Je suis là pour vous guider et répondre à toutes vos questions.</p>
            <div class="chat-welcome__suggestions">
              <span>Suggestions :</span>
              <button v-for="q in quickQuestions" :key="q" @click="sendQuick(q)">{{ q }}</button>
            </div>
          </div>

          <!-- Messages -->
          <div v-for="(msg, i) in messages" :key="i" :class="['chat-msg', `chat-msg--${msg.sender}`]">
            <div v-if="msg.sender === 'bot'" class="chat-msg__avatar">❄️</div>
            <div class="chat-msg__content">
              <div class="chat-msg__bubble" v-html="renderMarkdown(msg.text)"></div>
              <span class="chat-msg__time">{{ msg.time }}</span>
            </div>
            <div v-if="msg.sender === 'user'" class="chat-msg__avatar chat-msg__avatar--user">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M20 21a8 8 0 00-16 0"/></svg>
            </div>
          </div>

          <!-- Typing -->
          <div v-if="typing" class="chat-msg chat-msg--bot">
            <div class="chat-msg__avatar">❄️</div>
            <div class="chat-msg__content">
              <div class="chat-msg__typing">
                <span></span><span></span><span></span>
              </div>
            </div>
          </div>

          <!-- Offline indicator -->
          <div v-if="isOffline" class="chat-offline">
            <span>📡</span>
            <p>Connexion perdue. Reconnexion en cours...</p>
          </div>

          <div ref="messagesEnd"></div>
        </div>

        <!-- Quick actions (toujours visibles) -->
        <div v-if="messages.length > 0" class="chat-window__quick-actions">
          <button @click="sendQuick('📱 Voir les téléphones')">📱 Téléphones</button>
          <button @click="sendQuick('💍 Voir les bijoux')">💍 Bijoux</button>
          <button @click="sendQuick('🚚 Livraison ?')">🚚 Livraison</button>
          <button @click="sendQuick('💰 Paiement ?')">💰 Paiement</button>
        </div>

        <!-- Input -->
        <div class="chat-window__footer">
          <div class="chat-window__input-wrap">
            <input
              ref="inputRef"
              v-model="input"
              :placeholder="isOffline ? 'Reconnexion...' : 'Écrivez votre message...'"
              @keyup.enter="sendMessage"
              :disabled="sending || isOffline"
              class="chat-window__input"
              autocomplete="off"
            />
            <button
              class="chat-window__send"
              @click="sendMessage"
              :disabled="sending || isOffline || !input.trim()"
              :title="'Envoyer'"
            >
              <svg v-if="!sending" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/>
              </svg>
              <div v-else class="chat-window__spinner"></div>
            </button>
          </div>
          <p class="chat-window__disclaimer">
            Ice peut faire des erreurs. Vérifiez les informations importantes.
          </p>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, nextTick, watch, onMounted, onUnmounted } from 'vue'
import api from '../services/api'

const isOpen = ref(false)
const input = ref('')
const messages = ref([])
const typing = ref(false)
const sending = ref(false)
const unread = ref(0)
const isOffline = ref(false)
const messagesContainer = ref(null)
const messagesEnd = ref(null)
const inputRef = ref(null)

let retryTimeout = null
let reconnectInterval = null

const clientId = localStorage.getItem('chatClientId') ||
  'client_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9)
localStorage.setItem('chatClientId', clientId)

const quickQuestions = [
  '📱 Quels téléphones avez-vous ?',
  '💍 Montrez-moi vos bijoux',
  '🚚 Comment se passe la livraison ?',
  '🛒 Comment commander ?',
  '💳 Quels moyens de paiement ?',
  '🎨 Peut-on personnaliser ?'
]

// Surveiller la connexion
const checkOnline = () => {
  isOffline.value = !navigator.onLine
}

onMounted(() => {
  window.addEventListener('online', checkOnline)
  window.addEventListener('offline', checkOnline)
  checkOnline()
})

onUnmounted(() => {
  window.removeEventListener('online', checkOnline)
  window.removeEventListener('offline', checkOnline)
  if (retryTimeout) clearTimeout(retryTimeout)
  if (reconnectInterval) clearInterval(reconnectInterval)
})

// Auto-reconnect
watch(isOffline, (offline) => {
  if (!offline && sending.value) {
    // Réessayer l'envoi
  }
})

const toggleChat = () => {
  isOpen.value = !isOpen.value
  if (isOpen.value) {
    unread.value = 0
    nextTick(() => {
      inputRef.value?.focus()
      scrollToBottom()
    })
  }
}

const sendQuick = (text) => {
  if (sending.value || isOffline.value) return
  input.value = text
  sendMessage()
}

const renderMarkdown = (text) => {
  if (!text) return ''
  return text
    .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
    .replace(/\*(.*?)\*/g, '<em>$1</em>')
    .replace(/\n/g, '<br>')
    .replace(/`(.*?)`/g, '<code>$1</code>')
}

const getTime = () => {
  const d = new Date()
  return d.getHours().toString().padStart(2, '0') + ':' + d.getMinutes().toString().padStart(2, '0')
}

const sendMessage = async (retry = false) => {
  const msg = input.value.trim()
  if (!msg || sending.value || isOffline.value) return

  messages.value.push({ sender: 'user', text: msg, time: getTime() })
  input.value = ''
  sending.value = true
  typing.value = true

  nextTick(() => scrollToBottom())

  try {
    const { data } = await api.post('/chat', { message: msg, clientId })
    
    typing.value = false
    
    // Ajouter avec effet de frappe
    await typeMessage(data.reply)

    if (!isOpen.value) unread.value++
    nextTick(() => scrollToBottom())

  } catch (error) {
    typing.value = false
    
    if (!navigator.onLine || error.message?.includes('Network') || error.message?.includes('fetch')) {
      isOffline.value = true
      
      // Réessayer automatiquement
      retryTimeout = setTimeout(() => {
        isOffline.value = false
        sendMessage(true)
      }, 5000)
      
      messages.value.push({
        sender: 'bot',
        text: '📡 Votre connexion semble instable. Je réessaie automatiquement dans 5 secondes...',
        time: getTime()
      })
    } else {
      messages.value.push({
        sender: 'bot',
        text: '❌ Désolé, une erreur est survenue. Pouvez-vous réessayer ? 📞 Sinon, appelez-nous au +237 6XX XXX XXX.',
        time: getTime()
      })
    }
    
    nextTick(() => scrollToBottom())
  } finally {
    sending.value = false
  }
}

// Effet de frappe progressif
const typeMessage = async (text) => {
  const msgIndex = messages.value.length
  messages.value.push({ sender: 'bot', text: '', time: getTime() })
  
  const words = text.split(/(\s+)/)
  let currentText = ''
  
  for (let i = 0; i < words.length; i++) {
    currentText += words[i]
    messages.value[msgIndex].text = currentText
    await new Promise(resolve => setTimeout(resolve, 15 + Math.random() * 20))
    nextTick(() => scrollToBottom())
  }
  
  messages.value[msgIndex].text = text
}

const scrollToBottom = () => {
  messagesEnd.value?.scrollIntoView({ behavior: 'smooth' })
}

const onScroll = () => {
  // Marquer comme lu si en bas
  if (messagesContainer.value) {
    const { scrollTop, scrollHeight, clientHeight } = messagesContainer.value
    if (scrollHeight - scrollTop - clientHeight < 50) {
      unread.value = 0
    }
  }
}
</script>

<style scoped>


.chat-window__whatsapp-btn {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  border: none;
  background: #25D366;
  color: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
  text-decoration: none;
}

.chat-window__whatsapp-btn:hover {
  background: #20bd5a;
  transform: scale(1.1);
}



/* ============================================
   BOUTON FLOTTANT
   ============================================ */
.chat-fab {
  position: fixed;
  bottom: 28px;
  right: 28px;
  width: 60px;
  height: 60px;
  border-radius: 50%;
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  color: #fff;
  border: none;
  cursor: pointer;
  z-index: 999;
  box-shadow: 0 8px 28px rgba(59, 130, 246, 0.45);
  transition: all 0.35s cubic-bezier(0.4, 0, 0.2, 1);
  display: flex;
  align-items: center;
  justify-content: center;
}

.chat-fab:hover {
  transform: scale(1.08);
  box-shadow: 0 12px 36px rgba(59, 130, 246, 0.55);
}

.chat-fab--active {
  background: var(--surface);
  color: var(--text-primary);
  border: 2px solid var(--border);
}

.chat-fab--pulse {
  animation: fabPulse 2s ease-in-out infinite;
}

@keyframes fabPulse {
  0%, 100% { box-shadow: 0 8px 28px rgba(59, 130, 246, 0.45); }
  50% { box-shadow: 0 8px 40px rgba(59, 130, 246, 0.7); }
}

.chat-fab__icon {
  display: flex;
  align-items: center;
  justify-content: center;
}

.chat-fab__badge {
  position: absolute;
  top: -4px;
  right: -4px;
  min-width: 22px;
  height: 22px;
  background: #ef4444;
  color: #fff;
  font-size: 12px;
  font-weight: 700;
  border-radius: 999px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 2px solid #fff;
}

/* ============================================
   FENÊTRE CHAT
   ============================================ */
.chat-window {
  position: fixed;
  bottom: 100px;
  right: 28px;
  width: 420px;
  max-width: calc(100vw - 40px);
  height: 600px;
  max-height: calc(100vh - 160px);
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 24px;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  box-shadow: 0 25px 60px rgba(0, 0, 0, 0.2);
  z-index: 998;
}

@media (max-width: 480px) {
  .chat-window {
    right: 0;
    bottom: 0;
    width: 100%;
    max-width: 100%;
    height: 100vh;
    max-height: 100vh;
    border-radius: 0;
  }
  
  .chat-fab {
    right: 16px;
    bottom: 16px;
    width: 52px;
    height: 52px;
  }
}

/* Header */
.chat-window__header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 20px;
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  color: #fff;
  flex-shrink: 0;
}

.chat-window__agent {
  display: flex;
  align-items: center;
  gap: 12px;
}

.chat-window__avatar {
  position: relative;
  width: 42px;
  height: 42px;
  background: rgba(255,255,255,0.2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 20px;
}

.chat-window__online-dot {
  position: absolute;
  bottom: 2px;
  right: 2px;
  width: 10px;
  height: 10px;
  background: #22c55e;
  border-radius: 50%;
  border: 2px solid #3b82f6;
}

.chat-window__agent-info strong {
  display: block;
  font-size: 15px;
  font-weight: 700;
}

.chat-window__agent-role {
  font-size: 11px;
  opacity: 0.85;
}

.chat-window__header-actions {
  display: flex;
  gap: 6px;
}

.chat-window__action-btn,
.chat-window__close {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  border: none;
  background: rgba(255,255,255,0.15);
  color: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s;
}

.chat-window__action-btn:hover,
.chat-window__close:hover {
  background: rgba(255,255,255,0.25);
}

/* Messages */
.chat-window__messages {
  flex: 1;
  overflow-y: auto;
  padding: 16px 18px;
  display: flex;
  flex-direction: column;
  gap: 12px;
  background: var(--bg-secondary);
}

.chat-window__messages::-webkit-scrollbar {
  width: 4px;
}

.chat-window__messages::-webkit-scrollbar-thumb {
  background: var(--border);
  border-radius: 10px;
}

/* Welcome */
.chat-welcome {
  text-align: center;
  padding: 20px 10px;
}

.chat-welcome__icon {
  font-size: 48px;
  margin-bottom: 12px;
  animation: float 3s ease-in-out infinite;
}

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-8px); }
}

.chat-welcome h3 {
  font-size: 20px;
  font-weight: 700;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.chat-welcome p {
  font-size: 14px;
  color: var(--text-secondary);
  line-height: 1.6;
  margin-bottom: 16px;
}

.chat-welcome__suggestions {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  justify-content: center;
}

.chat-welcome__suggestions span {
  width: 100%;
  font-size: 11px;
  color: var(--text-muted);
  text-transform: uppercase;
  letter-spacing: 0.05em;
  margin-bottom: 4px;
}

.chat-welcome__suggestions button {
  padding: 9px 15px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 999px;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.2s;
  color: var(--text-primary);
  font-weight: 500;
}

.chat-welcome__suggestions button:hover {
  background: var(--accent-light);
  border-color: var(--accent);
  color: var(--accent);
  transform: translateY(-1px);
}

/* Messages */
.chat-msg {
  display: flex;
  gap: 8px;
  animation: msgIn 0.35s ease;
}

@keyframes msgIn {
  from { opacity: 0; transform: translateY(8px); }
  to { opacity: 1; transform: translateY(0); }
}

.chat-msg--user {
  justify-content: flex-end;
}

.chat-msg__avatar {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
  flex-shrink: 0;
}

.chat-msg__avatar--user {
  background: var(--bg-tertiary);
  color: var(--text-secondary);
}

.chat-msg__content {
  max-width: 78%;
}

.chat-msg--user .chat-msg__content {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
}

.chat-msg__bubble {
  padding: 12px 16px;
  border-radius: 18px;
  font-size: 14px;
  line-height: 1.55;
  word-break: break-word;
}

.chat-msg--bot .chat-msg__bubble {
  background: var(--surface);
  border: 1px solid var(--border);
  border-bottom-left-radius: 6px;
  color: var(--text-primary);
}

.chat-msg--user .chat-msg__bubble {
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  color: #fff;
  border-bottom-right-radius: 6px;
}

.chat-msg__bubble :deep(strong) {
  font-weight: 700;
}

.chat-msg__bubble :deep(code) {
  background: rgba(0,0,0,0.08);
  padding: 2px 6px;
  border-radius: 4px;
  font-size: 13px;
}

.chat-msg__time {
  font-size: 10px;
  color: var(--text-muted);
  margin-top: 4px;
  display: block;
}

.chat-msg--user .chat-msg__time {
  text-align: right;
}

/* Typing */
.chat-msg__typing {
  display: flex;
  gap: 5px;
  padding: 14px 18px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 18px;
  border-bottom-left-radius: 6px;
}

.chat-msg__typing span {
  width: 7px;
  height: 7px;
  background: var(--accent);
  border-radius: 50%;
  animation: typingBounce 1.4s infinite;
}

.chat-msg__typing span:nth-child(2) { animation-delay: 0.2s; }
.chat-msg__typing span:nth-child(3) { animation-delay: 0.4s; }

@keyframes typingBounce {
  0%, 60%, 100% { transform: translateY(0); opacity: 0.3; }
  30% { transform: translateY(-8px); opacity: 1; }
}

/* Offline */
.chat-offline {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 14px;
  background: #fef3c7;
  border-radius: 12px;
  font-size: 13px;
  color: #92400e;
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.6; }
}

/* Quick actions */
.chat-window__quick-actions {
  display: flex;
  gap: 6px;
  padding: 8px 16px;
  overflow-x: auto;
  border-top: 1px solid var(--border);
  background: var(--surface);
  flex-shrink: 0;
}

.chat-window__quick-actions button {
  padding: 7px 13px;
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 999px;
  font-size: 12px;
  cursor: pointer;
  white-space: nowrap;
  transition: all 0.2s;
  color: var(--text-secondary);
  font-weight: 500;
}

.chat-window__quick-actions button:hover {
  background: var(--accent-light);
  border-color: var(--accent);
  color: var(--accent);
}

/* Footer / Input */
.chat-window__footer {
  padding: 10px 16px 12px;
  background: var(--surface);
  border-top: 1px solid var(--border);
  flex-shrink: 0;
}

.chat-window__input-wrap {
  display: flex;
  gap: 8px;
  align-items: center;
}

.chat-window__input {
  flex: 1;
  padding: 12px 18px;
  border: 2px solid var(--border);
  border-radius: 999px;
  font-size: 14px;
  background: var(--bg-secondary);
  color: var(--text-primary);
  outline: none;
  transition: all 0.2s;
  font-family: inherit;
}

.chat-window__input:focus {
  border-color: var(--accent);
  background: var(--surface);
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.08);
}

.chat-window__input:disabled {
  opacity: 0.5;
}

.chat-window__send {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  color: #fff;
  border: none;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.25s;
  flex-shrink: 0;
  box-shadow: 0 4px 12px rgba(59, 130, 246, 0.3);
}

.chat-window__send:hover:not(:disabled) {
  transform: scale(1.08);
  box-shadow: 0 6px 18px rgba(59, 130, 246, 0.4);
}

.chat-window__send:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.chat-window__spinner {
  width: 18px;
  height: 18px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.chat-window__disclaimer {
  text-align: center;
  font-size: 10px;
  color: var(--text-muted);
  margin-top: 8px;
  opacity: 0.7;
}

/* Transition */
.chat-slide-enter-active {
  transition: all 0.35s cubic-bezier(0.4, 0, 0.2, 1);
}

.chat-slide-leave-active {
  transition: all 0.25s ease;
}

.chat-slide-enter-from {
  opacity: 0;
  transform: translateY(30px) scale(0.92);
}

.chat-slide-leave-to {
  opacity: 0;
  transform: translateY(20px) scale(0.95);
}
</style>