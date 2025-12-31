# 🔍 AUDITORIA DE FUNCIONALIDADES - PROMOCITY

**Data:** 27 de Dezembro de 2025  
**Status:** ANÁLISE COMPLETA  
**Versão:** 1.0

---

## 📋 SUMÁRIO EXECUTIVO

### Projeto: **PromoCity** ✅
Um portal de promoções locais com stories e feed, desenvolvido com:
- Frontend: HTML5 + JavaScript vanilla
- Backend/Auth/DB/Storage: Supabase
- Mobile-first: Sim

### Estado Geral: ✅ **SAUDÁVEL COM MELHORIAS NECESSÁRIAS**
- **Funcionalidades Essenciais:** ✅ 85% implementadas
- **Segurança:** ⚠️ Implementada, mas precisa consolidação de roles
- **Código:** ⚠️ Operacional, mas com estrutura dispersa
- **Documentação:** 📦 Excessiva (histórica, pode ser limpa)

---

## 1️⃣ AUTENTICAÇÃO E PAPÉIS DE USUÁRIO

### ✅ O QUE JÁ EXISTE

**Papéis Implementados:**
- **Visitor (Anônimo):** ✅ Implementado via session_id no localStorage
- **Store Owner (Lojista):** ✅ Implementado via Supabase Auth + tabela comercios
- **Admin:** ⚠️ Mencionado em docs, mas não funcional

**Arquivos:**
- `js/auth.js` - Login/registro de usuários
- `js/lojas-supabase.js` - Funções de loja (criar, atualizar, buscar)
- `auth.html` - Página genérica de autenticação
- `login-loja.html` - Login específico para lojistas
- `cadastro.html` - Registro de novas lojas

**Sistema de Controle:**
```
User (Auth Supabase)
  ├─ Não autenticado → Visitor (anônimo)
  ├─ Autenticado + Loja → Store Owner
  └─ Autenticado + Sem Loja → Pendente (sem acesso a painel)
```

### ⚠️ O QUE PRECISA MELHORAR

1. **Distinção de Role não é explícita:**
   - Não há campo `role` na tabela `auth.users`
   - Não há função `getUserRole()` central
   - Lógica dispersa em vários arquivos

2. **RLS (Row Level Security) não está otimizado:**
   - Política genérica: `auth.role() = 'authenticated'`
   - Não há verificação de ownership (só lojista de sua loja)
   - Falta POLICY para "lojista pode deletar suas próprias promoções"

3. **Falta validação em alguns pontos:**
   - Endpoint de upload de stories não valida se é o lojista da loja
   - Promoção pode ser deletada por qualquer usuário autenticado

### 🔧 CORREÇÕES NECESSÁRIAS

#### Código a Adicionar em `js/auth.js`:
```javascript
// Função centralizada para obter role do usuário
async function getUserRole() {
    try {
        const { data: { user }, error } = await supabaseClient.auth.getUser();
        
        if (!user) return 'visitor'; // Não autenticado
        
        // Verificar se tem loja
        const loja = await obterMinhaLoja();
        return loja ? 'store_owner' : 'authenticated'; // Com ou sem loja
    } catch (error) {
        return 'visitor';
    }
}

// Salvar role no localStorage para verificações rápidas
function cacheUserRole(role) {
    localStorage.setItem('userRole', role);
}
```

#### RLS Policies a Adicionar em Supabase:
```sql
-- Apenas lojista pode ver suas próprias lojas (UPDATE)
CREATE POLICY "Lojista pode editar sua loja"
ON comercios FOR UPDATE
USING (auth.uid()::text = user_id::text)
WITH CHECK (auth.uid()::text = user_id::text);

-- Apenas lojista pode deletar suas promoções
CREATE POLICY "Lojista pode deletar suas promoções"
ON promocoes_loja FOR DELETE
USING (auth.uid()::text IN (
    SELECT user_id FROM comercios WHERE id = loja_id
));
```

### ✅ RESULTADO APÓS CORREÇÕES
- Role do usuário determinado automaticamente
- Controle de acesso explícito e central
- RLS valida ownership em cada operação

---

## 2️⃣ PERFIL DE LOJA

### ✅ O QUE JÁ EXISTE

