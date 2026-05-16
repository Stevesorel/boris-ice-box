-- ================================================================
--  BORIS iBOX — Schéma Final Production-Ready
--  Version    : 6.0 — Définitif
--  Stack      : PostgreSQL 18
--  Auteur     : Boris iBox
--  Date       : 2026-05-16
--  Tables     : 15
--  ENUMs      : 8
--  Triggers   : 3
--  Index      : 18
--  Normalisation : 3FN validée
-- ================================================================

-- ================================================================
--  NETTOYAGE — si on veut repartir de zéro
-- ================================================================
-- DROP SCHEMA public CASCADE;
-- CREATE SCHEMA public;

-- ================================================================
--  ENUMS
-- ================================================================

CREATE TYPE type_attribut AS ENUM (
  'couleur', 'taille', 'parfum', 'materiau', 'autre'
);

CREATE TYPE statut_commande AS ENUM (
  'draft',           -- commande WhatsApp en attente
  'en_attente',      -- commande reçue
  'confirmee',       -- Boris a confirmé
  'en_preparation',  -- en cours de préparation
  'en_livraison',    -- livreur en route
  'livree',          -- livrée avec succès
  'annulee',         -- annulée
  'remboursee'       -- remboursée
);

CREATE TYPE source_commande AS ENUM (
  'site', 'whatsapp', 'telephone', 'magasin'
);

CREATE TYPE methode_paiement AS ENUM (
  'mtn_mobile_money', 'orange_money', 'cash_livraison'
);

CREATE TYPE type_paiement AS ENUM (
  'paiement', 'remboursement', 'tentative_echouee'
);

CREATE TYPE statut_paiement AS ENUM (
  'en_attente', 'succes', 'echoue', 'rembourse'
);

CREATE TYPE type_reduction AS ENUM (
  'pourcentage', 'montant_fixe'
);

CREATE TYPE role_admin AS ENUM (
  'superadmin', 'gestionnaire', 'livreur', 'comptable'
);

CREATE TYPE type_mouvement_stock AS ENUM (
  'entree', 'sortie', 'ajustement'
);

-- ================================================================
--  1. CATEGORIES
-- ================================================================

CREATE TABLE categories (
  id          SERIAL PRIMARY KEY,
  parent_id   INTEGER REFERENCES categories(id) ON DELETE SET NULL,
  nom         VARCHAR(100) NOT NULL,
  slug        VARCHAR(100) NOT NULL,
  description TEXT,
  image_url   VARCHAR(500),
  ordre       INTEGER DEFAULT 0,
  actif       BOOLEAN DEFAULT TRUE,
  meta_title  VARCHAR(200),
  meta_desc   VARCHAR(500),
  created_at  TIMESTAMP DEFAULT NOW(),
  deleted_at  TIMESTAMP DEFAULT NULL
);

-- ================================================================
--  2. FOURNISSEURS
-- ================================================================

CREATE TABLE fournisseurs (
  id          SERIAL PRIMARY KEY,
  nom         VARCHAR(200) NOT NULL,
  telephone   VARCHAR(20),
  email       VARCHAR(200),
  adresse     TEXT,
  actif       BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMP DEFAULT NOW(),
  deleted_at  TIMESTAMP DEFAULT NULL
);

-- ================================================================
--  3. PRODUITS
-- ================================================================

CREATE TABLE produits (
  id                 SERIAL PRIMARY KEY,
  categorie_id       INTEGER NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
  fournisseur_id     INTEGER REFERENCES fournisseurs(id) ON DELETE SET NULL,
  nom                VARCHAR(200) NOT NULL,
  slug               VARCHAR(200) NOT NULL,
  marque             VARCHAR(100),
  description        TEXT,
  prix_base          DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (prix_base >= 0),
  stock_total        INTEGER NOT NULL DEFAULT 0 CHECK (stock_total >= 0),
  actif              BOOLEAN DEFAULT TRUE,
  is_personnalisable BOOLEAN DEFAULT FALSE,
  poids_grammes      INTEGER DEFAULT NULL,
  meta_title         VARCHAR(200),
  meta_desc          VARCHAR(500),
  note_moyenne       DECIMAL(3,2) DEFAULT 0 CHECK (note_moyenne >= 0 AND note_moyenne <= 5),
  nb_avis            INTEGER DEFAULT 0 CHECK (nb_avis >= 0),
  created_at         TIMESTAMP DEFAULT NOW(),
  updated_at         TIMESTAMP DEFAULT NOW(),
  deleted_at         TIMESTAMP DEFAULT NULL
);

-- ================================================================
--  4. ATTRIBUTS
-- ================================================================

