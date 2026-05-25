<template>
  <div>
    <!-- Tooltip + Bouton flottant -->
    <div class="chat-fab-wrapper">
      <!-- Bulle de bienvenue -->
      <Transition name="tooltip">
        <div v-if="showTooltip && !isOpen" class="chat-fab__tooltip">
          <span>👋 Besoin d'aide ? Je suis Ice !</span>
          <button @click="showTooltip = false" aria-label="Fermer">✕</button>
        </div>
      </Transition>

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
    </div>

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
            <a href="https://wa.me/237656771727" target="_blank" class="chat-window__whatsapp-btn" title="WhatsApp">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347"/></svg>
            </a>
            <button class="chat-window__close" @click="toggleChat" title="Fermer">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M18 6L6 18M6 6l12 12"/></svg>
            </button>
          </div>
        </div>

        <!-- Messages -->
        <div class="chat-window__messages" ref="messagesContainer" @scroll="onScroll">
          <div v-if="messages.length === 0" class="chat-welcome">
            <div class="chat-welcome__icon">❄️</div>
            <h3>Bonjour ! 👋</h3>
            <p>Je suis <strong>Ice</strong>, votre assistant personnel chez Boris Ice Box.</p>
            <div class="chat-welcome__suggestions">
              <span>Suggestions :</span>
              <button v-for="q in quickQuestions" :key="q" @click="sendQuick(q)">{{ q }}</button>
            </div>
          </div>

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

          <div v-if="typing" class="chat-msg chat-msg--bot">
            <div class="chat-msg__avatar">❄️</div>
            <div class="chat-msg__content">
              <div class="chat-msg__typing"><span></span><span></span><span></span></div>
            </div>
          </div>

          <div v-if="isOffline" class="chat-offline"><span>📡</span><p>Connexion perdue...</p></div>
          <div ref="messagesEnd"></div>
        </div>

        <!-- Quick actions -->
        <div v-if="messages.length > 0" class="chat-window__quick-actions">
          <button @click="sendQuick('📱 Voir les téléphones')">📱 Téléphones</button>
          <button @click="sendQuick('💍 Voir les bijoux')">💍 Bijoux</button>
          <button @click="sendQuick('🚚 Livraison ?')">🚚 Livraison</button>
          <button @click="sendQuick('💰 Paiement ?')">💰 Paiement</button>
        </div>

        <!-- Input -->
        <div class="chat-window__footer">
          <div class="chat-window__input-wrap">
            <input ref="inputRef" v-model="input" :placeholder="isOffline ? 'Reconnexion...' : 'Écrivez votre message...'" @keyup.enter="sendMessage" :disabled="sending || isOffline" class="chat-window__input" autocomplete="off" />
            <button class="chat-window__send" @click="sendMessage" :disabled="sending || isOffline || !input.trim()" title="Envoyer">
              <svg v-if="!sending" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/></svg>
              <div v-else class="chat-window__spinner"></div>
            </button>
          </div>
          <p class="chat-window__disclaimer">Ice peut faire des erreurs.</p>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, nextTick, onMounted, onUnmounted } from 'vue'
import api from '../services/api'

const isOpen = ref(false)
const input = ref('')
const messages = ref([])
const typing = ref(false)
const sending = ref(false)
const unread = ref(0)
const isOffline = ref(false)
const showTooltip = ref(false)
const messagesContainer = ref(null)
const messagesEnd = ref(null)
const inputRef = ref(null)

let retryTimeout = null
let tooltipTimer = null

const clientId = localStorage.getItem('chatClientId') || 'client_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9)
localStorage.setItem('chatClientId', clientId)

const quickQuestions = [
  '📱 Quels téléphones avez-vous ?', '💍 Montrez-moi vos bijoux',
  '🚚 Comment se passe la livraison ?', '🛒 Comment commander ?',
  '💳 Quels moyens de paiement ?', '🎨 Peut-on personnaliser ?'
]

const checkOnline = () => { isOffline.value = !navigator.onLine }

const showTooltipAfterDelay = () => {
  if (tooltipTimer) clearTimeout(tooltipTimer)
  tooltipTimer = setTimeout(() => { 
    if (!isOpen.value) showTooltip.value = true 
  }, 5000)
}