**Tabela `comercios`:**
```
id, nome, email, descricao, categoria, plano,
whatsapp, telefone, endereco, cidade, estado, cep,
imagem_url, views, likes, stories_count, promos_count,
data_cadastro, data_atualizacao_plano, ativo, user_id
```

**Campos Obrigatórios:** ✅ Todos
- Nome da loja ✅
- Email ✅
- Categoria ✅
- Descrição ✅
- Logo ✅
- Links (WhatsApp, Instagram, site) ✅

**Páginas:**
- `cadastro.html` - Criação de nova loja ✅
- `perfil.html` - Visualização do perfil ✅
- `comercio.html` - Página pública da loja ✅

### ⚠️ O QUE PRECISA MELHORAR

1. **Campo `image_url` é confuso:**
   - Nome deveria ser `logo` (já existe `capa` para imagem de capa)
   - Criar campo separado para logo (90x90) e capa (800x180)

2. **Falta campo `link_loja`:**
   - Importante para loja ter link para seu próprio site/Instagram
   - Já mencionado em `perfil.html`, mas não em schema

3. **Falta separação de imagens:**
   - Logo, capa, e outras imagens devem ter caminhos/tipos separados

### 🔧 CORREÇÕES NECESSÁRIAS

**Migração SQL:**
```sql
-- Adicionar campos faltantes (se não existem)
ALTER TABLE comercios ADD COLUMN IF NOT EXISTS logo TEXT;
ALTER TABLE comercios ADD COLUMN IF NOT EXISTS capa TEXT;
ALTER TABLE comercios ADD COLUMN IF NOT EXISTS link_loja TEXT;

-- Se image_url existe, pode ser mantido para compatibilidade
-- Migrar dados: UPDATE comercios SET logo = image_url WHERE logo IS NULL;
```

**Atualizar código:**
- `js/lojas-supabase.js` → usar `logo` e `capa` explicitamente
- `perfil.html` → usar campos corretos
- `cadastro.html` → permitir upload de logo e capa

### ✅ RESULTADO APÓS CORREÇÕES
- Schema claro e documentado
- Imagens separadas (logo, capa, etc)
- Link da loja funcional

---

## 3️⃣ STORIES

### ✅ O QUE JÁ EXISTE

**Tabela `stories_loja`:**
```
id, loja_id, imagem_url, caption, hashtags,
created_at, expires_at, likes, views
```

**Funcionalidades:**
- Upload de stories ✅ (`stories-upload.html`)
- Visualização em modal fullscreen ✅
- Expiração após 24h ✅
- Curtidas de usuários ✅
- Progress dots (indicador de histórias) ✅

**Arquivos:**
- `js/stories-upload.js` - Upload de stories
- `stories-upload.html` - Interface de upload
- `stories.html` - Página de stories
- `stories-loja.html` - Painel do lojista

### ⚠️ O QUE PRECISA MELHORAR

1. **Expiração não é automática:**
   - Campo `expires_at` existe, mas não há trigger no banco
   - Stories antigas continuam no banco
   - Devem ser deletadas automaticamente após 24h

2. **Upload de vídeo não está implementado:**
   - Code diz "imagem ou vídeo", mas só faz upload de imagens
   - Falta lógica para validar e comprimir vídeos

3. **Falta validação de ownership:**
   - Qualquer usuário autenticado pode postar stories
   - Deveria ser apenas lojistas (user com loja)
   - Deveria ser restrito a suas próprias lojas

4. **RLS não valida ownership:**
   - Política atual: apenas `auth.role() = 'authenticated'`
   - Deveria: apenas lojista de sua loja pode postar

### 🔧 CORREÇÕES NECESSÁRIAS

**Trigger SQL (Auto-delete de stories expirados):**
```sql
CREATE OR REPLACE FUNCTION delete_expired_stories()
RETURNS void AS $$
BEGIN
    DELETE FROM stories_loja WHERE expires_at < NOW();
END;
$$ LANGUAGE plpgsql;

-- Executar a cada hora
-- (Configurar em Supabase → Database → Cron)
```

**RLS Policy (Validar ownership):**
```sql
CREATE POLICY "Lojista pode postar stories de sua loja"
ON stories_loja FOR INSERT
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Lojista pode deletar stories de sua loja"
ON stories_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);
```

