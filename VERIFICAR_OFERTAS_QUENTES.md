# 🔍 Como Verificar se a Correção de Ofertas Quentes Funcionou

## ✅ Verificação Rápida (2 minutos)

### Passo 1: Abrir em Modo Mobile
1. Abra seu navegador em **modo mobile** (F12 → toggle device toolbar)
2. Acesse **Perfil** → **Promoção Quente**
3. Preencha um exemplo:
   - **Título:** `Teste Celular 🔥`
   - **Descrição:** `Testando publicação via celular`
   - **De:** `100.00`
   - **Por:** `50.00`
   - **Válido até:** `31/12/2025`
4. Clique "Postar Promoção"

### Passo 2: Verificar o Feed
1. Volte para **Início**
2. Procure por "Ofertas Quentes" no topo
3. **Esperado:** Sua oferta aparece lá com o título "Teste Celular 🔥"

### ✅ Se apareceu: Funcionou!

---

## 🔍 Verificação com Console (Devs)

### Passo 1: Abrir Console (F12)
1. Pressione `F12`
2. Vá para a aba **Console**

### Passo 2: Antes de Publicar
Procure por estas mensagens:
```
✅ sync-data.js carregado (funções exportadas)
✅ Todos os elementos carregados
```

### Passo 3: Publicar a Oferta
Enquanto publica, procure por:
```
🚀 Iniciando envio de promoção
📊 Commerce ID obtido do localStorage: 12345 tipo: number
✅ Commerce ID obtido do Supabase: 12345
✅ Validações passadas, iniciando envio
📤 Salvando promoção no Supabase: { 
    loja_id: 12345, 
    titulo: "Teste Celular 🔥", 
    user_id: "uuid..." 
}
✅ Promoção salva no banco de dados!
🎉 SUCESSO! Promoção criada com sucesso!
```

### ✅ Se ver essas mensagens: Funcionou!

---

## ⚠️ Se NÃO Aparecer no Feed

### Verificação 1: ID da Loja
No console, execute:
```javascript
JSON.parse(localStorage.getItem('lojaLogada')).id
```

**Esperado:** Um número inteiro, como `12345`  
**Problema:** `NaN`, `undefined`, ou uma string muito longa (timestamp)

**Se estiver errado:**
```javascript
localStorage.clear()
location.reload()
```

---

### Verificação 2: Ofertas no Banco
Abra a oferta publicada e verifique no console:
```javascript
// Ao carregar o feed
console.log('Promoções carregadas:', state.promocoes.filter(p => p.titulo.includes('Teste')));
```

Procure se `loja_id` está numérico em todas:
```
{
    id: "12345",
    titulo: "Teste Celular 🔥",
    loja_id: 12345,  ✅ Deve ser número
    commerceId: 12345  ✅ Deve ser número
    ...
}
```

---

### Verificação 3: Filtro de Data
Às vezes a oferta não aparece se a data de término já passou. Verifique:

```javascript
// No console
const agora = new Date();
const promo = state.promocoes.find(p => p.titulo.includes('Teste'));
const dataFinal = new Date(promo.dataTermino);
console.log('Agora:', agora.getTime());
console.log('Data Final:', dataFinal.getTime());
console.log('Está válida?', agora.getTime() <= dataFinal.getTime());
```

**Esperado:** `true` (a oferta ainda está válida)

---

## 🛠️ Diagnóstico Completo (Devs)

```javascript
// Cole tudo no console de uma vez
(() => {
    console.log('=== DIAGNÓSTICO OFERTAS QUENTES ===');
    
    // 1. Loja logada
    const loja = JSON.parse(localStorage.getItem('lojaLogada'));
    console.log('1. Loja Logada:', {
        id: loja?.id,
        idType: typeof loja?.id,
        idValid: !isNaN(parseInt(loja?.id)),
        nome: loja?.nome
    });
    
    // 2. Ofertas no state
    console.log('2. Total de Ofertas:', state.promocoes?.length || 0);
    
    // 3. Ofertas válidas
    const agora = new Date();
    const ofertasValidas = state.promocoes?.filter(p => {
        const dataFinal = new Date(p.dataTermino);
        return agora <= dataFinal;
    }) || [];
    console.log('3. Ofertas Válidas (não expiradas):', ofertasValidas.length);
    
    // 4. Ofertas da sua loja
    const minhasOfertas = ofertasValidas.filter(p => 
        parseInt(p.loja_id) === parseInt(loja?.id)
    );
    console.log('4. Minhas Ofertas (mesma loja):', minhasOfertas.length);
    minhasOfertas.forEach(p => {
        console.log(`   - ${p.titulo} (loja_id: ${p.loja_id}, tipo: ${typeof p.loja_id})`);
    });
    
    // 5. Últimas 3 ofertas do banco
    console.log('5. Últimas ofertas carregadas:');
    state.promocoes?.slice(0, 3).forEach(p => {
        console.log({
            titulo: p.titulo,
            loja_id: p.loja_id,
            dataTermino: p.dataTermino,
            ativa: agora <= new Date(p.dataTermino)
        });
    });
    
    console.log('=== FIM DO DIAGNÓSTICO ===');
})();
```

**O que esperar:**
- `idValid: true`
- `Minhas Ofertas: 1` (ou mais)
- `loja_id` sempre como número

---

## 🚨 Problemas Comuns & Soluções

### ❌ "Mensagem de sucesso, mas não aparece"

**Solução 1:** Limpar localStorage
```javascript
localStorage.clear()
location.reload()
```

**Solução 2:** Verificar se o ID da loja está correto
```javascript
// Deve retornar um número inteiro
parseInt(JSON.parse(localStorage.getItem('lojaLogada')).id)
```

**Solução 3:** Ir em Perfil e voltar para Início
- Às vezes recarregar a página resolve

---

### ❌ "Erro ao salvar no banco"
Procure no console por:
```
❌ Erro ao salvar no banco: ...
```

**Possíveis causas:**
1. Supabase offline (recarregue a página)
2. Sem permissão (verifique se está logado)
3. Campos obrigatórios faltando

---

### ❌ "NaN ao publicar"
Se ver `loja_id: NaN` no console:

**Causa:** ID da loja corrompido  
**Solução:**
```javascript
localStorage.removeItem('lojaLogada')
location.reload()
```

---

## 📊 Comparação: Antes vs Depois

### ❌ ANTES (Problema)
```
Celular publica → localStorage tem "1703680234000" (string)
                → Supabase recebe loja_id = "1703680234000"
                → Feed procura por loja_id = 12345
                → ❌ Não encontra (12345 ≠ "1703680234000")
```

### ✅ DEPOIS (Corrigido)
```
Celular publica → localStorage validado = 12345 (inteiro)
                → Supabase recebe loja_id = 12345 (inteiro)
                → Feed procura por loja_id = 12345
                → ✅ Encontra! Exibe a oferta
```

---

## 📞 Ainda com dúvida?

### Teste Simples:
1. Publique uma oferta com título bem diferente e único
2. Volte para Início
3. Use Ctrl+F (buscar) e procure pelo título
4. Se encontrar, está funcionando ✅

### Se não funcionar:
1. Verifique se está logado em uma loja
2. Verifique se a data de término é futura (não expirou)
3. Verifique o Console (F12) para mensagens de erro
4. Tente limpar localStorage: `localStorage.clear()`

---

**Tudo certo?** Então a correção funcionou! 🎉