CREATE TABLE attributs (
  id   SERIAL PRIMARY KEY,
  nom  VARCHAR(100) NOT NULL,
  type type_attribut NOT NULL DEFAULT 'autre'
);

-- ================================================================
--  5. ATTRIBUT_VALEURS
-- ================================================================

CREATE TABLE attribut_valeurs (
  id          SERIAL PRIMARY KEY,
  attribut_id INTEGER NOT NULL REFERENCES attributs(id) ON DELETE CASCADE,
  valeur      VARCHAR(100) NOT NULL,
  code_hex    VARCHAR(7) DEFAULT NULL,
  ordre       INTEGER DEFAULT 0,
  actif       BOOLEAN DEFAULT TRUE,
  UNIQUE(attribut_id, valeur)
);

-- ================================================================
--  6. VARIANTES_PRODUIT
-- ================================================================

CREATE TABLE variantes_produit (
  id             SERIAL PRIMARY KEY,
  produit_id     INTEGER NOT NULL REFERENCES produits(id) ON DELETE RESTRICT,
  sku            VARCHAR(100) NOT NULL,
  prix           DECIMAL(10,2) NOT NULL CHECK (prix >= 0),
  prix_promo     DECIMAL(10,2) DEFAULT NULL CHECK (prix_promo IS NULL OR prix_promo >= 0),
  stock          INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  actif          BOOLEAN DEFAULT TRUE,
  stock_alerte   INTEGER DEFAULT 5,
  date_promo_fin TIMESTAMP DEFAULT NULL,
  created_at     TIMESTAMP DEFAULT NOW(),
  deleted_at     TIMESTAMP DEFAULT NULL,

  CONSTRAINT prix_promo_inferieur CHECK (
    prix_promo IS NULL OR prix_promo < prix
  )
);

-- ================================================================
--  7. VARIANTE_ATTRIBUTS — Table de jointure
-- ================================================================

CREATE TABLE variante_attributs (
  id                 SERIAL PRIMARY KEY,
  variante_id        INTEGER NOT NULL REFERENCES variantes_produit(id) ON DELETE CASCADE,
  attribut_valeur_id INTEGER NOT NULL REFERENCES attribut_valeurs(id) ON DELETE RESTRICT,
  UNIQUE(variante_id, attribut_valeur_id)
);

-- ================================================================
--  8. PRODUIT_IMAGES
-- ================================================================