**Validação em Frontend (`js/stories-upload.js`):**
```javascript
// Verificar se usuário é lojista
async function verificarSeEhLojista() {
    const loja = await obterMinhaLoja();
    if (!loja) {
        showError('Apenas lojistas podem postar stories');
        return false;
    }
    return true;
}
```

### ✅ RESULTADO APÓS CORREÇÕES
- Stories expiram automaticamente após 24h
- Apenas lojistas podem postar
- Cada lojista edita apenas suas próprias stories
- Banco limpo de dados antigos

---

## 4️⃣ FEED DE PROMOÇÕES

### ✅ O QUE JÁ EXISTE

**Tabela `promocoes_loja`:**
```
id, loja_id, titulo, descricao, preco_original, preco_promocional,
imagem_url, data_inicio, data_termino, ativa, likes, views, created_at
```

**Funcionalidades:**
- Upload de promoções ✅ (`promocoes-loja.html`)
- Visualização em feed ✅ (`index.html` → "Ofertas Quentes")
- Filtro por categoria ✅
- Busca de promoções ✅
- Curtidas ✅
- Modale com detalhes ✅

**Arquivos:**
- `js/script.js` - Renderização do feed
- `promocoes-loja.html` - Criar/editar promoção
- `index.html` - Exibição do feed

### ⚠️ O QUE PRECISA MELHORAR

1. **Separação: "Ofertas Quentes" vs "Ofertas da Semana":**
   - Código diferencia por data, mas não há lógica clara
   - "Quentes" = últimas 24h? "Semana" = últimos 7 dias?
   - Não está documentado

2. **Campo `ativa` não é usado:**
   - Existe mas nunca é setado para `false`
   - Promoções nunca ficam inativas manualmente
   - Após `data_termino`, deviam ser marcadas como `ativa = false`

3. **Falta validação de ownership:**
   - Qualquer lojista autenticado pode postar
   - Cada lojista pode deletar promoção de outro
   - Falta RLS policy

4. **Percentual de desconto não é armazenado:**
   - Tabela tem `preco_original` e `preco_promocional`
   - Mas desconto é calculado em frontend
   - Deveria ser cálculo centralizado

### 🔧 CORREÇÕES NECESSÁRIAS

**Documentar lógica em `js/script.js`:**
```javascript
/**
 * Ofertas Quentes: Promoções dos últimos 1 dia (ativa = true)
 * Ofertas da Semana: Promoções dos últimos 7 dias (ativa = true)
 * Expiradas: data_termino < TODAY (ativa = false)
 */
```

**RLS Policy:**
```sql
CREATE POLICY "Lojista pode postar promoções de sua loja"
ON promocoes_loja FOR INSERT
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Lojista pode editar suas promoções"
ON promocoes_loja FOR UPDATE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Lojista pode deletar suas promoções"
ON promocoes_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);
```

**Trigger (Auto-marcar expiradas):**
```sql
CREATE OR REPLACE FUNCTION mark_expired_promos()
RETURNS void AS $$
BEGIN
    UPDATE promocoes_loja 
    SET ativa = false 
    WHERE ativa = true AND data_termino < CURRENT_DATE;
END;
$$ LANGUAGE plpgsql;
```

### ✅ RESULTADO APÓS CORREÇÕES
- Lógica de Quentes vs Semana documentada
- Promoções expiradas marcadas como inativas automaticamente
- Cada lojista gerencia apenas suas próprias promoções
- RLS valida ownership

---

## 5️⃣ SUPABASE DATABASE

### ✅ O QUE JÁ EXISTE

**Tabelas:**
1. ✅ `comercios` (lojas)
2. ✅ `stories_loja` (stories)
3. ✅ `promocoes_loja` (promoções)
4. ✅ `likes` (curtidas)

**Relacionamentos:**
- ✅ stories_loja.loja_id → comercios.id
- ✅ promocoes_loja.loja_id → comercios.id
- ✅ likes.user_id → auth.users.id
- ✅ likes.story_id → stories_loja.id

**Índices:**
- ✅ Criados em campos principais

**Auth:**
- ✅ Supabase Auth integrado
- ✅ Usuários armazenados em auth.users

### ⚠️ O QUE PRECISA MELHORAR

1. **Faltam índices em alguns campos:**
   - `comercios.user_id` - sem índice (crítico para lookup)
   - `stories_loja.user_id` - não existe, uses loja_id
   - `promocoes_loja.user_id` - não existe

2. **Falta coluna `user_id` em comercios (crítico):**
   - Schema menciona `user_id` em comments
   - Mas não está claro se existe na tabela real

3. **Falta função RPC para incrementar views:**
   - Código chama `supabaseClient.rpc('incrementar_views')`
   - Função não está criada em setup.sql

4. **Falta validação de CASCADE:**
   - ON DELETE CASCADE está configurado
   - Deveria testar se deleta corretamente em cascata

5. **Sem categorias como tabela separada:**
   - Categorias são apenas strings em `comercios.categoria`
   - Deveria ser tabela `categorias` com ID

### 🔧 CORREÇÕES NECESSÁRIAS

**Verificar e ajustar schema (`docs/database/setup.sql`):**
```sql
-- Verificar se user_id existe em comercios
ALTER TABLE comercios ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
CREATE INDEX IF NOT EXISTS idx_comercios_user_id ON comercios(user_id);

-- Criar função RPC para incrementar views
CREATE OR REPLACE FUNCTION incrementar_views(loja_id BIGINT)
RETURNS void AS $$
BEGIN
    UPDATE comercios SET views = views + 1 WHERE id = loja_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Criar tabela de categorias
CREATE TABLE IF NOT EXISTS categorias (
    id SERIAL PRIMARY KEY,
    nome TEXT NOT NULL UNIQUE,
    descricao TEXT,
    ícone TEXT
);

INSERT INTO categorias (nome) VALUES 
('alimentacao'), ('roupas'), ('beleza'), ('saúde'), 
('tecnologia'), ('lazer'), ('serviços'), ('outros')
ON CONFLICT DO NOTHING;
```

### ✅ RESULTADO APÓS CORREÇÕES
- Índices otimizados para performance
- RPC functions funcionais
- Schema limpo e documentado
- Cascata de deletions funcionando

---

## 6️⃣ SUPABASE STORAGE

### ✅ O QUE JÁ EXISTE

**Buckets:**
- ✅ `stories` - Imagens de stories (público)
- ✅ `posts` - Imagens de posts/promoções (público)
- ✅ `avatars` - Logos de lojas (público)

**Funcionamento:**
- ✅ Upload em `js/stories-upload.js`
- ✅ URLs geradas corretamente
- ✅ Imagens exibidas com fallback

### ⚠️ O QUE PRECISA MELHORAR

1. **Falta limpeza de arquivos órfãos:**
   - Se story/promoção é deletada, imagem fica no Storage
   - Não há lógica para remover arquivos antigos
   - Storage cresce indefinidamente

2. **URLs devem ser dinâmicas:**
   - Código usa `https://storage.googleapis.com/` hardcoded em alguns lugares
   - Deveria usar função Supabase de URL

3. **Falta validação de permissões:**
   - Qualquer usuário pode baixar qualquer arquivo público
   - Isso está ok para imagens públicas, mas deveria documentar

4. **Falta policy para storage:**
   - Uploads devem ser validados por RLS
   - Apenas lojista pode fazer upload para sua loja

### 🔧 CORREÇÕES NECESSÁRIAS

**RLS Policies para Storage:**
```sql
-- Permitir leitura pública
CREATE POLICY "Public Read" ON storage.objects
    FOR SELECT USING (bucket_id IN ('stories', 'posts', 'avatars'));

-- Apenas lojista pode fazer upload de suas imagens
-- (Isso é mais complexo e requer função RPC ou middleware)
```

**Função para limpar arquivos órfãos:**
```sql
CREATE OR REPLACE FUNCTION cleanup_orphaned_files()
RETURNS void AS $$
DECLARE
    v_story_ids BIGINT[];
    v_promo_ids BIGINT[];
BEGIN
    -- Buscar IDs de stories válidas
    SELECT ARRAY_AGG(id) INTO v_story_ids FROM stories_loja;
    SELECT ARRAY_AGG(id) INTO v_promo_ids FROM promocoes_loja;
    
    -- Depois executar via Deno function para remover arquivos
    -- (Storage não tem SQL direto para delete)
END;
$$ LANGUAGE plpgsql;
```

