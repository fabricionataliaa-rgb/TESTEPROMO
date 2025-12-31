# 🗄️ Schema do Banco de Dados

Estrutura completa das tabelas Supabase.

## Tabelas Principais

### 1. comercios
Loja no app.

```sql
CREATE TABLE comercios (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  nome TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  descricao TEXT,
  categoria TEXT,
  plano VARCHAR(50) DEFAULT 'free',  -- 'free', 'pro', 'premium'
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
```

### 2. stories_loja
Stories postadas pelas lojas.

```sql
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
```

### 3. promocoes_loja
Ofertas e promoções.

```sql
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
```

### 4. likes
Curtidas de usuários.

```sql
CREATE TABLE likes (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  story_id BIGINT REFERENCES stories_loja(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, story_id)
);

CREATE INDEX idx_likes_story ON likes(story_id);
```

## Buckets de Storage

- **stories/** - Imagens de stories (Public)
- **posts/** - Imagens de posts (Public)
- **avatars/** - Fotos de perfil (Public)

---

Veja `docs/database/setup.sql` para todos os scripts de criação.
