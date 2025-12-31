# 📸 EVIDÊNCIA VISUAL: Como Ver o Bug

**Data:** 29 de Dezembro de 2025  
**Objetivo:** Instruções para reproduzir e validar o bug  

---

## 🎥 COMO REPRODUZIR O BUG (Passo-a-Passo)

### Pré-requisitos
- Celular ou Desktop com navegador aberto em `index.html` do PromoCity
- DevTools aberto (F12)
- Estar logado como lojista

### Reprodução em CELULAR

#### Passo 1: Preparação
```
1. Abrir DevTools (F12)
2. Limpar localStorage
   - localStorage.clear()
   - location.reload()
3. Abrir Console e deixar visível
4. Ir para "Perfil" → "Promoção Quente"
```

#### Passo 2: Publicar Oferta
```
1. Preencher formulário:
   - Título: "TESTE DUPLICACAO"
   - Descrição: "Teste para validar bug"
   - Preço Original: 100
   - Preço Promocional: 50
   - Data: AMANHÃ (dia futuro)
   - Imagem: qualquer uma

2. Clicar "POSTAR PROMOÇÃO"

3. IMPORTANTE: NÃO RECARREGAR PÁGINA
   (deixe o navegador processar)
```

#### Passo 3: Observar Logs
```
Você deve ver estes logs no Console (em ordem):

✅ T+0s:
  "🚀 Iniciando envio de promoção"
  "✅ Validações passadas, iniciando envio"

✅ T+0.1s:
  "✅ Promoção salva NO localStorage ANTES de Supabase"
  "📢 Evento promocoesAtualizadas detectado"
  "✅ Promoções do localStorage: 1"

✅ T+0.2s:
  "✅ state.promocoes atualizado: 1"
  "✅ Feed renderizado com sucesso"
  └─ AQUI: Você vê 1 oferta no feed

❌ T+1-2s:
  "📨 Mudança detectada em promoções: INSERT"
  "➕ Adicionando nova promoção em realtime: 12345"
  └─ ❌ PROBLEMA AQUI: Diz "Adicionando NOVA"
     (Deveria dizer "Atualizando existente")
  
  "✅ Feed renderizado com sucesso"
  └─ ❌ AQUI: Você vê 2 ofertas DUPLICADAS!
```

#### Passo 4: Validar Visualmente
```
1. Voltar para "Início" (feed)
2. Procurar por "Ofertas Quentes" no topo
3. Contar quantas vezes aparece "TESTE DUPLICACAO"
   - ✅ Esperado: 1 vez
   - ❌ Bug: 2 vezes
```

---

## 🔍 COMO INSPECIONAR NO CONSOLE

### Verificar localStorage
```javascript
// F12 → Console

// 1. Ver localStorage bruto
localStorage.getItem('promosLoja')

// Esperado:
{
  "promocoes": [
    {
      "id": "local_1735468800000",  // ← ID TEMPORÁRIO
      "titulo": "TESTE DUPLICACAO",
      "preco_por": 50,
      "preco_de": 100,
      "data_termino": "2025-12-30T23:59:59.999Z",
      "created_at": "2025-12-29T15:30:00.123Z"
    }
  ],
  "timestamp": "2025-12-29T15:30:00.123Z",
  "version": 1
}

// 2. Ver state.promocoes
console.log(state.promocoes)

// Se BUG está acontecendo, você verá:
[
  {
    "id": "local_1735468800000",  // ← TEMPORÁRIO
    "titulo": "TESTE DUPLICACAO",
    // ...
  },
  {
    "id": "12345",                // ← ID REAL (Supabase)
    "titulo": "TESTE DUPLICACAO",
    // ...  (mesmo conteúdo!)
  }
]

// ❌ 2 objetos com mesmo conteúdo, IDs diferentes!
```

### Verificar IDs
```javascript
// No console:
const promos = state.promocoes.filter(p => p.titulo.includes('TESTE'));
console.log('Ofertas com "TESTE":', promos.map(p => ({ 
    id: p.id, 
    tipo: p.id.toString().startsWith('local_') ? 'TEMP' : 'REAL'
})));

// Esperado: 1 promo
// Se BUG: 2 promos (1 TEMP + 1 REAL)
```

---

## 📊 SINAIS VISUAIS DO BUG