### ✅ RESULTADO APÓS CORREÇÕES
- Arquivos órfãos removidos periodicamente
- URLs dinâmicas e centralizadas
- RLS policies em Storage
- Storage limpo e otimizado

---

## 7️⃣ POLÍTICAS DE SEGURANÇA (RLS)

### ✅ O QUE JÁ EXISTE

**RLS Habilitado em:**
- ✅ comercios
- ✅ stories_loja
- ✅ promocoes_loja
- ✅ likes

**Policies Básicas:**
- ✅ Qualquer um pode ler (SELECT)
- ✅ Autenticados podem inserir (INSERT)
- ✅ Usuário pode curtir (likes com validação)

### ⚠️ O QUE PRECISA MELHORAR

1. **Falta validação de ownership em UPDATE/DELETE:**
   - Políticas atuais: apenas INSERT restringe
   - UPDATE/DELETE: qualquer autenticado pode fazer
   - CRÍTICO: Um lojista pode editar/deletar dados de outro

2. **RLS é permissivo demais:**
   - `auth.role() = 'authenticated'` para insert
   - Deveria ser: apenas se é dono (via user_id)

3. **Falta política para leitura privada:**
   - Tudo é público (está certo para app)
   - Mas se houver dados privados, falta proteção

### 🔧 CORREÇÕES NECESSÁRIAS

**RLS Policies Completas:**
```sql
-- Comercios: Qualquer um lê, só dono edita
CREATE POLICY "Comercios - Lojista edita sua loja"
ON comercios FOR UPDATE
USING (auth.uid()::text = user_id::text);

CREATE POLICY "Comercios - Lojista deleta sua loja"
ON comercios FOR DELETE
USING (auth.uid()::text = user_id::text);

-- Stories: Qualquer um lê, só lojista de sua loja postaPostsDelete
CREATE POLICY "Stories - Lojista posta em sua loja"
ON stories_loja FOR INSERT
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Stories - Lojista deleta suas stories"
ON stories_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- Promos: Mesma lógica que stories
CREATE POLICY "Promos - Lojista posta em sua loja"
ON promocoes_loja FOR INSERT
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Promos - Lojista edita suas promos"
ON promocoes_loja FOR UPDATE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

CREATE POLICY "Promos - Lojista deleta suas promos"
ON promocoes_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- Likes: Validação extra (já existe parcial)
CREATE POLICY "Likes - Usuário curte com seu ID"
ON likes FOR INSERT
WITH CHECK (auth.uid() = user_id);
```

### ✅ RESULTADO APÓS CORREÇÕES
- Segurança em todos os níveis (banco)
- Cada usuário edita apenas seus dados
- RLS é restritivo e seguro

---

## 8️⃣ FRONTEND

### ✅ O QUE JÁ EXISTE

**Páginas Principais:**
- ✅ `index.html` - Home com stories e feed
- ✅ `explorar.html` - Explore lojas por categoria
- ✅ `favoritos.html` - Lojas favoritadas
- ✅ `perfil.html` - Perfil do lojista
- ✅ `comercio.html` - Página pública de loja
- ✅ `stories.html` - Página de stories
- ✅ `auth.html` - Login/registro genérico
- ✅ `login-loja.html` - Login de lojista
- ✅ `cadastro.html` - Registro de loja

**Funcionalidades:**
- ✅ Stories em scroll horizontal
- ✅ Feed de promoções (carrossel)
- ✅ Modal fullscreen para stories
- ✅ Busca de lojas/promoções
- ✅ Curtidas (likes)
- ✅ Filtro por categoria
- ✅ Menu inferior (navegação)
- ✅ PWA (offline support)
- ✅ Service Worker

### ⚠️ O QUE PRECISA MELHORAR

1. **INDICADOR "XX pessoas vendo agora" DEVE SER REMOVIDO:**
   - Localização: `index.html` linhas 72-81
   - Função: `startLiveCounter()` em `script.js`
   - **DEVE SER REMOVIDO COMPLETAMENTE** (conforme solicitado)

2. **Estrutura de JS está dispersa:**
   - `script.js` - Core (2000+ linhas)
   - `lojas-supabase.js` - Lojas
   - `stories-upload.js` - Upload stories
   - `curtidas.js` - Likes
   - `content-alert.js` - Alertas
   - Mais 6 arquivos...
   - **DEVERIA SER:** modularizado em pastas por funcionalidade

