const express    = require('express');
const http       = require('http');
const { Server } = require('socket.io');
const cors       = require('cors');
const path       = require('path');
const db         = require('./models');
const ogMiddleware = require('./middlewares/og');
const app    = express();
const server = http.createServer(app);  // ← CRUCIAL : utiliser http.createServer
const helmet = require('helmet');

const rateLimit = require('express-rate-limit');



const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,                  // 100 requêtes max
  message: 'Trop de requêtes, réessayez plus tard.'
});



// Socket.IO
const io = new Server(server, {
  cors: {
    origin: [
      'http://localhost:5173',
      'http://localhost:5174',
      'http://localhost:5175',
      'http://localhost:5176'
    ],
    methods: ['GET', 'POST']
  }
});

// Rendre io accessible dans les contrôleurs
app.set('io', io);

// Middleware
app.use(ogMiddleware);
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
app.use('/api/', limiter);
app.use(helmet());

// Routes
app.use('/api/auth',       require('./routes/auth.routes'));
app.use('/api/categories', require('./routes/categorie.routes'));
app.use('/api/produits',   require('./routes/produit.routes'));
app.use('/api/commandes',  require('./routes/commande.routes'));
app.use('/api/zones',      require('./routes/zone.routes'));
app.use('/api/tracking',   require('./routes/tracking.routes'));
app.use('/api/dashboard',  require('./routes/dashboard.routes'));
app.use('/api/chat', require('./routes/chat.routes'));
app.use('/api/whatsapp-commandes', require('./routes/whatsapp.routes'));
// Socket.IO events
io.on('connection', (socket) => {
  console.log(`🔌 Client connecté : ${socket.id}`);

  socket.on('join', (room) => {
    socket.join(room);
    console.log(`📥 ${socket.id} → room "${room}"`);
  });

  socket.on('disconnect', (reason) => {
    console.log(`🔌 Client déconnecté : ${socket.id} (${reason})`);
  });
});

// Démarrer le serveur
const PORT = process.env.PORT || 5000;
server.listen(PORT, () => {  // ← server.listen, PAS app.listen
  console.log(`✅ Serveur + Socket.IO sur le port ${PORT}`);
  db.sequelize.sync({ alter:true }).then(() => {
    console.log('✅ Base de données synchronisée');
  });
});