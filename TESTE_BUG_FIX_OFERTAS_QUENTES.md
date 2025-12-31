# ✅ TESTE DO FIX: Ofertas Quentes em Mobile

**Correções Aplicadas:** 29 de Dezembro de 2025

---

## 🧪 TESTE RÁPIDO (5 minutos)

### Passo 1: Preparar o Ambiente
```bash
# 1. Limpar localStorage
localStorage.clear()

# 2. Recarregar página
location.reload()

# 3. Abrir Dev Tools (F12) → Console
```

---

### Passo 2: Publicar Oferta via Mobile

**Opção A: Modo Mobile Real**
- Abrir navegador em dispositivo mobile
- Ir para: Perfil → Promoção Quente
- Preencher:
  - Título: `TESTE MOBILE 🔥`
  - Descrição: `Teste da correção de data`
  - Preço De: `100`
  - Preço Por: `50`
  - Data Término: **AMANHÃ ou próximo dia** (IMPORTANTE!)
  - Clique "Postar Promoção"

**Opção B: Simulação via Dev Tools**
```javascript
// F12 → Console → Simular publicação
publicarPromoComValidacao({
    titulo: "TESTE MOBILE 🔥",
    descricao: "Teste da correção de data",
    preco_de: 100,
    preco_por: 50,
    data_termino: new Date(Date.now() + 7*24*60*60*1000).toISOString().split('T')[0]
})
```

---

### Passo 3: Verificar Logs do Console

**Procure por:**

```
✅ Data normalizada: {
    entrada: "2025-12-30",
    saida: "2025-12-30T23:59:59.999Z",
    dataLocal: "30/12/2025, 20:59:59"
}

✅ Promoção salva NO localStorage ANTES de Supabase
✅ localStorage atualizado com ID real do Supabase
✅ Supabase responde com dados confirmados
```

---

### Passo 4: Verificar se Aparece no Feed

1. Voltar para `index.html` (Início)
2. Procurar pela oferta em **"Ofertas Quentes"** (topo)
3. **Resultado esperado:** ✅ Deve aparecer no carrossel de ofertas quentes

**Se NÃO aparecer:**
```javascript
// F12 → Console → Debugar
state.promocoes.forEach(p => {
    if (p.titulo.includes("TESTE MOBILE")) {
        console.log('🔍 Encontrada no state:', p);
        console.log('  data_termino:', p.data_termino || p.dataTermino);
        console.log('  loja_id tipo:', typeof (p.loja_id || p.commerceId));
        console.log('  loja_id valor:', p.loja_id || p.commerceId);
    }
});
```

---

## 📊 COMPARAÇÃO: ANTES vs DEPOIS

### ANTES (Bug)
```
Data entrada:     "2025-12-31" (do input HTML)
    ↓
toISOString():    "2025-12-30T23:00:00.000Z" (UTC fuso horário)
    ↓
Filtro render:    agora (2025-12-31) > dataFinal (2025-12-30)
    ↓
❌ RESULTADO:     Não passa no filtro → não aparece no feed
```

### DEPOIS (Fixado)
```
Data entrada:     "2025-12-31" (do input HTML)
    ↓
setHours(23,59):  "2025-12-31T23:59:59.999Z" (fim do dia)
    ↓
toISOString():    "2025-12-31T23:59:59.999Z"
    ↓
Filtro render:    agora (2025-12-31 10:00) <= dataFinal (2025-12-31 23:59)
    ↓
✅ RESULTADO:     Passa no filtro → APARECE NO FEED
```

---

## 🔍 CHECKLIST DE VALIDAÇÃO

- [ ] Dados salvos no localStorage com `data_termino` correto
- [ ] `loja_id` sempre é inteiro (não string, não timestamp)
- [ ] Dados salvos no Supabase com `data_termino` normalizado
- [ ] Renderização filtra corretamente por data futura
- [ ] Oferta publicada via mobile aparece no feed em tempo real
- [ ] Sem duplicatas no feed
- [ ] Curtidas funcionam na nova oferta
- [ ] Botão WhatsApp funciona na nova oferta

