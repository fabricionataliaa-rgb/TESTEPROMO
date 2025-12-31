# 🔧 Configuração de FRONTEND_URL

**Data:** 22/12/2025  
**Status:** ✅ Implementado  
**Arquivo Principal:** `js/frontend-url-config.js`

---

## 📋 O Que Foi Alterado

### Arquivos Modificados
- ✅ `recuperar-senha.html` — Usa `FRONTEND_URL_CONFIG.buildUrl()` para reset
- ✅ `cadastro.html` — Usa `FRONTEND_URL_CONFIG.buildUrl()` para confirmação de email
- ✅ **NOVO** `js/frontend-url-config.js` — Configuração centralizada de URL

### O Que Mudou no Código
**Antes:**
```javascript
redirectTo: `${window.location.origin}/resetar-senha.html`
emailRedirectTo: window.location.origin + '/perfil.html'
```

**Depois:**
```javascript
const resetUrl = FRONTEND_URL_CONFIG.buildUrl('/resetar-senha.html');
const confirmationUrl = FRONTEND_URL_CONFIG.buildUrl('/perfil.html');
```

---

## 🚀 Configuração em Produção

### Opção 1: Usar Variável de Ambiente (Recomendado)

**Em um arquivo `.env` ou na configuração do servidor:**
```env
REACT_APP_FRONTEND_URL=https://seu-dominio-real.com
```

**Como funciona:**
1. O script detecta `process.env.REACT_APP_FRONTEND_URL`
2. Se encontrar, usa esse valor
3. Se não, usa `window.location.origin` como fallback

### Opção 2: Injetar no HTML (Alternativa)

**No seu `index.html` ou `<head>` comum:**
```html
<script>
    window.FRONTEND_URL = 'https://seu-dominio-real.com';
</script>
<script src="js/frontend-url-config.js"></script>
```

### Opção 3: Usar Automaticamente (Padrão)

**Sem fazer nada!** O script usa `window.location.origin` automaticamente:
- Em localhost → `http://localhost:3000`
- Em produção → `https://seu-dominio.com`

---

## 🔍 Como Funciona

```javascript
// Ordem de prioridade:
1. process.env.REACT_APP_FRONTEND_URL (variável de ambiente)
2. window.FRONTEND_URL (injetado no HTML)
3. window.location.origin (detectado automaticamente) ← PADRÃO
4. http://localhost:3000 (fallback final)
```

---

## ✅ Configurar no Supabase (IMPORTANTE!)

**O código está correto, mas Supabase também precisa saber as URLs:**

1. Abra **Supabase Dashboard**
2. Vá para **Authentication → Providers → Email**
3. Seção **Redirect URLs**, adicione:
   ```
   http://localhost:3000/resetar-senha.html
   http://localhost:3000/perfil.html
   https://seu-dominio-real.com/resetar-senha.html
   https://seu-dominio-real.com/perfil.html
   ```
4. **Clique em "Save"**

---

## 🧪 Testar

### Localhost
```
Acesse: http://localhost:3000/recuperar-senha.html
Abra DevTools (F12) → Console
Verifique a mensagem:
✅ "ℹ️ Frontend URL configurado: http://localhost:3000"
```

### Produção
```
Acesse: https://seu-dominio.com/recuperar-senha.html
Abra DevTools (F12) → Console
Verifique a mensagem:
✅ "ℹ️ Frontend URL configurado: https://seu-dominio.com"
```

---

## 🔄 Reverter (Se Necessário)

**Restaurar versão anterior:**

1. Remover `<script src="js/frontend-url-config.js"></script>` dos arquivos
2. Restaurar em `recuperar-senha.html` (linha ~252):
   ```javascript
   redirectTo: `${window.location.origin}/resetar-senha.html`
   ```
3. Restaurar em `cadastro.html` (linha ~419):
   ```javascript
   emailRedirectTo: window.location.origin + '/perfil.html'
   ```
4. Deletar `js/frontend-url-config.js` (opcional)

**Tudo volta ao estado anterior em 2 minutos!**

---

## 📊 Debug

**Para ativar logs detalhados:**

Abra DevTools (F12) → Console ao usar recuperação de senha ou cadastro.

Você verá:
```
ℹ️ Frontend URL configurado: https://seu-dominio.com
[FRONTEND_URL] Reset de Senha: https://seu-dominio.com/resetar-senha.html?[REDACTED]
```

Os tokens são mascarados por segurança.

---

## ⚠️ Notas de Segurança

- ✅ URLs nunca são hardcoded
- ✅ Tokens são mascarados nos logs
- ✅ Funciona tanto em HTTP (localhost) quanto HTTPS (produção)
- ✅ Compatível com qualquer domínio
- ✅ Reversível em 2 minutos

---

## 📞 Próximas Ações

1. **Teste em localhost** ← Confirme que ainda funciona
2. **Configure variável no Supabase** ← Se disponível no seu host
3. **Deploy em produção** ← Deve funcionar automaticamente
4. **Teste link de reset em produção** ← Valide que chega ao domínio correto

---

**Preparado para TAREFA 3 — TESTE? (Aguardando confirmação)**