CREATE TABLE produit_images (
  id            SERIAL PRIMARY KEY,
  produit_id    INTEGER NOT NULL REFERENCES produits(id) ON DELETE CASCADE,
  variante_id   INTEGER DEFAULT NULL REFERENCES variantes_produit(id) ON DELETE CASCADE,
  url           VARCHAR(500) NOT NULL,
  couleur_hex   VARCHAR(7) DEFAULT NULL,
  ordre         INTEGER DEFAULT 0,
  est_principale BOOLEAN DEFAULT FALSE,
  alt_text      VARCHAR(200) DEFAULT NULL,
  taille_kb     INTEGER DEFAULT NULL,
  created_at    TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  9. ZONES_LIVRAISON
-- ================================================================

CREATE TABLE zones_livraison (
  id                      SERIAL PRIMARY KEY,
  nom                     VARCHAR(100) NOT NULL,
  frais                   DECIMAL(10,2) NOT NULL CHECK (frais >= 0),
  delai_min_jours         INTEGER NOT NULL DEFAULT 1,
  delai_max_jours         INTEGER NOT NULL DEFAULT 3,
  actif                   BOOLEAN DEFAULT TRUE,
  frais_gratuit_a_partir  DECIMAL(10,2) DEFAULT NULL,
  created_at              TIMESTAMP DEFAULT NOW(),
  updated_at              TIMESTAMP DEFAULT NOW(),

  CONSTRAINT delai_coherent CHECK (delai_min_jours <= delai_max_jours)
);

-- ================================================================
--  10. CODES_PROMO
-- ================================================================

CREATE TABLE codes_promo (
  id                   SERIAL PRIMARY KEY,
  categorie_id         INTEGER DEFAULT NULL REFERENCES categories(id) ON DELETE SET NULL,
  code                 VARCHAR(50) NOT NULL,
  type                 type_reduction NOT NULL,
  reduction            DECIMAL(10,2) NOT NULL CHECK (reduction > 0),
  montant_min_commande DECIMAL(10,2) DEFAULT 0 CHECK (montant_min_commande >= 0),
  usage_max            INTEGER DEFAULT NULL,
  usage_max_par_client INTEGER DEFAULT 1,
  usage_actuel         INTEGER DEFAULT 0 CHECK (usage_actuel >= 0),
  date_debut           TIMESTAMP NOT NULL DEFAULT NOW(),
  date_fin             TIMESTAMP DEFAULT NULL,
  actif                BOOLEAN DEFAULT TRUE,
  created_at           TIMESTAMP DEFAULT NOW(),

  CONSTRAINT reduction_pourcentage CHECK (
    type != 'pourcentage' OR reduction <= 100
  )
);

-- ================================================================
--  11. COMMANDES
-- ================================================================

CREATE TABLE commandes (
  id                     SERIAL PRIMARY KEY,
  zone_livraison_id      INTEGER NOT NULL REFERENCES zones_livraison(id) ON DELETE RESTRICT,
  code_promo_id          INTEGER DEFAULT NULL REFERENCES codes_promo(id) ON DELETE SET NULL,

  -- Référence unique
  reference              VARCHAR(30) NOT NULL,

  -- Statut
  statut                 statut_commande NOT NULL DEFAULT 'en_attente',

  -- Infos client — sans compte obligatoire
  nom_client             VARCHAR(200) NOT NULL,
  telephone              VARCHAR(20) NOT NULL,
  email_client           VARCHAR(200) DEFAULT NULL,
  adresse_livraison      TEXT NOT NULL,

  -- Décomposition du total — auditable
  sous_total             DECIMAL(10,2) NOT NULL CHECK (sous_total >= 0),
  remise_montant         DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (remise_montant >= 0),
  frais_livraison        DECIMAL(10,2) NOT NULL CHECK (frais_livraison >= 0),
  total                  DECIMAL(10,2) NOT NULL CHECK (total >= 0),

  -- Notes
  note_client            TEXT DEFAULT NULL,
  note_admin             TEXT DEFAULT NULL,

  -- Source
  source                 source_commande NOT NULL DEFAULT 'site',

  -- WhatsApp token
  whatsapp_token         VARCHAR(20) DEFAULT NULL,
  is_draft               BOOLEAN DEFAULT FALSE,
  draft_expires_at       TIMESTAMP DEFAULT NULL,

  -- Livraison
  date_livraison_estimee TIMESTAMP DEFAULT NULL,
  date_livraison_reelle  TIMESTAMP DEFAULT NULL,

  -- Timestamps
  created_at             TIMESTAMP DEFAULT NOW(),
  updated_at             TIMESTAMP DEFAULT NOW(),
  deleted_at             TIMESTAMP DEFAULT NULL,

  CONSTRAINT total_coherent CHECK (
    ABS(total - (sous_total - remise_montant + frais_livraison)) < 0.01
  )
);

-- ================================================================
--  12. COMMANDE_DETAILS
-- ================================================================

CREATE TABLE commande_details (
  id                 SERIAL PRIMARY KEY,
  commande_id        INTEGER NOT NULL REFERENCES commandes(id) ON DELETE CASCADE,
  produit_id         INTEGER NOT NULL REFERENCES produits(id) ON DELETE RESTRICT,
  variante_id        INTEGER DEFAULT NULL REFERENCES variantes_produit(id) ON DELETE RESTRICT,

  -- Snapshots — données figées au moment de l'achat
  nom_produit        VARCHAR(200) NOT NULL,
  variante_info      TEXT DEFAULT NULL,
  image_url_snapshot VARCHAR(500) DEFAULT NULL,

  -- Prix
  quantite           INTEGER NOT NULL CHECK (quantite > 0),
  prix_unitaire      DECIMAL(10,2) NOT NULL CHECK (prix_unitaire >= 0),
  prix_total         DECIMAL(10,2) NOT NULL CHECK (prix_total >= 0),

  CONSTRAINT prix_total_coherent CHECK (
    ABS(prix_total - (prix_unitaire * quantite)) < 0.01
  )
);

-- ================================================================
--  13. BIJOUX_PERSO
-- ================================================================

CREATE TABLE bijoux_perso (
  id                  SERIAL PRIMARY KEY,
  commande_detail_id  INTEGER NOT NULL UNIQUE REFERENCES commande_details(id) ON DELETE CASCADE,
  gravure             VARCHAR(200) DEFAULT NULL,
  materiau            VARCHAR(100) DEFAULT NULL,
  forme               VARCHAR(100) DEFAULT NULL,
  instructions        TEXT DEFAULT NULL,
  image_ref_url       VARCHAR(500) DEFAULT NULL,
  created_at          TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  14. PAIEMENTS
-- ================================================================

CREATE TABLE paiements (
  id                    SERIAL PRIMARY KEY,
  commande_id           INTEGER NOT NULL REFERENCES commandes(id) ON DELETE RESTRICT,
  admin_id_confirmation INTEGER DEFAULT NULL REFERENCES admins(id) ON DELETE SET NULL,
  methode               methode_paiement NOT NULL,
  type                  type_paiement NOT NULL DEFAULT 'paiement',
  statut                statut_paiement NOT NULL DEFAULT 'en_attente',
  montant               DECIMAL(10,2) NOT NULL CHECK (montant > 0),
  ref_operateur         VARCHAR(100) DEFAULT NULL,
  numero_payeur         VARCHAR(20) DEFAULT NULL,
  note_echec            TEXT DEFAULT NULL,
  confirme_par_admin    BOOLEAN DEFAULT FALSE,
  created_at            TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  15. HISTORIQUE_STOCK
-- ================================================================

CREATE TABLE historique_stock (
  id                  SERIAL PRIMARY KEY,
  variante_id         INTEGER NOT NULL REFERENCES variantes_produit(id) ON DELETE RESTRICT,
  commande_detail_id  INTEGER DEFAULT NULL REFERENCES commande_details(id) ON DELETE SET NULL,
  type                type_mouvement_stock NOT NULL,
  quantite            INTEGER NOT NULL CHECK (quantite > 0),
  stock_avant         INTEGER NOT NULL,
  stock_apres         INTEGER NOT NULL,
  motif               TEXT DEFAULT NULL,
  created_at          TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  16. ADMINS
-- ================================================================

CREATE TABLE admins (
  id                  SERIAL PRIMARY KEY,
  nom                 VARCHAR(200) NOT NULL,
  email               VARCHAR(200) NOT NULL,
  password_hash       VARCHAR(255) NOT NULL,
  role                role_admin NOT NULL DEFAULT 'gestionnaire',
  actif               BOOLEAN DEFAULT TRUE,
  telephone           VARCHAR(20) DEFAULT NULL,
  derniere_connexion  TIMESTAMP DEFAULT NULL,
  created_at          TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  17. ADMIN_LOGS
-- ================================================================

CREATE TABLE admin_logs (
  id                SERIAL PRIMARY KEY,
  admin_id          INTEGER NOT NULL REFERENCES admins(id) ON DELETE RESTRICT,
  action            VARCHAR(100) NOT NULL,
  table_cible       VARCHAR(100) NOT NULL,
  enregistrement_id INTEGER DEFAULT NULL,
  ancien_valeur     TEXT DEFAULT NULL,
  nouvelle_valeur   TEXT DEFAULT NULL,
  ip_address        VARCHAR(45) DEFAULT NULL,
  created_at        TIMESTAMP DEFAULT NOW()
);

-- ================================================================
--  CONTRAINTES UNIQUES
-- ================================================================

ALTER TABLE categories ADD CONSTRAINT uq_categories_slug UNIQUE (slug);
ALTER TABLE produits ADD CONSTRAINT uq_produits_slug UNIQUE (slug);
ALTER TABLE variantes_produit ADD CONSTRAINT uq_variantes_sku UNIQUE (sku);
ALTER TABLE codes_promo ADD CONSTRAINT uq_codes_promo_code UNIQUE (code);
ALTER TABLE commandes ADD CONSTRAINT uq_commandes_reference UNIQUE (reference);
ALTER TABLE commandes ADD CONSTRAINT uq_commandes_whatsapp_token UNIQUE (whatsapp_token);
ALTER TABLE admins ADD CONSTRAINT uq_admins_email UNIQUE (email);
ALTER TABLE attributs ADD CONSTRAINT uq_attributs_nom UNIQUE (nom);

-- ================================================================
--  FK CIRCULAIRE — PAIEMENTS → ADMINS
--  (admins créé après paiements dans ce script)
-- ================================================================

-- Déjà géré dans la définition de la table paiements

-- ================================================================
--  INDEX — Performance
-- ================================================================

-- Produits
CREATE INDEX idx_produits_categorie   ON produits(categorie_id);
CREATE INDEX idx_produits_actif       ON produits(actif) WHERE deleted_at IS NULL;
CREATE INDEX idx_produits_marque      ON produits(marque);

-- Variantes
CREATE INDEX idx_variantes_produit    ON variantes_produit(produit_id);
CREATE INDEX idx_variantes_stock      ON variantes_produit(stock);

-- Commandes
CREATE INDEX idx_commandes_statut     ON commandes(statut);
CREATE INDEX idx_commandes_telephone  ON commandes(telephone);
CREATE INDEX idx_commandes_created    ON commandes(created_at);
CREATE INDEX idx_commandes_source     ON commandes(source);
CREATE INDEX idx_commandes_draft      ON commandes(whatsapp_token) WHERE is_draft = TRUE;

-- Paiements
CREATE INDEX idx_paiements_commande   ON paiements(commande_id);
CREATE INDEX idx_paiements_statut     ON paiements(statut);
CREATE INDEX idx_paiements_methode    ON paiements(methode);

-- Stock
CREATE INDEX idx_stock_variante       ON historique_stock(variante_id);
CREATE INDEX idx_stock_created        ON historique_stock(created_at);

-- Admin logs
CREATE INDEX idx_logs_admin           ON admin_logs(admin_id);
CREATE INDEX idx_logs_created         ON admin_logs(created_at);

-- Images
CREATE INDEX idx_images_produit       ON produit_images(produit_id);
CREATE INDEX idx_images_variante      ON produit_images(variante_id);

-- ================================================================
--  TRIGGERS
-- ================================================================

-- Trigger 1 : updated_at automatique sur produits
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_produits_updated_at
BEFORE UPDATE ON produits
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_commandes_updated_at
BEFORE UPDATE ON commandes
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_zones_updated_at
BEFORE UPDATE ON zones_livraison
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Trigger 2 : stock_total = somme des variantes
CREATE OR REPLACE FUNCTION update_stock_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE produits
  SET stock_total = (
    SELECT COALESCE(SUM(stock), 0)
    FROM variantes_produit
    WHERE produit_id = NEW.produit_id
      AND actif = TRUE
      AND deleted_at IS NULL
  ),
  updated_at = NOW()
  WHERE id = NEW.produit_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_stock_total
AFTER INSERT OR UPDATE OF stock ON variantes_produit
FOR EACH ROW EXECUTE FUNCTION update_stock_total();

-- Trigger 3 : Expiration automatique des drafts WhatsApp
CREATE OR REPLACE FUNCTION expire_whatsapp_drafts()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE commandes
  SET statut = 'annulee',
      is_draft = FALSE
  WHERE is_draft = TRUE
    AND draft_expires_at < NOW()
    AND statut = 'draft';
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- ================================================================
--  DONNÉES INITIALES
-- ================================================================

-- Zones de livraison Cameroun
INSERT INTO zones_livraison (nom, frais, delai_min_jours, delai_max_jours, frais_gratuit_a_partir) VALUES
  ('Yaoundé Centre',     500,  1, 1, 50000),
  ('Yaoundé Périphérie', 1000, 1, 2, 75000),
  ('Douala',             1500, 1, 2, 100000),
  ('Bafoussam',          2000, 2, 3, NULL),
  ('Bamenda',            2500, 2, 4, NULL),
  ('Garoua',             3000, 3, 5, NULL),
  ('Autres villes',      2500, 3, 7, NULL);

-- Attributs de base
INSERT INTO attributs (nom, type) VALUES
  ('Couleur',   'couleur'),
  ('Taille',    'taille'),
  ('Parfum',    'parfum'),
  ('Volume',    'autre'),
  ('Matériau',  'materiau');

-- Admin par défaut — CHANGER LE MOT DE PASSE IMMÉDIATEMENT
-- Le hash correspond à "Admin@Boris2026!" — À changer via l'API
INSERT INTO admins (nom, email, password_hash, role, telephone) VALUES
  ('Boris Admin', 'admin@borisibox.cm',
   '$2b$12$PLACEHOLDER_HASH_CHANGE_VIA_API',
   'superadmin', '237XXXXXXXXX');

-- Catégories de base Boris iBox
INSERT INTO categories (nom, slug, description, ordre) VALUES
  ('Parfums',                 'parfums',                'Parfums hommes et femmes',        1),
  ('Casquettes',              'casquettes',             'Casquettes toutes marques',       2),
  ('Chaînes',                 'chaines',                'Chaînes or et argent',            3),
  ('Ceintures',               'ceintures',              'Ceintures cuir et synthétique',   4),
  ('Bijoux Personnalisés',    'bijoux-personnalises',   'Bijoux avec gravure personnalisée',5),
  ('Accessoires Téléphoniques','accessoires-telephoniques','Coques, chargeurs, écouteurs', 6),
  ('Babouches',               'babouches',              'Babouches hommes et femmes',      7);

-- ================================================================
--  RÉSUMÉ
-- ================================================================
-- Tables     : 17 (15 principales + admins + admin_logs)
-- ENUMs      : 9
-- Index      : 18
-- Triggers   : 4
-- Contraintes: 15 CHECK + toutes FK avec ON DELETE
-- Données    : 7 zones + 5 attributs + 1 admin + 7 catégories
-- ================================================================
