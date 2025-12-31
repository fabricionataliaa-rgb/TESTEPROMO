# ⚡ Verificação Rápida: Exibição de Promoções

**Tempo:** 5 minutos
**Objetivo:** Validar que as alterações foram aplicadas corretamente

---

## ✅ PASSO 1: Verificar Remoção da Seção (1 min)

### No navegador:
1. Abrir `promocoes-loja.html`
2. Scroll para baixo após o formulário
3. **Resultado esperado:** Nenhuma seção "Suas Promoções"
4. **Se vir:** A seção ainda existe = ❌ FALHOU

### No código:
```bash
# Abrir promocoes-loja.html
# Ctrl+F: "Suas Promoções"
# Esperado: Não encontra
```

---

## ✅ PASSO 2: Verificar Funções Removidas (1 min)

### No navegador (DevTools > Console):
```javascript
// Testar se as funções foram removidas
typeof carregarPromocoes
// Esperado: "undefined"

typeof deletarPromo
// Esperado: "undefined"
```

**Se retornar "function":** Ainda existe = ❌ FALHOU

---

## ✅ PASSO 3: Verificar localStorage Removido (1 min)

### No navegador (DevTools > Console):
```javascript
localStorage.getItem('promosLoja')
// Esperado: null
```

**Se retornar dados:** Ainda existe = ❌ FALHOU

---

## ✅ PASSO 4: Testar Filtro de Data (2 min)

### Cenário A: Promoção com data válida
1. Ir para `promocoes-loja.html`
2. Preencher formulário
3. **Data:** Hoje (23/12/2025) ou futura
4. Postar promoção
5. Ir para "Explorar" > selecionar loja própria
6. **Resultado esperado:** Promoção aparece ✅

### Cenário B: Promoção com data expirada
1. Ir para `promocoes-loja.html`
2. Preencher formulário com **data PASSADA** (ex: 20/12/2025)
3. Postar promoção
4. Ir para "Explorar" > selecionar loja própria
5. **Resultado esperado:** Promoção NÃO aparece ✅

### Verificar Console:
```
// DevTools > Console
// Esperado quando expira:
⏰ Promoção expirada filtrada: [título]
```

---

## ✅ PASSO 5: Verificar Campos Robustos (1 min)

### No navegador (DevTools > Console):
```javascript
// Simular promoção com campos alternativos
const promoAlternativa = {
    titulo: "Test",
    preco_de: 100,        // em vez de precoOriginal
    preco_por: 50,        // em vez de preco/precoPromocional
    imagem_url: "https://..." // em vez de imagem
};

// Se conseguir exibir sem erro: ✅ Funciona
```

---

## 🎯 RESUMO RÁPIDO

| Item | Verificação | Status |
|------|-------------|--------|
| Seção removida | Não existe em promocoes-loja.html | [ ] |
| Funções removidas | `typeof carregarPromocoes` = undefined | [ ] |
| localStorage removido | `localStorage.getItem('promosLoja')` = null | [ ] |
| Filtro data | Promo expirada não aparece | [ ] |
| Log correto | "⏰ Promoção expirada filtrada" no console | [ ] |
| Campos robustos | Aceita `preco_de`, `preco_por`, etc | [ ] |

---

## 🚨 Troubleshooting

### Problema: Seção ainda aparece
```
Solução:
1. Fazer Ctrl+Shift+Delete (limpar cache)
2. Ou Ctrl+F5 (força reload)
3. Se continuar, arquivo não foi salvo
```

### Problema: Erro "carregarPromocoes is not defined"
```
Solução:
1. Arquivo promocoes-loja.html não foi modificado
2. Verificar se as linhas foram deletadas
3. Procurar por "carregarPromocoes" no arquivo
```

### Problema: Promoção expirada ainda aparece
```
Solução:
1. Verificar se js/script.js foi modificado
2. Confirmar se o filtro de data está presente
3. Limpar cache do navegador
```

### Problema: Imagem não carrega
```
Solução:
1. Normal (placeholder deve aparecer)
2. Verificar console para erros
3. Confirmar que arquivo existe no Storage
```

---

## ✨ Próximos Passos

Após passar nestes 5 testes rápidos:
1. ✅ Executar checklist completo: `CHECKLIST_VALIDACAO_EXIBICAO_PROMOCOES.md`
2. ✅ Testar com múltiplos dispositivos
3. ✅ Testar com datas em diferentes timezones
4. ✅ Validar Storage Supabase (sem arquivos órfãos)

---

**Tempo total:** ~5 minutos
**Complexidade:** Baixa
**Risco de erro:** Baixo
