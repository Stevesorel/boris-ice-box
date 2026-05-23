const express    = require('express');
const http       = require('http');
const { Server } = require('socket.io');
const cors       = require('cors');
const path       = require('path');
const db         = require('./models');

const app    = express();
const server = http.createServer(app);  // ← CRUCIAL : utiliser http.createServer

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
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Routes
app.use('/api/auth',       require('./routes/auth.routes'));
app.use('/api/categories', require('./routes/categorie.routes'));
app.use('/api/produits',   require('./routes/produit.routes'));
app.use('/api/commandes',  require('./routes/commande.routes'));
app.use('/api/zones',      require('./routes/zone.routes'));
app.use('/api/tracking',   require('./routes/tracking.routes'));
app.use('/api/dashboard',  require('./routes/dashboard.routes'));
app.use('/api/chat', require('./routes/chat.routes'));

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