### Sinal 1: Duplicação no Feed
```
❌ BUGADO:
┌─────────────────────────────────┐
│  OFERTAS QUENTES                │
├─────────────────────────────────┤
│  [Card 1]  [Card 2]             │
│  "TESTE"   "TESTE" ← DUPLICADA! │
│  -50%      -50%                 │
└─────────────────────────────────┘

✅ CORRETO:
┌─────────────────────────────────┐
│  OFERTAS QUENTES                │
├─────────────────────────────────┤
│  [Card 1]  [Card 2]             │
│  "Outro"   "Outro"              │
│  -30%      -20%                 │
└─────────────────────────────────┘
```

### Sinal 2: Aparição Tardia
```
❌ BUGADO:
T+0s:  Publicar → mensagem de sucesso
T+0.2s: Feed mostra 1 oferta
T+1-2s: Feed muda para 2 ofertas ← MUDOU DE REPENTE!

✅ CORRETO:
T+0s:  Publicar → mensagem de sucesso
T+0.2s: Feed mostra 1 oferta
T+1-2s: Realtime UPDATE não muda visualmente (já estava)
```

### Sinal 3: Logs Console
```
❌ BUGADO:
"➕ Adicionando nova promoção em realtime"
└─ Significa que NÃO encontrou match

✅ CORRETO:
"🔄 Atualizando promoção existente (ID temporário → real)"
└─ Significa que ENCONTROU e SUBSTITUIU
```

---

## 🎬 TESTE EM VIDEO (Como Descrever)

Se você tira screenshot/video, procure por:

### Screenshot 1: Pós-Publicação (T+0.2s)
```
Deve mostrar:
- 1 oferta "TESTE DUPLICACAO" no carrossel
- Mensagem "Publicada com sucesso" no topo
- No Console: "✅ Feed renderizado" (1 oferta)
```

### Screenshot 2: Pós-Realtime (T+2s)
```
❌ Se bugado:
- 2 ofertas "TESTE DUPLICACAO" no carrossel (duplicada)
- No Console: "➕ Adicionando nova promoção"

✅ Se correto:
- 1 oferta "TESTE DUPLICACAO" no carrossel
- No Console: "🔄 Atualizando promoção existente"
```

---

## 🔬 TESTE AUTOMATIZADO NO CONSOLE

Cole no Console do F12:

```javascript
// Função para testar duplicação
async function testarDuplicacao() {
    console.clear();
    console.log('🧪 INICIANDO TESTE DE DUPLICAÇÃO...\n');
    
    // 1. Limpar
    localStorage.clear();
    location.reload();
    await new Promise(r => setTimeout(r, 2000));
    
    // 2. Simular envio
    console.log('📋 Promos antes:', state.promocoes.length);
    
    // 3. Aguardar 3 segundos (tempo para Supabase processar)
    await new Promise(r => setTimeout(r, 3000));
    
    // 4. Verificar resultado
    const count = state.promocoes.length;
    const duplicadas = state.promocoes.filter(p => 
        p.titulo === 'TESTE DUPLICACAO'
    ).length;
    
    console.log('\n📊 RESULTADO:');
    console.log('Total de promos:', count);
    console.log('Duplicadas:', duplicadas);
    
    if (duplicadas > 1) {
        console.error('❌ BUG CONFIRMADO: Duplicação detectada!');
        
        // Mostrar os duplicados
        const dupes = state.promocoes.filter(p => p.titulo === 'TESTE DUPLICACAO');
        console.log('IDs:', dupes.map(p => p.id));
        return false;
    } else {
        console.log('✅ OK: Sem duplicação');
        return true;
    }
}

// Executar
testarDuplicacao();
```

---

## 📱 DIFERENÇAS ENTRE DISPOSITIVOS

### Cenário A: Publica no CELULAR
```
CELULAR (device que publicou):
├─ localStorage: "local_TIMESTAMP"
├─ state: tem ambos (temp + real)
└─ ❌ Renderiza 2 (BUGADO)

NOTEBOOK (outro device):
├─ localStorage: vazio
├─ state: tem apenas o real (do Supabase)
└─ ✅ Renderiza 1 (CORRETO)
```