---

## 🚨 PROBLEMAS RESIDUAIS

Se ainda tiver problema após essa correção, pode ser:

### Problema 1: Data PASSOU (ofereceu expirada)
```javascript
// Você selecionou uma data no PASSADO
const data = new Date("2025-12-20");  // ❌ Ontem, está expirada!

// Solução: Selecionar data no FUTURO
const data = new Date("2025-12-31");  // ✅ Próximo dia
```

### Problema 2: localStorage corrompido
```javascript
// Limpar tudo
localStorage.clear()
location.reload()

// Tentar novamente
```

### Problema 3: Supabase não responde
```javascript
// Verificar console (F12) para erro de conexão
// Verificar se internet está ok
// Tentar recarregar página
```

---

## 📋 DADOS ESPERADOS NO CONSOLE

Ao publicar, você deve ver:

```javascript
✅ Validações passadas, iniciando envio
✅ Tempo de espera completo
📊 Commerce ID obtido do localStorage: 12345 tipo: number
📤 Salvando promoção no Supabase: { loja_id: 12345, ... }
✅ Promoção salva no localStorage ANTES de Supabase
✅ localStorage atualizado com ID real do Supabase
✅ Supabase responde com dados confirmados
🎉 SUCESSO! Promoção criada com sucesso!
```

---

## 🎯 TESTE AUTOMÁTICO

Copie e cole isso no console (F12) para testar tudo:

```javascript
// Teste de publicação automática
async function testarPublicacaoOferta() {
    console.log('🚀 Iniciando teste de publicação...');
    
    const dataTeste = new Date();
    dataTeste.setDate(dataTeste.getDate() + 1);  // Amanhã
    
    const resultado = await publicarPromoComValidacao({
        titulo: `TESTE ${new Date().toLocaleTimeString()}`,
        descricao: 'Oferta de teste automático',
        preco_de: 100,
        preco_por: 50,
        data_termino: dataTeste.toISOString().split('T')[0]
    });
    
    if (resultado.sucesso) {
        console.log('✅ SUCESSO! Oferta publicada:', resultado.dados);
        
        // Aguardar 2s e renderizar feed
        setTimeout(() => {
            renderPromotions();
            console.log('📊 Feed atualizado');
        }, 2000);
    } else {
        console.error('❌ ERRO:', resultado.erro);
    }
}

// Executar teste
testarPublicacaoOferta();
```

---

## 📞 PRÓXIMOS PASSOS

Se o teste passar:
- ✅ Problema resolvido!
- ✅ Ofertas quentes funcionam em mobile
- ✅ Data_termino está sendo salva corretamente

Se o teste falhar:
- 🔴 Anotar a mensagem de erro exata
- 🔴 Enviar print do console
- 🔴 Descrever qual é o erro

---

## 🔧 CORREÇÕES APLICADAS

Três arquivos foram modificados:

### 1. `promocoes-loja.html` (Linhas 848-876)
- ✅ Adicionado `setHours(23, 59, 59, 999)` para normalizar data
- ✅ Adicionada validação de `loja_id` como inteiro
- ✅ Garantido que localStorage recebe `loja_id` como inteiro

### 2. `js/script.js` (Linhas 618-640, 805-831)
- ✅ Adicionada validação de data no filtro de renderização
- ✅ Suporta ambos `dataTermino` e `data_termino`
- ✅ Valida se data é ISO válida antes de usar

### 3. Análise Completa
- ✅ Documento `ANALISE_COMPLETA_BUG_OFERTAS_QUENTES_MOBILE.md` criado

---

**Status:** ✅ PRONTO PARA TESTAR  
**Risco:** NENHUM (apenas validações)  
**Tempo:** 5 minutos
