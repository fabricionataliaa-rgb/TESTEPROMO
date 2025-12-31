# ✅ TESTE: Fix de Duplicação de Ofertas

**Data:** 29 de Dezembro de 2025  
**Status:** Pronto para testar

---

## 🧪 TESTE RÁPIDO (10 minutos)

### Passo 1: Preparar Ambiente

```javascript
// F12 → Console

// Limpar tudo
localStorage.clear()
location.reload()

// Esperar 3 segundos para carregar página
```

---

### Passo 2: Publicar via CELULAR (ou simulado)

**Método A: Em dispositivo mobile real**
1. Ir para Perfil → Promoção Quente
2. Preencher:
   - Título: `TESTE DUPLO 🔴`
   - Descrição: `Teste de duplicação`
   - Preço De: `100`
   - Preço Por: `50`
   - Data: AMANHÃ ou próximo dia
3. Clique "Postar Promoção"

**Método B: Simulação no desktop**
```javascript
// F12 → Console
publicarPromoComValidacao({
    titulo: "TESTE DUPLO 🔴",
    descricao: "Teste de duplicação",
    preco_de: 100,
    preco_por: 50,
    data_termino: new Date(Date.now() + 1*24*60*60*1000).toISOString().split('T')[0]
})
```

---

### Passo 3: Observar Logs

**Procure por:**

```javascript
📢 Evento promocoesAtualizadas detectado
✅ Promoções do localStorage: X
📊 Filtro: X → Y (removidos Z IDs temporários)
✅ state.promocoes atualizado: N
🔄 Encontrada promoção por created_at (ID temp → real)
✅ Feed renderizado com sucesso
```

**Logs esperados quando realtime responde:**
```
🔄 Mudança detectada em promoções: INSERT
🔄 Atualizando promoção existente (ID temporário → real)
➕ ou ✅ Promoção renderizada
```

---

### Passo 4: Verificar Feed

1. Voltar para "Início"
2. Procurar em "Ofertas Quentes"
3. **Resultado ESPERADO:** ✅ Oferta aparece **UMA VEZ** (não duplicada)

**Se duplicar:**
```javascript
// F12 → Console
console.log('state.promocoes:', state.promocoes.filter(p => p.titulo.includes('TESTE DUPLO')));
```

---

## 🔍 TESTE PROFUNDO

### Teste 1: Verificar localStorage vs state

```javascript
// F12 → Console

// Carregar do localStorage
const stored = JSON.parse(localStorage.getItem('promosLoja'));
const localPromos = stored?.promocoes || [];

// Contar IDs únicos
const uniqueIds = new Set(state.promocoes.map(p => p.id));

console.log('📊 Comparação:');
console.log('  localStorage:', localPromos.length, 'promos');
console.log('  state:', state.promocoes.length, 'promos');
console.log('  IDs únicos:', uniqueIds.size);
console.log('  Possível duplicação?', state.promocoes.length > uniqueIds.size);
```

---

### Teste 2: Procurar Duplicatas Específicas

```javascript
// Procurar ofertas com mesmo título
const promosPorTitulo = {};
state.promocoes.forEach(p => {
    if (!promosPorTitulo[p.titulo]) {
        promosPorTitulo[p.titulo] = [];
    }
    promosPorTitulo[p.titulo].push(p.id);
});

// Mostrar duplicatas
Object.entries(promosPorTitulo).forEach(([titulo, ids]) => {
    if (ids.length > 1) {
        console.warn(`⚠️ DUPLICATA: "${titulo}" aparece ${ids.length}x`, ids);
    }
});
```

---

### Teste 3: Renderização

```javascript
// F12 → Console

// Contar elementos no DOM
const cards = document.querySelectorAll('.promo-card').length;
const idsDOM = new Set(
    Array.from(document.querySelectorAll('.promo-card'))
    .map(el => el.id.replace('promo-', ''))
);

console.log('📊 DOM:');
console.log('  Cards renderizados:', cards);
console.log('  IDs únicos:', idsDOM.size);
console.log('  Duplicações visual?', cards > idsDOM.size);
```

