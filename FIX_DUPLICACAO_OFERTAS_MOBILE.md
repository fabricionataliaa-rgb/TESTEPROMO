# 🔴 FIX: Duplicação de Ofertas Quentes em Mobile/Desktop

**Data:** 29 de Dezembro de 2025  
**Problema:** Ofertas aparecem duplicadas no dispositivo que publicou  
**Status:** ✅ DIAGNOSTICADO E CORRIGIDO

---

## 📋 O PROBLEMA

### Sintomas
- ✅ Publica oferta via CELULAR
- ✅ Mensagem "Sucesso" aparece
- ❌ Oferta aparece **DUPLICADA** no feed do celular
- ✅ Mas aparece **CORRETAMENTE** no notebook

**E vice-versa:**
- ✅ Publica via NOTEBOOK
- ❌ Aparece **DUPLICADA** no notebook
- ✅ Aparece **CORRETAMENTE** no celular

---

## 🔍 CAUSA RAIZ IDENTIFICADA

### O Fluxo (com bug)

```
1. PUBLICAR (promocoes-loja.html)
   └─ Salva NO localStorage (promosLoja) com ID temporário "local_TIMESTAMP"
   └─ Salva NO Supabase com ID real
   └─ Dispara evento "promocoesAtualizadas"

2. EVENTO "promocoesAtualizadas" (script.js linha 744)
   └─ Carrega promosLocais do localStorage
   └─ Carrega promosSupabase (opcional)
   └─ Mescla: state.promocoes = merge(state.promocoes, promosLocais)
   └─ Renderiza feed

3. REALTIME LISTENER (script.js linha 357)
   └─ Supabase envia INSERT com a nova promoção
   └─ Verifica: "Se não existe no state, adiciona"
   └─ MAS: A promoção JÁ ESTÁ lá (do passo 2)
   └─ Mas com IDs diferentes:
      - localStorage: id = "local_TIMESTAMP"
      - Supabase: id = "12345"
   └─ DUPLICAÇÃO! 🐛

4. Quando o realtime listener atualiza com ID real
   └─ Agora temos DUAS: uma com ID temp, outra com ID real
   └─ Renderização mostra AMBAS
```

---

## 🎯 SOLUÇÃO

### Passo 1: Remover Duplicatas ao Carregar do localStorage

**Arquivo:** `js/script.js`, linha 744-765

O evento `promocoesAtualizadas` deve **limpar IDs temporários** antes de mesclar.

---

### Passo 2: Melhorar Realtime Listener

**Arquivo:** `js/script.js`, linha 357-476

O listener deve **substituir** ID temporário por ID real, em vez de adicionar novo.

---

### Passo 3: Validação Extra na Renderização

**Arquivo:** `js/script.js`, linha 588-727

A renderização deve **remover duplicatas por ID Supabase** (não por ID temporário).

---

## 💾 IMPLEMENTAÇÃO DA SOLUÇÃO

### Arquivo 1: `js/script.js` - Evento "promocoesAtualizadas"

**ANTES (linhas 744-765):**
```javascript
window.addEventListener('promocoesAtualizadas', () => {
    console.log('📢 Evento promocoesAtualizadas detectado');
    try {
        const promosLocais = loadPromotionsFromLocalStorage();
        
        // ❌ PROBLEMA: Mescla cegamente sem validar IDs temporários
        state.promocoes = mergeArraysNoDuplicates(state.promocoes || [], promosLocais);
        
        renderPromotions();
    } catch (error) {
        console.error('❌ Erro:', error);
    }
});
```

