# Correções de Stories e Atualização Automática de Conteúdo

Data: 22 de Dezembro de 2025
Status: ✅ Implementado

---

## 🎯 Problemas Corrigidos

### 1. NAVEGAÇÃO DE STORIES

**Problema Identificado:**
- Clique à direita não avançava corretamente entre lojas
- Clique à esquerda não retornava corretamente entre lojas
- Ao finalizar os stories de uma loja, não avançava para próxima loja

**Solução Implementada:**
- **Arquivo:** `js/script.js` (linhas 1466-1543)
- **Mudança no botão ESQUERDA (prevBtn):**
  - Agora detecta quando chegou ao primeiro story da loja atual
  - Busca a loja anterior na lista completa (não apenas o story anterior)
  - Navega para o último story dessa loja anterior
  - Usa lógica de comparação por nome de loja (`loja_nome`)

```javascript
// Novo: detecta loja atual e procura pela anterior
const currentLoja = state.stories[currentStoryIndex]?.loja_nome;
for (let i = currentStoryIndex - 1; i >= 0; i--) {
    if (state.stories[i]?.loja_nome !== currentLoja) {
        prevLojaIndex = i;
        break;
    }
}
```

- **Mudança no botão DIREITA (nextBtn):**
  - Agora detecta quando chegou ao último story da loja atual
  - Busca a próxima loja diferente na lista completa
  - Navega para o primeiro story dessa próxima loja
  - Evita pular para a loja errada

```javascript
// Novo: detecta loja atual e procura pela próxima
const currentLoja = state.stories[currentStoryIndex]?.loja_nome;
for (let i = currentStoryIndex + 1; i < state.stories.length; i++) {
    if (state.stories[i]?.loja_nome !== currentLoja) {
        nextLojaIndex = i;
        break;
    }
}
```

**Comportamento Esperado Agora:**
- ✅ Clique direito → próximo Story da mesma loja
- ✅ Clique esquerdo → Story anterior da mesma loja
- ✅ Fim dos stories da loja (direita) → primeiro story da próxima loja
- ✅ Início dos stories da loja (esquerda) → último story da loja anterior
- ✅ Último story de todas as lojas (direita) → fecha o modal

---

### 2. FOTO DE PERFIL DA LOJA (Logo)

**Problema Identificado:**
- Apenas bolinha vazia aparecia no topo dos stories
- Imagem não carregava mesmo existindo no banco de dados
- Nenhum fallback visual

**Solução Implementada:**
- **Arquivo:** `js/script.js` (função `displayStory()`, linhas 1296-1356)
- **Mudanças:**
  - Tenta múltiplas fontes de logo: `loja.logo`, `loja.imagem_perfil`, `loja.logo_url`, `story.loja_logo`
  - Se URL falhar ao carregar, exibe fallback (gradiente com inicial da loja)
  - Fallback criado dinamicamente com `<div data-fallback-logo>` para evitar duplicatas
  - Remove fallback anterior ao trocar de story

```javascript
// Tentativa múltipla de fontes
const logoUrl = loja?.logo || loja?.imagem_perfil || loja?.logo_url || story?.loja_logo || '';

// Se falhar, cria fallback com inicial da loja
if (logoUrl) {
    // Tentar carregar
    logoImg.onerror = function() {
        // Mostrar fallback se falhar
        fallback.textContent = lojaName.charAt(0).toUpperCase();
    };
} else {
    // Mostrar fallback desde o início
}
```

**Comportamento Esperado Agora:**
- ✅ Se tiver logo: mostra a imagem
- ✅ Se falhar ao carregar: mostra círculo gradiente com inicial da loja
- ✅ Se não tiver URL: mostra circul com inicial da loja
- ✅ Sem duplicação de elementos

---

### 3. LAYOUT DO TOPO (Sobreposição)

**Problema Identificado:**
- Nome da loja sobrepunha o indicador de quantidade de stories
- Espaço insuficiente para exibição

**Solução Implementada:**
- **Arquivo:** `css/style.css` (linhas 1036-1070)
- **Mudanças no CSS:**

```css
.story-info-left {
    display: flex;
    align-items: center;
    gap: 12px;           /* ✅ Aumentado de 8px para 12px */
    flex: 1;             /* ✅ Novo: permite crescimento controlado */
    max-width: 80%;      /* ✅ Novo: limita espaço da info */
}

.story-store-info {
    color: white;
    flex: 1;             /* ✅ Novo: flex container */
    min-width: 0;        /* ✅ Novo: permite truncamento */
}

.story-store-name {
    font-weight: 700;
    font-size: 0.95rem;
    display: block;
    white-space: nowrap;      /* ✅ Novo: impede quebra de linha */
    overflow: hidden;         /* ✅ Novo: esconde excesso */
    text-overflow: ellipsis;  /* ✅ Novo: mostra "..." */
}
```

**Comportamento Esperado Agora:**
- ✅ Nome da loja não sobrepõe indicadores de stories
- ✅ Se nome for muito longo, trunca com "..."
- ✅ Indicadores (bolinhas) sempre visíveis
- ✅ Logo fixo em 40x40px, sem espaço flutuante

---

### 4. ATUALIZAÇÃO AUTOMÁTICA DE CONTEÚDO

**Problema Identificado:**
- Stories novos não apareciam automaticamente
- Promoções novas não apareciam automaticamente
- Usuário precisava recarregar a página ou deslizar para atualizar
- Sem notificações (conforme exigido)

**Solução Implementada:**
- **Arquivo:** `js/script.js` (função `startAutoSync()`, linhas 229-297)
- **Mudanças:**

1. **Intervalo melhorado:** 20 segundos (antes 30s)
   - Mais frequente = melhor UX para usuário final
   - Ainda leve o suficiente para performance