3. **Duplicação de funcionalidades:**
   - `init-loja.js` e `lojas-supabase.js` fazem coisas similares
   - `script.js` tem funções de renderização espalhadas
   - Deveria consolidar

4. **Falta validação consistente:**
   - Alguns forms validam em JS
   - Outros não
   - Deveria ter module de validação central

5. **Styling está todo em `css/style.css` (5000+ linhas):**
   - Deveria ser dividido por página/componente
   - Difícil manter

6. **Código morto:**
   - Refs a `admin.js` que não existe
   - Refs a `/admin` folder que está vazio
   - Pode ser limpO

### 🔧 CORREÇÕES NECESSÁRIAS

#### 1. Remover Indicador "Pessoas vendo agora"

**Remover de `index.html` (linhas 71-81):**
```diff
- <!-- Contador de Visitas (Aparece 1x por minuto) - SOBREPOSTO NOS STORIES -->
- <div id="liveCounter" ...>
-     ...
- </div>
```

**Remover de `js/script.js` (linhas 1240-1291):**
```diff
- function startLiveCounter() { ... }
- document.addEventListener('DOMContentLoaded', startLiveCounter);
```

#### 2. Consolidar Estrutura JS

**Estrutura proposta:**
```
js/
├── core/
│   ├── app.js (inicialização)
│   ├── state.js (estado global)
│   └── config.js (configurações)
├── auth/
│   ├── auth-service.js (login/logout)
│   └── role-service.js (verificação de roles)
├── stores/
│   ├── store-service.js (CRUD de lojas)
│   └── store-ui.js (renderização)
├── stories/
│   ├── stories-service.js (CRUD)
│   ├── stories-upload.js (upload)
│   └── stories-ui.js (renderização)
├── promotions/
│   ├── promo-service.js (CRUD)
│   ├── promo-ui.js (renderização)
│   └── promo-filter.js (filtros)
├── ui/
│   ├── rendering.js (funções render gerais)
│   ├── modals.js (modal logic)
│   └── validation.js (formulários)
└── utils/
    ├── supabase.js (client)
    ├── storage.js (storage URLs)
    └── messages.js (alertas)
```

**MAS IMPORTANTE: NÃO QUEBRAR NADA**
- Manter código atual funcional
- Migrar gradualmente para nova estrutura
- Não alterar nomes de funções usadas externamente

#### 3. Remover Código Morto

**Remover referências a admin que não funcionam:**
- Refs em `js/script.js` para `admin.html`
- Remover `/admin` folder se vazio
- Remover `js/admin.js` se existir e não é usado

**Manter para referência futura, mas não usar:**
- Documentação histórica (em /docs)

### ✅ RESULTADO APÓS CORREÇÕES
- Indicador "pessoas vendo" removido
- JS modularizado (gradualmente)
- Código morto limpo
- Frontend mais manutenível

---

## 9️⃣ CONSOLIDAÇÃO E LIMPEZA DE PASTAS

### 📂 ANALISE ATUAL

**Pastas Principais:**
```
/js          - Lógica (16 arquivos JS)
/css         - Estilos (1 arquivo)
/data        - JSON local (4 arquivos vazios)
/docs        - Documentação (5 dirs)
/assets/img  - Imagens
/
```

**Pastas/Arquivos Desnecessários (História/Testes):**
```
00_COMECE_AQUI_*.md (múltiplos)
00_LEIA_*.md (múltiplos)
ALERTA_SIMPLES_IMPLEMENTADO.md
CORRECOES_*.md (múltiplos)
TESTE_*.html (histórico)
VERIFICACAO_*.md (múltiplos)
GIT_COMMITS_SUGERIDOS.txt
TL_DR_*.txt (múltiplos)
VISUAL_ANTES_DEPOIS_*.txt
```

### ⚠️ O QUE DEVE SER REMOVIDO

**Documentação Histórica (Seguro remover):**
- Tudo que começa com `00_`, `COMECE_`, `LEIA_`
- Tudo que começa com `CORRECOES_`, `VERIFICACAO_`
- Todos os `TL_DR_*.txt`
- `VISUAL_ANTES_DEPOIS_*.txt`
- `GIT_COMMITS_SUGERIDOS.txt`
- Total: ~50+ arquivos