onMounted(() => {
  window.addEventListener('online', checkOnline)
  window.addEventListener('offline', checkOnline)
  checkOnline()
  // Tooltip apparaît après 3 secondes au premier chargement
  setTimeout(() => { showTooltip.value = true }, 3000)
})

onUnmounted(() => {
  window.removeEventListener('online', checkOnline)
  window.removeEventListener('offline', checkOnline)
  if (retryTimeout) clearTimeout(retryTimeout)
  if (tooltipTimer) clearTimeout(tooltipTimer)
})

const toggleChat = () => {
  isOpen.value = !isOpen.value
  if (isOpen.value) {
    showTooltip.value = false
    unread.value = 0
    nextTick(() => { inputRef.value?.focus(); scrollToBottom() })
  } else {
    // Réafficher le tooltip après 5 secondes
    showTooltipAfterDelay()
  }
}

const sendQuick = (text) => { if (!sending.value && !isOffline.value) { input.value = text; sendMessage() } }

const renderMarkdown = (text) => text ? text.replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>').replace(/\*(.*?)\*/g, '<em>$1</em>').replace(/\n/g, '<br>').replace(/`(.*?)`/g, '<code>$1</code>') : ''

const getTime = () => new Date().toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' })

const sendMessage = async () => {
  const msg = input.value.trim()
  if (!msg || sending.value || isOffline.value) return
  messages.value.push({ sender: 'user', text: msg, time: getTime() })
  input.value = ''; sending.value = true; typing.value = true
  nextTick(() => scrollToBottom())
  try {
    const { data } = await api.post('/chat', { message: msg, clientId })
    typing.value = false; await typeMessage(data.reply)
    if (!isOpen.value) unread.value++
  } catch (error) {
    typing.value = false
    if (!navigator.onLine || error.message?.includes('Network') || error.message?.includes('fetch')) {
      isOffline.value = true
      retryTimeout = setTimeout(() => { isOffline.value = false; sendMessage() }, 5000)
      messages.value.push({ sender: 'bot', text: '📡 Connexion instable. Je réessaie...', time: getTime() })
    } else {
      messages.value.push({ sender: 'bot', text: '❌ Erreur. 📞 Appelez-nous !', time: getTime() })
    }
  } finally { sending.value = false; nextTick(() => scrollToBottom()) }
}

const typeMessage = async (text) => {
  const i = messages.value.length
  messages.value.push({ sender: 'bot', text: '', time: getTime() })
  let t = ''
  for (const w of text.split(/(\s+)/)) { t += w; messages.value[i].text = t; await new Promise(r => setTimeout(r, 15 + Math.random() * 20)); nextTick(() => scrollToBottom()) }
  messages.value[i].text = text
}

const scrollToBottom = () => messagesEnd.value?.scrollIntoView({ behavior: 'smooth' })
const onScroll = () => {
  if (messagesContainer.value) {
    const { scrollTop, scrollHeight, clientHeight } = messagesContainer.value
    if (scrollHeight - scrollTop - clientHeight < 50) unread.value = 0
  }
}
</script>