### Cenário B: Publica no NOTEBOOK
```
NOTEBOOK (device que publicou):
├─ localStorage: "local_TIMESTAMP"
├─ state: tem ambos (temp + real)
└─ ❌ Renderiza 2 (BUGADO)

CELULAR (outro device):
├─ localStorage: vazio
├─ state: tem apenas o real (do Supabase)
└─ ✅ Renderiza 1 (CORRETO)
```

---

## 🔍 FERRAMENTAS ÚTEIS

### Inspecionar localStorage
```javascript
// No Console:
const stored = localStorage.getItem('promosLoja');
const data = JSON.parse(stored);
console.table(data.promocoes.map(p => ({
    ID: p.id,
    Tipo: p.id.toString().startsWith('local_') ? 'TEMP' : 'REAL',
    Título: p.titulo,
    created_at: p.created_at.substring(0, 19)
})));
```

### Monitorar state em Tempo Real
```javascript
// No Console:
setInterval(() => {
    const dupes = state.promocoes.filter(p => 
        p.titulo === 'TESTE DUPLICACAO'
    );
    console.log(`⏱️ ${new Date().toLocaleTimeString()} - Duplicadas: ${dupes.length}`);
}, 500);

// Sair: Ctrl+C
```

### Ver Realtime Logs Filtrados
```javascript
// No Console:
// (Depois de publicar)

// Ver apenas INSERT realtime
const originalLog = console.log;
console.log = function(...args) {
    if (args[0]?.includes('Mudança detectada em promoções')) {
        originalLog.apply(console, args);
    }
};
```

---

## 📋 CHECKLIST VISUAL

Quando vê duplicação, verifique:

- [ ] Feed mostra 2 ofertas iguais?
- [ ] Uma tem ID temp ("local_...") e outra ID real (número)?
- [ ] Console mostra "➕ Adicionando nova" em vez de "🔄 Atualizando"?
- [ ] Recarregar página reduz para 1 oferta?
- [ ] Outro dispositivo vê apenas 1 oferta?

Se TODAS estão marcadas: **BUG CONFIRMADO 100%**

---

## 🎓 O QUE PROCURAR NOS LOGS

### Logs que indicam BUG

```
❌ "➕ Adicionando nova promoção em realtime: 12345"
   └─ Significa realtime não encontrou o match

❌ "📊 Filtro: 2 → 2 (removidos 0 IDs temporários)"
   └─ Significa localStorage tem ambos temp e real

❌ "⚠️ Promoção duplicada removida na renderização"
   └─ Renderização tentou remover duplicata (já é tarde)
```

### Logs que indicam CORRETO

```
✅ "🔄 Atualizando promoção existente (ID temporário → real)"
   └─ Realtime encontrou e substituiu

✅ "✅ localStorage atualizado: ID temp → real"
   └─ localStorage foi sincronizado

✅ "📊 Filtro: 1 → 1 (removidos 0)"
   └─ localStorage tem apenas reais
```

---

## 🚨 SITUAÇÕES ESPECIAIS

### Problema 1: Não Vejo o Realtime INSERT
```
Causa possível: Lag de rede muito alto (3s+)
Solução: Aguarde mais tempo antes de procurar logs
```

### Problema 2: Vejo 1 oferta, mas localStorage tem 2 IDs
```
Causa possível: Filtro de renderização está funcionando
Significado: Bug existe no estado, mas é mascarado na renderização
Ação: Validar no Console se há duplicatas
```

### Problema 3: Refresh automático não acontece
```
Causa possível: Realtime não conectou
Solução: Verificar conexão internet / Supabase
```

---

## 📸 FORMATO PARA RELATAR

Se precisar relatar o bug para o desenvolvedor, use este formato:

```
RELATÓRIO DE DUPLICAÇÃO

Dispositivo: [iPhone/Android/Desktop]
Navegador: [Chrome/Safari/Firefox]
Data: [data/hora]

PASSO 1 - Publicação:
- Título: "TESTE DUPLICACAO"
- Data: [amanhã]
- Descrição: [preenchida]

PASSO 2 - Observação:
- T+0.2s: Vejo 1 oferta no feed ✓
- T+2s: Vejo 2 ofertas no feed ✗

PASSO 3 - Evidência:
- Console: "➕ Adicionando nova promoção"
- localStorage ID: "local_123456789"
- Supabase ID: "12345"

CONCLUSÃO: BUG CONFIRMADO
```

---

**Próximo passo:** Execute uma destas reproduções e relat o resultado!
