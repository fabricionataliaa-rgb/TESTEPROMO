# ✅ IMPLEMENTAÇÃO DE MELHORIAS - PromoCity

**Data:** 27 de Dezembro de 2025  
**Status:** EM PROGRESSO  
**Versão:** 1.0

---

## 📋 CHECKLIST DE IMPLEMENTAÇÃO

### ✅ COMPLETADO

- [x] **Análise Completa** - Auditoria de funcionalidades criada
- [x] **Remover Indicador "Pessoas Vendo Agora"**
  - [x] HTML removido de `index.html`
  - [x] Função `startLiveCounter()` removida de `js/script.js`
  - [x] Zero impacto no resto do código
  
- [x] **Funções de Role-Based Access Control**
  - [x] `getUserRole()` - Determina role do usuário
  - [x] `isStoreOwner()` - Verifica se é lojista
  - [x] `isAuthenticated()` - Verifica autenticação
  - [x] `requireAuth()` - Força autenticação
  - [x] `requireStoreOwner()` - Força ser lojista
  - [x] `cacheUserRole()` - Cache local de role
  - [x] `getCachedUserRole()` - Obter role do cache
  - [x] Auto-atualizar cache quando auth muda
  
- [x] **Validação de Ownership em Stories**
  - [x] `stories-upload.js` agora valida se é lojista
  - [x] Redireciona para `cadastro.html` se não tem loja
  - [x] Salva `window.currentStoreId` para referência
  
- [x] **Documento de RLS Policies**
  - [x] Arquivo `docs/database/RLS_POLICIES_SEGURANCA.sql` criado
  - [x] Todas as 10 policies documentadas
  - [x] Instruções de teste incluídas

### ⏳ PENDENTE

- [ ] **Aplicar RLS Policies no Supabase**
  - [ ] Executar SQL em Supabase SQL Editor
  - [ ] Testar cada policy
  - [ ] Validar sem quebrar app

- [ ] **Adicionar Campo `user_id` a `comercios`**
  - [ ] Executar migration no Supabase
  - [ ] Criar índice
  - [ ] Migrar dados existentes

- [ ] **Criar Função RPC `incrementar_views`**
  - [ ] Executar SQL no Supabase
  - [ ] Testar chamada RPC
  
- [ ] **Criar Tabela de Categorias**
  - [ ] Criar tabela separada
  - [ ] Migrar dados
  - [ ] Atualizar referências em código

- [ ] **Adicionar Trigger de Auto-Delete Stories**
  - [ ] Criar função SQL
  - [ ] Criar cron job (se Supabase suportar)
  
- [ ] **Validação de Ownership em Promotions**
  - [ ] Adicionar check em `promocoes-loja.html`
  - [ ] Validar no upload
  - [ ] Validar antes de deletar

- [ ] **Modularizar Estrutura JS** (Opcional)
  - [ ] Criar pasta `/js/modules`
  - [ ] Organizar por funcionalidade
  - [ ] Atualizar imports

- [ ] **Limpar Documentação Histórica**
  - [ ] Listar todos os arquivos a remover
  - [ ] Fazer backup
  - [ ] Remover 50+ arquivos
  - [ ] Remover pastas vazias

- [ ] **Testes Finais**
  - [ ] Testar home (stories + feed)
  - [ ] Testar login/logout
  - [ ] Testar upload de stories
  - [ ] Testar upload de promoções
  - [ ] Testar curtidas
  - [ ] Testar como visitor
  - [ ] Testar como lojista
  - [ ] Verificar console (sem erros)

---

## 🔧 PRÓXIMO PASSO: RLS POLICIES

### Como Aplicar as Policies

1. **Abrir Supabase Dashboard**
   - Ir para SQL Editor
   - Conectar ao projeto PromoCity

2. **Copiar conteúdo de `docs/database/RLS_POLICIES_SEGURANCA.sql`**

3. **Executar linha por linha (não tudo de uma vez)**
   - Começar por COMERCIOS
   - Depois STORIES_LOJA
   - Depois PROMOCOES_LOJA
   - Depois LIKES

4. **Testar após cada policy**
   - Não testa "cega", valida cada uma
   - Se quebrar, remover e revisar