<style scoped>
/* WhatsApp */
.chat-window__whatsapp-btn { width:34px;height:34px;border-radius:50%;border:none;background:#25D366;color:#fff;cursor:pointer;display:flex;align-items:center;justify-content:center;transition:all .2s;text-decoration:none }
.chat-window__whatsapp-btn:hover { background:#20bd5a;transform:scale(1.1) }

/* Wrapper - REMONTÉ +70px */
.chat-fab-wrapper { position:fixed;bottom:170px;right:28px;z-index:999;display:flex;flex-direction:column;align-items:flex-end;gap:10px }

/* Tooltip */
.chat-fab__tooltip { background:var(--surface);border:1px solid var(--border);border-radius:16px;padding:12px 16px;display:flex;align-items:center;gap:10px;box-shadow:0 8px 24px rgba(0,0,0,.12);font-size:13px;font-weight:600;color:var(--text-primary);white-space:nowrap;animation:tooltipIn .5s ease }
.chat-fab__tooltip button { background:var(--bg-secondary);border:none;width:24px;height:24px;border-radius:50%;cursor:pointer;font-size:12px;color:var(--text-muted);display:flex;align-items:center;justify-content:center }
@keyframes tooltipIn { 0%{transform:translateX(20px);opacity:0} 60%{transform:translateX(-4px)} 100%{transform:translateX(0);opacity:1} }
.tooltip-enter-active { transition:all .3s ease }
.tooltip-leave-active { transition:all .2s ease }
.tooltip-enter-from,.tooltip-leave-to { opacity:0;transform:translateX(20px) }

/* FAB */
.chat-fab { width:56px;height:56px;border-radius:50%;background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;border:none;cursor:pointer;box-shadow:0 8px 28px rgba(59,130,246,.45);transition:all .35s cubic-bezier(.4,0,.2,1);display:flex;align-items:center;justify-content:center }
.chat-fab:hover { transform:scale(1.08);box-shadow:0 12px 36px rgba(59,130,246,.55) }
.chat-fab--active { background:var(--surface);color:var(--text-primary);border:2px solid var(--border) }
.chat-fab--pulse { animation:fabPulse 2s ease-in-out infinite }
@keyframes fabPulse { 0%,100%{box-shadow:0 8px 28px rgba(59,130,246,.45)} 50%{box-shadow:0 8px 40px rgba(59,130,246,.7)} }
.chat-fab__icon { display:flex;align-items:center;justify-content:center }
.chat-fab__badge { position:absolute;top:-4px;right:-4px;min-width:22px;height:22px;background:#ef4444;color:#fff;font-size:12px;font-weight:700;border-radius:999px;display:flex;align-items:center;justify-content:center;border:2px solid #fff }

/* Window - REMONTÉE aussi */
.chat-window { position:fixed;bottom:240px;right:28px;width:420px;max-width:calc(100vw - 40px);height:520px;max-height:calc(100vh - 310px);background:var(--surface);border:1px solid var(--border);border-radius:24px;overflow:hidden;display:flex;flex-direction:column;box-shadow:0 25px 60px rgba(0,0,0,.2);z-index:998 }
@media (max-width:480px) { .chat-window { right:0;bottom:0;width:100%;max-width:100%;height:100vh;max-height:100vh;border-radius:0 } .chat-fab-wrapper { right:16px;bottom:170px } .chat-fab { width:50px;height:50px } .chat-fab__tooltip { font-size:12px;padding:10px 14px;max-width:220px;white-space:normal } }

.chat-window__header { display:flex;justify-content:space-between;align-items:center;padding:14px 18px;background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;flex-shrink:0 }
.chat-window__agent { display:flex;align-items:center;gap:10px }
.chat-window__avatar { position:relative;width:38px;height:38px;background:rgba(255,255,255,.2);border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:18px }
.chat-window__online-dot { position:absolute;bottom:1px;right:1px;width:9px;height:9px;background:#22c55e;border-radius:50%;border:2px solid #3b82f6 }
.chat-window__agent-info strong { display:block;font-size:14px;font-weight:700 }
.chat-window__agent-role { font-size:10px;opacity:.85 }
.chat-window__header-actions { display:flex;gap:5px }
.chat-window__action-btn,.chat-window__close { width:30px;height:30px;border-radius:50%;border:none;background:rgba(255,255,255,.15);color:#fff;cursor:pointer;display:flex;align-items:center;justify-content:center;transition:background .2s }
.chat-window__action-btn:hover,.chat-window__close:hover { background:rgba(255,255,255,.25) }

.chat-window__messages { flex:1;overflow-y:auto;padding:14px 16px;display:flex;flex-direction:column;gap:10px;background:var(--bg-secondary) }
.chat-welcome { text-align:center;padding:16px 8px }
.chat-welcome__icon { font-size:40px;margin-bottom:8px;animation:float 3s ease-in-out infinite }
@keyframes float { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-6px)} }
.chat-welcome h3 { font-size:18px;font-weight:700 }
.chat-welcome p { font-size:13px;color:var(--text-secondary);margin-bottom:12px }
.chat-welcome__suggestions { display:flex;flex-wrap:wrap;gap:6px;justify-content:center }
.chat-welcome__suggestions span { width:100%;font-size:10px;color:var(--text-muted);text-transform:uppercase }
.chat-welcome__suggestions button { padding:7px 12px;background:var(--surface);border:1px solid var(--border);border-radius:999px;font-size:12px;cursor:pointer;transition:all .2s;color:var(--text-primary) }
.chat-welcome__suggestions button:hover { background:var(--accent-light);border-color:var(--accent);color:var(--accent) }

.chat-msg { display:flex;gap:6px;animation:msgIn .3s ease }
@keyframes msgIn { from{opacity:0;transform:translateY(6px)} to{opacity:1;transform:translateY(0)} }
.chat-msg--user { justify-content:flex-end }
.chat-msg__avatar { width:26px;height:26px;border-radius:50%;background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;display:flex;align-items:center;justify-content:center;font-size:11px;flex-shrink:0 }
.chat-msg__avatar--user { background:var(--bg-tertiary);color:var(--text-secondary) }
.chat-msg__content { max-width:80% }
.chat-msg--user .chat-msg__content { align-items:flex-end }
.chat-msg__bubble { padding:10px 14px;border-radius:16px;font-size:13px;line-height:1.5;word-break:break-word }
.chat-msg--bot .chat-msg__bubble { background:var(--surface);border:1px solid var(--border);border-bottom-left-radius:4px;color:var(--text-primary) }
.chat-msg--user .chat-msg__bubble { background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;border-bottom-right-radius:4px }
.chat-msg__time { font-size:9px;color:var(--text-muted);margin-top:3px;display:block }
.chat-msg--user .chat-msg__time { text-align:right }
.chat-msg__typing { display:flex;gap:4px;padding:12px 16px;background:var(--surface);border:1px solid var(--border);border-radius:16px }
.chat-msg__typing span { width:6px;height:6px;background:var(--accent);border-radius:50%;animation:typingBounce 1.4s infinite }
.chat-msg__typing span:nth-child(2){animation-delay:.2s}
.chat-msg__typing span:nth-child(3){animation-delay:.4s}
@keyframes typingBounce { 0%,60%,100%{transform:translateY(0);opacity:.3} 30%{transform:translateY(-6px);opacity:1} }
.chat-offline { display:flex;align-items:center;gap:6px;padding:8px 12px;background:#fef3c7;border-radius:10px;font-size:12px;color:#92400e }

.chat-window__quick-actions { display:flex;gap:4px;padding:6px 14px;overflow-x:auto;border-top:1px solid var(--border);background:var(--surface);flex-shrink:0 }
.chat-window__quick-actions button { padding:5px 10px;background:var(--bg-secondary);border:1px solid var(--border);border-radius:999px;font-size:11px;cursor:pointer;white-space:nowrap;transition:all .2s;color:var(--text-secondary) }
.chat-window__quick-actions button:hover { background:var(--accent-light);border-color:var(--accent);color:var(--accent) }

.chat-window__footer { padding:8px 14px 10px;background:var(--surface);border-top:1px solid var(--border);flex-shrink:0 }
.chat-window__input-wrap { display:flex;gap:6px;align-items:center }
.chat-window__input { flex:1;padding:10px 14px;border:2px solid var(--border);border-radius:999px;font-size:13px;background:var(--bg-secondary);color:var(--text-primary);outline:none;transition:all .2s;font-family:inherit }
.chat-window__input:focus { border-color:var(--accent);background:var(--surface) }
.chat-window__input:disabled { opacity:.5 }
.chat-window__send { width:38px;height:38px;border-radius:50%;background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;border:none;cursor:pointer;display:flex;align-items:center;justify-content:center;transition:all .25s;flex-shrink:0 }
.chat-window__send:hover:not(:disabled){transform:scale(1.08)}
.chat-window__send:disabled { opacity:.4;cursor:not-allowed }
.chat-window__spinner { width:16px;height:16px;border:2px solid rgba(255,255,255,.3);border-top-color:#fff;border-radius:50%;animation:spin .6s linear infinite }
@keyframes spin { to{transform:rotate(360deg)} }
.chat-window__disclaimer { text-align:center;font-size:9px;color:var(--text-muted);margin-top:4px }
@media (max-width:480px) { .chat-window__footer { padding-bottom:max(10px,env(safe-area-inset-bottom)) } }

.chat-slide-enter-active { transition:all .3s cubic-bezier(.4,0,.2,1) }
.chat-slide-leave-active { transition:all .2s ease }
.chat-slide-enter-from,.chat-slide-leave-to { opacity:0;transform:translateY(20px) scale(.95) }
</style>