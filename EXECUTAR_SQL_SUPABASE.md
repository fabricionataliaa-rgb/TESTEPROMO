# ⚡ Como Executar o SQL Corrigido no Supabase

## Passos Imediatos

### 1. Abra o Supabase
- Acesse: https://supabase.com
- Faça login na sua conta
- Selecione seu projeto

### 2. Vá para SQL Editor
- No menu lateral, clique em **SQL Editor**
- Você verá um editor de código vazio

### 3. Execute o Script
```
Opção A: Copiar o código
1. Abra o arquivo: FIX_RLS_SECURITY_CORRIGIDO.sql
2. Copie TODO o código (Ctrl+A, depois Ctrl+C)
3. Cole no Supabase SQL Editor (Ctrl+V)
4. Clique em "Executar" ou pressione Ctrl+Enter
```

```
Opção B: Upload do arquivo (se o Supabase permitir)
1. Procure por opção "Import" no SQL Editor
2. Selecione FIX_RLS_SECURITY_CORRIGIDO.sql
3. Execute
```

## O Que Este Script Faz

✅ Remove policies antigas (se existirem)  
✅ Cria policies novas e corretas  
✅ Ativa Row Level Security (RLS) em todas as tabelas  
✅ Sem conflitos de "policy already exists"  

## Tabelas Que Serão Protegidas

- **posts** - Controle de publicações
- **likes** - Sistema de curtidas
- **planos** - Planos/ofertas
- **promocoes** - Promoções de lojas
- **comercios** - Dados das lojas
- **curtidas** - Tabela de curtidas (se existir)

## Se Aparecer Erro

### ❌ "Relation does not exist"
A tabela não existe. Isso é normal se a tabela não foi criada ainda. O script usa `IF EXISTS` para evitar erros.

### ❌ "Policy already exists"
Isso não deveria acontecer porque o script faz `DROP POLICY IF EXISTS` primeiro. Se acontecer:
1. Vá manualmente ao Dashboard > Auth > Policies
2. Delete as policies antigas
3. Tente executar o script novamente

### ✅ Sucesso
Se não houver erro vermelho, tudo funcionou!

## Próximos Passos

Depois de executar:
1. Recarregue a página da aplicação (Ctrl+F5)
2. Teste login, postagens, curtidas
3. Abra F12 para verificar console

---
**Arquivo Original:** FIX_RLS_SECURITY_CORRIGIDO.sql  
**Data:** 20/12/2025