---

## 🎯 CHECKLIST DE VALIDAÇÃO

- [ ] Publicar via móbile/desktop
- [ ] Logs mostram "ID temporário removido"?
- [ ] Logs mostram "Encontrada por created_at"?
- [ ] Oferta aparece **UMA VEZ** no feed?
- [ ] Sem duplicação no console?
- [ ] Sem duplicação visual?
- [ ] Funciona ao publicar via DESKTOP também?
- [ ] Funciona ao publicar via MÓBILE também?

---

## 🔄 TESTE COMPLETO (Múltiplas Publicações)

```javascript
// Publicar 3 ofertas seguidas rapidamente

publicarPromoComValidacao({
    titulo: "TESTE 1",
    descricao: "Primeira",
    preco_de: 100,
    preco_por: 50,
    data_termino: new Date(Date.now() + 1*24*60*60*1000).toISOString().split('T')[0]
});

// Aguardar 2 segundos

publicarPromoComValidacao({
    titulo: "TESTE 2",
    descricao: "Segunda",
    preco_de: 100,
    preco_por: 50,
    data_termino: new Date(Date.now() + 1*24*60*60*1000).toISOString().split('T')[0]
});

// Aguardar 2 segundos

publicarPromoComValidacao({
    titulo: "TESTE 3",
    descricao: "Terceira",
    preco_de: 100,
    preco_por: 50,
    data_termino: new Date(Date.now() + 1*24*60*60*1000).toISOString().split('T')[0]
});
```

**Resultado esperado:**
- Todas as 3 aparecem
- Nenhuma duplicada
- Cada uma aparece apenas uma vez

---

## 🐛 SE AINDA TIVER PROBLEMA

### Sintoma: Ofertas ainda duplicam

**Diagnóstico:**
```javascript
// Qual é o ID duplicado?
state.promocoes.filter(p => p.titulo.includes('TESTE')).forEach(p => {
    console.log(`ID: ${p.id}, Título: ${p.titulo}, Created: ${p.created_at}`);
});
```

**Se mostrar dois com mesmo `created_at`:**
- Problema no realtime listener
- Verificar se `created_at` é realmente idêntico
- Possível problema: timestamp com millisegundos diferentes

**Se mostrar dois com IDs diferentes:**
- Problema no filtro de localStorage
- ID temporário não foi removido corretamente

---

## 📋 LOGS ESPERADOS (Completos)

Ao publicar uma oferta, você deve ver:

```
🚀 Iniciando envio de promoção
✅ Validações passadas
📊 Commerce ID obtido: 12345
🔧 Data normalizada: 2025-12-30T23:59:59.999Z
✅ localStorage atualizado com ID real: 12345
📤 Salvando promoção no Supabase: { loja_id: 12345, ... }
✅ Promoção salva em banco de dados!
🎉 SUCESSO! Promoção criada com sucesso!

📢 Evento promocoesAtualizadas detectado
✅ Promoções do localStorage: 1
📊 Filtro: 1 → 1 (removidos 0 IDs temporários)
✅ state.promocoes atualizado: 5

📨 Mudança detectada em promoções: INSERT
🔄 Encontrada promoção por created_at
🔄 Atualizando promoção existente
```

---

## ✅ RESULTADO FINAL

**Se passar no teste:**
- ✅ Bug de duplicação foi RESOLVIDO
- ✅ Ofertas aparecem uma única vez
- ✅ Sincronização funciona perfeitamente
- ✅ Pronto para produção!

**Se falhar:**
- 🔴 Verificar logs do console (F12)
- 🔴 Procurar mensagens de erro
- 🔴 Tentar limpar localStorage de novo
- 🔴 Recarregar página

---

**Status:** 🚀 Pronto para testar!