**Teste HTML (Seguro remover):**
- `teste-*.html` (7 arquivos)
- `TESTE_*.html` (1 arquivo)

**Pastas Vazias:**
- `/admin` se estiver vazio

### ✅ O QUE DEVE SER MANTIDO

**Estrutura Essencial:**
```
/
├── index.html (home)
├── explorar.html
├── favoritos.html
├── perfil.html
├── comercio.html
├── stories.html
├── stories-upload.html
├── stories-loja.html
├── auth.html
├── login-loja.html
├── cadastro.html
├── suporte.html
├── recuperar-senha.html
├── resetar-senha.html
├── planos.html
├── deletar-publicacoes.html
├── promocoes-loja.html
├── js/ (all files)
├── css/style.css
├── data/ (even if empty)
├── assets/img/
├── docs/ (documentation)
├── manifest.json
├── sw.js
├── favicon.ico
└── README.md
```

**Documentação a Manter:**
- `/docs/*` - Documentação técnica atual
- `README.md` - Descrição geral
- Criar um novo: `SETUP_AUDITORIA.md` (este documento)

### 🔧 PLANO DE LIMPEZA

**Fase 1: Criar Manifesto**
- Documentar tudo que será removido
- Fazer backup (git commit)

**Fase 2: Remover**
- Remover arquivos históricos
- Remover testes HTML
- Remover pastas vazias

**Fase 3: Verificar**
- Testar site (não quebrou?)
- Commit final

---

## 🎯 RESUMO FINAL: O QUE FAZER AGORA

### ✅ IMPLEMENTAR (Melhorias Críticas)

1. **Remover "pessoas vendo agora"**
   - Localização: `index.html` + `js/script.js`
   - Tempo: 5 min
   - Risco: ZERO

2. **Corrigir RLS Policies no Supabase**
   - Adicionar validação de ownership
   - Tabelas: comercios, stories_loja, promocoes_loja
   - Tempo: 20 min
   - Risco: BAIXO (apenas adiciona segurança)

3. **Adicionar user_id a comercios (se falta)**
   - Criar índice em user_id
   - Criar função RPC incrementar_views
   - Tempo: 10 min
   - Risco: BAIXO

4. **Adicionar função centralizada de Role**
   - `getUserRole()` em `js/auth.js`
   - Cache em localStorage
   - Tempo: 10 min
   - Risco: ZERO

### ⚠️ MELHORAR (Nice to Have)

5. **Modularizar JS**
   - Criar estrutura de pastas
   - Migrar gradualmente
   - Tempo: 2-3 horas
   - Risco: MÉDIO (refactoring)

6. **Limpar CSS**
   - Dividir por componente
   - Tempo: 1-2 horas
   - Risco: MÉDIO

7. **Adicionar categorias como tabela**
   - Criar schema
   - Migrar dados
   - Tempo: 30 min
   - Risco: BAIXO

### 🧹 LIMPEZA (Totalmente Seguro)

8. **Remover documentação histórica**
   - Remover 50+ arquivos de documentação
   - Remover 7-8 arquivos teste-*.html
   - Tempo: 5 min
   - Risco: ZERO

9. **Remover código morto**
   - Admin references
   - Pasta /admin vazia
   - Tempo: 5 min
   - Risco: ZERO

---

## 📊 IMPACTO GERAL

### Antes da Auditoria
- ✅ Funcional
- ⚠️ Segurança parcial
- ⚠️ Estrutura dispersa
- ❌ 50+ arquivos históricos desnecessários

### Depois da Auditoria
- ✅ Funcional (mantém)
- ✅ Segurança completa (adiciona RLS)
- ✅ Estrutura clara (modularizada)
- ✅ Limpo de histórico (-50 arquivos)
- ✅ Pronto para produção e evolução

---

## ✅ CONCLUSÃO

**PromoCity é um projeto SAUDÁVEL:**
- Core funcional ✅
- Arquitetura básica ok ✅
- Integração Supabase funcional ✅

**Melhorias necessárias:**
- Segurança (RLS) - Crítica
- Remoção de historico - Limpeza
- Modularização JS - Manutenibilidade

**Próximo passo:** Executar implementação de correções.

---

**Documento Preparado:** 27 de Dezembro de 2025  
**Status:** Pronto para Implementação  
**Versão:** 1.0
