-- PromoCity Database Setup Script
-- Execute this in Supabase SQL Editor

-- ============================================
-- TABLE: comercios (Lojas)
-- ============================================
CREATE TABLE comercios (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  nome TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  descricao TEXT,
  categoria TEXT,
  plano VARCHAR(50) DEFAULT 'free',
  whatsapp TEXT,
  telefone TEXT,
  endereco TEXT,
  cidade TEXT,
  estado TEXT,
  cep TEXT,
  imagem_url TEXT,
  views INT DEFAULT 0,
  likes INT DEFAULT 0,
  stories_count INT DEFAULT 0,
  promos_count INT DEFAULT 0,
  data_cadastro TIMESTAMP DEFAULT NOW(),
  data_atualizacao_plano TIMESTAMP,
  ativo BOOLEAN DEFAULT true
);

CREATE INDEX idx_comercios_plano ON comercios(plano);
CREATE INDEX idx_comercios_categoria ON comercios(categoria);
CREATE INDEX idx_comercios_email ON comercios(email);

-- ============================================
-- TABLE: stories_loja (Stories da Loja)
-- ============================================
CREATE TABLE stories_loja (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  loja_id BIGINT NOT NULL REFERENCES comercios(id) ON DELETE CASCADE,
  imagem_url TEXT NOT NULL,
  caption TEXT,
  hashtags TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE,
  likes INT DEFAULT 0,
  views INT DEFAULT 0
);

CREATE INDEX idx_stories_loja ON stories_loja(loja_id);
CREATE INDEX idx_stories_expires ON stories_loja(expires_at);
CREATE INDEX idx_stories_created ON stories_loja(created_at);

-- ============================================
-- TABLE: promocoes_loja (Promoções)
-- ============================================
CREATE TABLE promocoes_loja (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  loja_id BIGINT NOT NULL REFERENCES comercios(id) ON DELETE CASCADE,
  titulo TEXT NOT NULL,
  descricao TEXT,
  preco_original DECIMAL(10, 2),
  preco_promocional DECIMAL(10, 2),
  imagem_url TEXT,
  data_inicio DATE DEFAULT CURRENT_DATE,
  data_termino DATE NOT NULL,
  ativa BOOLEAN DEFAULT true,
  likes INT DEFAULT 0,
  views INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_promos_loja ON promocoes_loja(loja_id);
CREATE INDEX idx_promos_data ON promocoes_loja(data_termino);
CREATE INDEX idx_promos_ativa ON promocoes_loja(ativa);

-- ============================================
-- TABLE: likes (Curtidas)
-- ============================================
CREATE TABLE likes (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  story_id BIGINT NOT NULL REFERENCES stories_loja(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, story_id)
);

CREATE INDEX idx_likes_story ON likes(story_id);
CREATE INDEX idx_likes_user ON likes(user_id);

-- ============================================
-- ENABLE ROW LEVEL SECURITY
-- ============================================
ALTER TABLE comercios ENABLE ROW LEVEL SECURITY;
ALTER TABLE stories_loja ENABLE ROW LEVEL SECURITY;
ALTER TABLE promocoes_loja ENABLE ROW LEVEL SECURITY;
ALTER TABLE likes ENABLE ROW LEVEL SECURITY;

-- ============================================
-- POLICIES: Public Select
-- ============================================
CREATE POLICY "Anyone can view comercios"
ON comercios FOR SELECT
USING (true);

CREATE POLICY "Anyone can view stories"
ON stories_loja FOR SELECT
USING (true);

CREATE POLICY "Anyone can view promos"
ON promocoes_loja FOR SELECT
USING (true);

CREATE POLICY "Anyone can view likes"
ON likes FOR SELECT
USING (true);

-- ============================================
-- POLICIES: Authenticated Insert/Update
-- ============================================
CREATE POLICY "Users can insert comercios"
ON comercios FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can insert stories"
ON stories_loja FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can insert promos"
ON promocoes_loja FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can insert likes"
ON likes FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- ============================================
-- STORAGE BUCKETS
-- ============================================
-- Create via UI:
-- - Bucket: stories (Public)
-- - Bucket: posts (Public)
-- - Bucket: avatars (Public)

-- Done! 🎉