5. **Verificar em "Auth" > "Policies"**
   - Deve ter 15+ policies
   - Todas as tabelas devem ter RLS = ON

### O que NÃO fazer

❌ Não executar tudo de uma vez  
❌ Não remover policies antigas sem testar  
❌ Não usar copy-paste cego (ler antes de colar)  
❌ Não testar com dados reais em produção  

---

## 📊 ANTES E DEPOIS

### Antes da Implementação
```
❌ Indicador "pessoas vendo" desnecessário
❌ Qualquer lojista pode editar outra loja
❌ Sem validação centralizada de role
❌ RLS policies incompletas
❌ Sem verificação de ownership
```

### Depois da Implementação
```
✅ Indicador removido
✅ Cada lojista edita apenas sua loja
✅ Functions centralizadas para role
✅ RLS policies robustas
✅ Validação de ownership em upload
✅ Pronto para escalar
```

---

## 🧪 TESTES A FAZER

### Teste 1: Verificar Remoção do Indicador
```
1. Abrir index.html
2. Verificar não há elemento "liveCounter" no HTML
3. Verificar console não tem erros sobre startLiveCounter
✅ Esperado: Sem indicador, sem erros
```

### Teste 2: Verificar Functions de Role
```javascript
// No console do navegador:
await getUserRole()           // Deve retornar 'visitor', 'authenticated', ou 'store_owner'
await isAuthenticated()        // Deve retornar false (se não logado)
await isStoreOwner()           // Deve retornar false (se não logado)
getCachedUserRole()            // Deve retornar valor do localStorage
```

### Teste 3: Verificar Validação em Stories
```
1. Fazer logout
2. Ir para http://localhost/stories-upload.html (ou servidor)
3. Deve redirecionar para auth.html
4. Fazer login como visitor (sem loja)
5. Ir para stories-upload.html novamente
6. Deve redirecionar para cadastro.html
✅ Esperado: Redireciona corretamente
```

### Teste 4: Após RLS Policies
```
1. Fazer login como lojista A
2. Postar story
3. Fazer logout
4. Fazer login como lojista B
5. Tenta editar story de A (via console ou API)
6. Deve falhar com erro de RLS
✅ Esperado: ❌ Erro de permissão (não consegue editar)
```

---

## 📝 NOTAS TÉCNICAS

### Por que remover o indicador?

O indicador "XX pessoas vendo agora" é:
- ❌ Fake (números aleatórios entre 45-289)
- ❌ Sem propósito real
- ❌ Distrai do conteúdo
- ✅ Melhor usar analytics real (Google Analytics, Mixpanel)

### Por que RLS é crítico?

Sem RLS:
- Qualquer lojista pode deletar promoção do concorrente
- Dados fica vulneráveis
- App não é seguro

Com RLS:
- Banco de dados valida ownership
- Mesmo se frontend for hackeado, backend protege
- Defesa em profundidade

### Por que role centralizado?

Evita:
- Duplicação de lógica
- Inconsistências
- Bugs de autorização

Permite:
- Reuso em todo o código
- Testes centralizados
- Fácil adicionar novos roles no futuro

---

## 🎯 OBJETIVO FINAL

✅ **PromoCity Seguro**
- Backend validado com RLS
- Frontend rejeita não-autorizados
- Dados protegidos em profundidade

✅ **PromoCity Limpo**
- Sem código desnecessário
- Sem indicadores fake
- Sem pastas vazias

✅ **PromoCity Mantível**
- Funções centralizadas
- Código organizado
- Documentação clara

---

## 📞 PRÓXIMOS PASSOS

1. **Hoje:**
   - Aplicar RLS Policies
   - Testar cada uma
   - Validar sem quebrar

2. **Amanhã:**
   - Adicionar campo user_id
   - Criar função RPC
   - Implementar auto-delete

3. **Esta semana:**
   - Modularizar JS (opcional)
   - Limpar documentação
   - Testes finais

4. **Semana que vem:**
   - Deply para produção
   - Monitorar
   - Recolher feedback

---

**Documento preparado:** 27 de Dezembro de 2025  
**Próximo update:** Após aplicar RLS  
**Status:** Pronto para próximo passo
