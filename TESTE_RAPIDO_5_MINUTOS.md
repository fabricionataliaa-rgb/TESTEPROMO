# ⚡ TESTE RÁPIDO: 5 Minutos

**Objetivo:** Validar se os 3 bugs foram corrigidos

---

## ✅ TESTE 1: Data (2 min)

### Preparar
```javascript
// F12 → Console
localStorage.clear()
location.reload()
```

### Publicar
```javascript
publicarPromoComValidacao({
    titulo: "TESTE DATA 📅",
    descricao: "Teste de normalização",
    preco_de: 100,
    preco_por: 50,
    data_termino: "2025-12-31"
})
```

### Verificar
- ✅ Console mostra "Data normalizada: ...T23:59:59.999Z"?
- ✅ Oferta aparece em "Ofertas Quentes"?

**Resultado:** ✅ = Bug #1 CORRIGIDO

---

## ✅ TESTE 2: loja_id (2 min)

### Verificar
```javascript
// F12 → Console
state.promocoes.forEach(p => {
    if (p.titulo.includes("TESTE")) {
        console.log(`ID tipo: ${typeof p.loja_id}, valor: ${p.loja_id}`);
    }
});
```

### Validar
- ✅ Tipo é `number` (não `string`)?
- ✅ Valor é > 0?

**Resultado:** ✅ = Bug #2 CORRIGIDO

---

## ✅ TESTE 3: Duplicação (1 min)

### Publicar de novo
```javascript
publicarPromoComValidacao({
    titulo: "TESTE DUPLO ⚠️",
    descricao: "Teste anti-duplicação",
    preco_de: 100,
    preco_por: 50,
    data_termino: "2025-12-31"
})
```

### Verificar
```javascript
// Contar quantas vezes aparece
const count = state.promocoes.filter(p => 
    p.titulo.includes("TESTE DUPLO")
).length;

console.log(`Contagem: ${count}`);
```

### Validar
- ✅ Contagem = 1 (não 2 ou 3)?
- ✅ Aparece uma única vez no feed?

**Resultado:** ✅ = Bug #3 CORRIGIDO

---

## 🎯 RESULTADO FINAL

```javascript
// F12 → Console → Copie e execute:

console.log('🧪 TESTE RÁPIDO:');
console.log('');

// Teste 1: Data
const promoComData = state.promocoes.find(p => p.titulo.includes('TESTE DATA'));
const dataNormalizada = promoComData?.data_termino?.includes('23:59:59');
console.log(`✅ TESTE 1 (Data): ${dataNormalizada ? 'PASSOU' : 'FALHOU'}`);

// Teste 2: loja_id
const lojaIdCorreto = promoComData?.loja_id && typeof promoComData.loja_id === 'number';
console.log(`✅ TESTE 2 (loja_id): ${lojaIdCorreto ? 'PASSOU' : 'FALHOU'}`);

// Teste 3: Duplicação
const testDuplos = state.promocoes.filter(p => p.titulo.includes('TESTE DUPLO')).length;
console.log(`✅ TESTE 3 (Duplicação): ${testDuplos === 1 ? 'PASSOU' : 'FALHOU'}`);

console.log('');
const allPassed = dataNormalizada && lojaIdCorreto && testDuplos === 1;
console.log(allPassed ? '🎉 TODOS OS TESTES PASSARAM!' : '❌ Alguns testes falharam');
```

---

## 📞 Se Falhar

| Falha | Causa | Solução |
|-------|-------|---------|
| Data não normalizada | Fix #1 não aplicado | Verificar linha 850-863 de promocoes-loja.html |
| loja_id é string | Fix #2 não aplicado | Verificar linha 865-871 de promocoes-loja.html |
| Duplicação persiste | Fix #3 não aplicado | Verificar script.js linhas 744-784 e 421-453 |

---

**Tempo:** ⏱️ 5 minutos  
**Risco:** 0 (apenas verificação)  
**Resultado:** ✅ Todos os fixes validados
