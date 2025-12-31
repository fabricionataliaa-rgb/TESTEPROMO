# 🔧 Configuração Supabase

Guia para configurar credenciais e criar tabelas no Supabase.

## 1️⃣ Criar Conta

1. Acesse [supabase.com](https://supabase.com)
2. Clique "Sign Up"
3. Use email + senha ou GitHub/Google
4. Crie um novo projeto:
   - Nome: `PromoCity`
   - Região: `South America (São Paulo)`
5. Aguarde ~2 minutos

## 2️⃣ Copiar Credenciais

1. Vá para **Settings → API**
2. Copie:
   - **Project URL** (ex: `https://abcdef.supabase.co`)
   - **anon public key**

3. Abra `js/supabase-config.js` e atualize:
```javascript
const SUPABASE_URL = 'https://seu-projeto.supabase.co';
const SUPABASE_ANON_KEY = 'sua_chave_aqui';
```

## 3️⃣ Criar Tabelas

Vá para **SQL Editor** e execute os scripts:

### Script 1: Tabelas Base
```sql
-- Ver arquivo: docs/database/setup.sql
```

## 4️⃣ Criar Buckets de Storage

1. Vá para **Storage**
2. Clique **"New Bucket"** para cada:
   - `stories` (Public)
   - `posts` (Public)
   - `avatars` (Public)

## 5️⃣ Configurar Políticas de Segurança

Para cada bucket:
1. Clique no bucket
2. Clique aba **"Policies"**
3. Clique **"New Policy"**
4. Configure conforme necessário

---

**Pronto!** Seu app está conectado ao Supabase. 🎉