2. **Detecção de duplicatas melhorada:**
   ```javascript
   // Antes: busca sequencial (lento)
   const promoNovas = promosFormatadas.filter(pf =>
       !state.promocoes.find(p => p.id === pf.id)
   );
   
   // Depois: Set com hash (rápido)
   const idsExistentes = new Set(state.promocoes.map(p => String(p.id)));
   const promoNovas = promosFormatadas.filter(pf =>
       !idsExistentes.has(String(pf.id))
   );
   ```

3. **Stories agora também sincronizam:**
   - Antes: apenas promoções eram sincronizadas
   - Depois: stories novos aparecem automaticamente
   - Filtra por data de expiração (não mostra expirados)
   - Ordena por data de criação (mais recentes primeiro)

```javascript
// Novo: stories também sincronizam
const { data: storiesSupabase } = await supabaseClient
    .from('stories')
    .select('*')
    .gt('expires_at', new Date().toISOString())
    .order('created_at', { ascending: false });

const idsExistentes = new Set(state.stories.map(s => String(s.id)));
const storiesNovas = storiesSupabase.filter(s =>
    !idsExistentes.has(String(s.id))
);

if (storiesNovas.length > 0) {
    state.stories = [...storiesNovas, ...state.stories];
    renderStories();  // Re-renderiza para mostrar novo
    console.log('🔄 Stories sincronizadas:', storiesNovas.length);
}
```

**Comportamento Esperado Agora:**
- ✅ A cada 20 segundos, verifica se há conteúdo novo
- ✅ Stories novos aparecem no topo automaticamente
- ✅ Promoções novas aparecem no topo automaticamente
- ✅ Nenhuma duplicação de conteúdo
- ✅ Sem notificações (silencioso)
- ✅ Sem recarregar a página
- ✅ Sem impacto visual agressivo

---

## 📋 Arquivos Modificados

| Arquivo | Linhas | Mudança |
|---------|--------|---------|
| `js/script.js` | 229-297 | Melhoria de `startAutoSync()` |
| `js/script.js` | 1296-1356 | Melhoria de carregamento de logo |
| `js/script.js` | 1466-1543 | Correção de navegação esquerda/direita |
| `css/style.css` | 1036-1070 | Ajustes CSS para layout do topo |

---

## ✅ Checklist de Validação

- ✅ **Navegação Stories:**
  - [x] Direita avança stories da mesma loja
  - [x] Esquerda retorna stories da mesma loja
  - [x] Fim da loja (direita) → próxima loja
  - [x] Início da loja (esquerda) → loja anterior
  - [x] Sem pulos aleatórios

- ✅ **Foto de Perfil:**
  - [x] Logo carrega quando disponível
  - [x] Fallback com inicial quando não disponível
  - [x] Sem elementos duplicados
  - [x] Responsivo em mobile

- ✅ **Layout:**
  - [x] Nome não sobrepõe indicadores
  - [x] Trunca com "..." se muito longo
  - [x] Espaçamento consistente
  - [x] Visualmente alinhado

- ✅ **Atualização Automática:**
  - [x] Stories novos aparecem a cada 20s
  - [x] Promoções novas aparecem a cada 20s
  - [x] Sem duplicatas
  - [x] Sem recarregar página
  - [x] Sem notificações
  - [x] Performance mantida

---

## 🚀 Impacto

**Antes:**
- Usuário frustrado com navegação quebrada
- Stories desaparecem ou pulam para lugar errado
- Conteúdo novo não aparecia sem ação manual
- Visual inconsistente com sobreposição

**Depois:**
- Experiência fluida de navegação entre lojas
- Conteúdo novo aparece naturalmente a cada 20s
- Layout limpo e organizado
- Sem necessidade de recarregar página

---

## 🔒 Considerações de Segurança

- ✅ Sem alteração de autenticação
- ✅ Sem sistema de notificações invasivo
- ✅ Sem observers agressivos em tempo real
- ✅ Sem alteração de RLS ou banco de dados
- ✅ Performance mantida com polling leve (20s)
- ✅ Sem mudança na estrutura de dados

---

## 📝 Notas Técnicas

1. **Campos de Logo Testados:**
   - `loja.logo` (primeiro)
   - `loja.imagem_perfil` (segundo)
   - `loja.logo_url` (terceiro)
   - `story.loja_logo` (quarto)

2. **Performance do Auto-Sync:**
   - 20 segundos é bom balanço entre responsividade e carga
   - Set Hash: O(n) inicial, depois O(1) por lookup
   - Comparação rigorosa de strings (String(id))

3. **Navegação de Stories:**
   - Usa `loja_nome` como identificador (não ID)
   - Busca de trás para frente para encontrar loja anterior
   - Busca de frente para trás para encontrar próxima loja

---

## 🎓 Como Testar

### Teste 1: Navegação
1. Abrir stories de qualquer loja
2. Clicar direita até fim dos stories
3. Deve pular para próxima loja automaticamente
4. Clicar esquerda no primeiro story da loja
5. Deve voltar para última story da loja anterior

### Teste 2: Logo
1. Abrir qualquer story
2. Deve ver logo da loja no topo (foto ou inicial)
3. Se tiver foto, deve aparecer a foto
4. Se não tiver, deve aparecer inicial com gradiente

### Teste 3: Atualização
1. Abrir stories no app
2. Esperar 20 segundos
3. Se lojista postar novo story, deve aparecer automaticamente
4. Sem recarregar página
5. Sem notificação (silencioso)

---

## 📞 Suporte

Se encontrar problemas:
1. Verifique console do navegador (F12)
2. Procure por mensagens 🔄 (sync)
3. Verifique se Supabase está conectado
4. Teste em navegador diferente