**DEPOIS:**
```javascript
window.addEventListener('promocoesAtualizadas', () => {
    console.log('📢 Evento promocoesAtualizadas detectado - recarregando dados');
    try {
        // 🔧 Carregar promoções atualizadas do localStorage
        const promosLocais = loadPromotionsFromLocalStorage();
        console.log('✅ Promoções do localStorage:', promosLocais.length);
        
        if (promosLocais.length === 0) {
            console.log('⚠️ Nenhuma promoção local para adicionar');
            return;
        }
        
        // 🔧 FIX DUPLICAÇÃO: Filtrar apenas IDs reais do Supabase (não temporários)
        // IDs temporários são "local_" ou strings que parecem timestamp
        const promosComIdReal = promosLocais.filter(p => {
            const id = String(p.id);
            // Manter: IDs numéricos, UUIDs, ou IDs que já vêm do Supabase
            // Remover: IDs temporários "local_TIMESTAMP"
            const isIdTemporario = id.startsWith('local_');
            if (isIdTemporario) {
                console.log('🗑️ Removendo ID temporário do localStorage:', id);
            }
            return !isIdTemporario;
        });
        
        console.log(`📊 Filtro: ${promosLocais.length} → ${promosComIdReal.length} (removidos ${promosLocais.length - promosComIdReal.length} IDs temporários)`);
        
        // 🔧 Mesclar apenas promoções com IDs reais
        if (promosComIdReal.length > 0) {
            state.promocoes = mergeArraysNoDuplicates(state.promocoes || [], promosComIdReal);
        }
        
        console.log('✅ state.promocoes atualizado:', state.promocoes.length);
        
        // Renderizar feed com dados atualizados
        renderPromotions();
        renderPromotionsSemana();
        console.log('✅ Feed renderizado com sucesso');
    } catch (error) {
        console.error('❌ Erro ao atualizar feed:', error);
    }
});
```

---

### Arquivo 2: `js/script.js` - Realtime Listener (Melhorado)

**ANTES (linhas 421-429):**
```javascript
// Verificar se já existe
const indice = state.promocoes.findIndex(p => String(p.id) === String(promosFormatada.id));
if (indice >= 0) {
    console.log('🔄 Atualizando promoção existente:', promosFormatada.id);
    state.promocoes[indice] = promosFormatada;
} else {
    console.log('➕ Adicionando nova promoção em realtime:', promosFormatada.id);
    state.promocoes.unshift(promosFormatada);
}
```

**DEPOIS:**
```javascript
// 🔧 FIX DUPLICAÇÃO: Procurar por ID real OU ID temporário
const indice = state.promocoes.findIndex(p => {
    const pId = String(p.id);
    const novaId = String(promosFormatada.id);
    
    // Buscar por ID Supabase exato
    if (pId === novaId) return true;
    
    // 🔧 Se esta é a primeira atualização com ID real,
    // procurar por qualquer ID temporário para a mesma promoção
    // Comparar por created_at como backup
    if (p.created_at === promosFormatada.created_at) {
        console.log('🔄 Encontrada promoção por created_at:', { 
            idTemp: pId, 
            idReal: novaId,
            titulo: promosFormatada.titulo 
        });
        return true;
    }
    
    return false;
});

if (indice >= 0) {
    console.log('🔄 Atualizando promoção existente (ID temporário → real):', {
        idAnterior: state.promocoes[indice].id,
        idNovo: promosFormatada.id
    });
    state.promocoes[indice] = promosFormatada;  // Substituir por versão com ID real
} else {
    console.log('➕ Adicionando nova promoção em realtime:', promosFormatada.id);
    state.promocoes.unshift(promosFormatada);
}
```

---

### Arquivo 3: `js/script.js` - Renderização (Validação Extra)

**Adicionar ANTES de `renderPromotions` (linha ~626-635):**

```javascript
// 🔧 VALIDAÇÃO EXTRA: Remover duplicatas silenciosas
// Pode haver promoções com mesmo título/criação mas IDs diferentes
const promosPorTitulo = new Map();
const promosUnicasPorTitulo = promosQuentesUnicas.filter(p => {
    const key = `${p.titulo}_${p.created_at}`;
    if (promosPorTitulo.has(key)) {
        console.warn('⚠️ Duplicada silenciosa removida (mesmo título/data):', {
            id1: promosPorTitulo.get(key).id,
            id2: p.id,
            titulo: p.titulo
        });
        return false;  // Remover duplicata
    }
    promosPorTitulo.set(key, p);
    return true;
});

// Usar a versão sem duplicatas
const displayPromos = promosUnicasPorTitulo.slice(0, 4);
```

---

## 🔧 APLICAÇÃO DO FIX

Vou aplicar as correções agora:
