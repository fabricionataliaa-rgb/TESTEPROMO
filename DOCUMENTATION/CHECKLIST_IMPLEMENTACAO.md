# ✅ CHECKLIST DE IMPLEMENTAÇÃO - PromoCity

**Versão:** 1.0  
**Data:** 27 de Dezembro de 2025  
**Status:** Pronto para Usar  

---

## 📋 COMO USAR ESTE CHECKLIST

1. **Imprima ou copie** este arquivo
2. **Marque conforme progride** - [ ] vira [x]
3. **Rastreie tempo** - coloque a hora ao lado
4. **Dúvidas?** Consulte documentos referenciados

---

## 🚀 HOJE (Crítico - 1 hora)

### Preparação (5 min)
- [ ] Ler `RELATORIO_AUDITORIA_FINAL.md`
- [ ] Entender o que foi feito
- [ ] Tempo: __:__ a __:__

### Aplicar RLS Policies (20 min)
- [ ] Abrir Supabase Dashboard
- [ ] Ir para SQL Editor
- [ ] Abrir arquivo `docs/database/RLS_POLICIES_SEGURANCA.sql`
- [ ] Copiar tudo (Ctrl+A, Ctrl+C)
- [ ] Colar no Supabase (Ctrl+V)
- [ ] **EXECUTAR LINHA POR LINHA** (não tudo de uma vez)
  - [ ] Verificar RLS em comercios
  - [ ] Verificar RLS em stories_loja
  - [ ] Verificar RLS em promocoes_loja
  - [ ] Verificar RLS em likes
- [ ] Ver no Supabase: Auth → Policies (deve ter 15+ policies)
- [ ] Tempo: __:__ a __:__

### Verificar Banco de Dados (5 min)
- [ ] Abrir Supabase Dashboard
- [ ] Ir para Table Editor
- [ ] Selecionar tabela `comercios`
- [ ] Procurar coluna `user_id`
  - [ ] Se existe: ✅ Pronto
  - [ ] Se não existe: Executar migration em `docs/database/setup.sql`
- [ ] Verificar índice em user_id
  - [ ] Se existe: ✅ Pronto
  - [ ] Se não existe: Criar índice
- [ ] Tempo: __:__ a __:__

### Testar App Completa (30 min)
- [ ] Abrir site no navegador
- [ ] **Home (index.html)**
  - [ ] Carrega sem erros
  - [ ] Stories aparecem
  - [ ] Feed aparece
  - [ ] **Verificar:** Sem "pessoas vendo agora" ✅
- [ ] **Explorar (explorar.html)**
  - [ ] Lojas aparecem
  - [ ] Filtro por categoria funciona
  - [ ] Busca funciona
- [ ] **Login (auth.html)**
  - [ ] Página carrega
  - [ ] Pode fazer login (com usuário existente)
  - [ ] Pode fazer logout
- [ ] **Perfil (perfil.html)**
  - [ ] Após login, mostra loja
  - [ ] Botões funcionam
- [ ] **Stories (stories-upload.html)**
  - [ ] Se não tem loja: redireciona para cadastro ✅
  - [ ] Se tem loja: permite upload
  - [ ] Upload funciona
- [ ] **Promoções (promocoes-loja.html)**
  - [ ] Carrega sem erros
  - [ ] Pode fazer upload
- [ ] **Console do Navegador**
  - [ ] Pressione F12
  - [ ] Vá para Console
  - [ ] **Verificar:** Sem erros vermelhos ✅
  - [ ] Avisos amarelos são OK
- [ ] Tempo: __:__ a __:__

### Validação de Segurança Rápida (10 min)
- [ ] Fazer login como Lojista A
  - [ ] Postar story (deve funcionar)
  - [ ] Salvar ID do story criado
- [ ] Fazer logout
- [ ] Fazer login como Lojista B
  - [ ] Tentar deletar story de A (via console)
  - [ ] **Esperado:** ❌ Erro de permissão (RLS bloqueando)
  - [ ] Se funcionar (sem erro): ⚠️ RLS não aplicou corretamente
- [ ] Tempo: __:__ a __:__

### Resultado do Dia
- [ ] Tudo funcionando?
  - [ ] SIM ✅ → Pronto para próxima etapa
  - [ ] NÃO ❌ → Debugar (ver Troubleshooting)

**Tempo Total Hoje:** __:__ a __:__ (Total: ___h___)

---

## ⏳ SEMANA QUE VEM (Importante - 2-3 horas)

### RPC incrementar_views (10 min)
- [ ] Abrir `docs/database/setup.sql`
- [ ] Procurar função `incrementar_views`
- [ ] Copiar para Supabase SQL Editor
- [ ] Executar
- [ ] Testar chamada (opcional)
- [ ] Tempo: __:__ a __:__

### Validação em Promoções (20 min)
- [ ] Abrir `js/stories-upload.js`
- [ ] Ver como foi feita validação de ownership
- [ ] Aplicar mesma lógica em `promocoes-loja.html`
- [ ] Testar: Se não tem loja → redireciona
- [ ] Testar: Se tem loja → permite upload
- [ ] Tempo: __:__ a __:__

### Testes Finais Completos (30-60 min)
- [ ] Testar como Visitor (sem login)
  - [ ] Pode ver home? ✅
  - [ ] Pode postar story? ❌ (esperado)
  - [ ] Pode postar promoção? ❌ (esperado)
  - [ ] Pode curtir? ❌ (esperado)
- [ ] Testar como Autenticado (com login, sem loja)
  - [ ] Pode postar story? ❌ (esperado)
  - [ ] Pode curtir? ✅
- [ ] Testar como Lojista (autenticado + loja)
  - [ ] Pode postar story? ✅
  - [ ] Pode postar promoção? ✅
  - [ ] Pode editar sua loja? ✅
  - [ ] Pode editar outra loja? ❌ (esperado)
- [ ] Testar Security (RLS)
  - [ ] Lojista A deleta promo de B? ❌
  - [ ] Lojista A edita story de B? ❌
  - [ ] Direto pelo SQL (simular ataque)? ❌
- [ ] Testar Performance
  - [ ] Home carrega rápido?
  - [ ] Feed fluido ao scroll?
  - [ ] Sem lag ao curtir?
- [ ] Tempo: __:__ a __:__

### Resultado da Semana
- [ ] Tudo validado? 
  - [ ] SIM ✅ → Pronto para opcional/produção
  - [ ] NÃO ❌ → Corrigir (ver Troubleshooting)

**Tempo Total Semana:** __:__ a __:__ (Total: ___h___)

---

## 📦 OPCIONAL (Depois - 5 min)

### Limpeza de Documentação (5 min)
- [ ] Abrir `LIMPEZA_PASTAS_INUTIL.md`
- [ ] Fazer backup (git branch)
- [ ] Remover 54 arquivos históricos
- [ ] Commit: "🧹 Limpeza de documentação"
- [ ] Validar site ainda funciona
- [ ] Tempo: __:__ a __:__

### Modularizar JS (2-3 horas - opcional)
- [ ] Criar pasta `/js/modules`
- [ ] Organizar por funcionalidade:
  - [ ] /js/modules/auth/
  - [ ] /js/modules/stores/
  - [ ] /js/modules/stories/
  - [ ] /js/modules/promotions/
  - [ ] /js/modules/ui/
- [ ] Atualizar imports
- [ ] Testar tudo
- [ ] Tempo: __:__ a __:__

---

## 🆘 TROUBLESHOOTING

### Se RLS Policy falhar ao executar

**Problema:** Erro de sintaxe no SQL
```
Solução:
1. Copiar uma policy por vez (não tudo)
2. Ler o erro exato
3. Conferir nomes de tabelas
4. Conferir nomes de colunas
5. Retry
```

### Se o site quebrar após RLS

**Problema:** Nenhuma consulta funciona
```
Solução:
1. Ir para Supabase SQL Editor
2. Executar: DISABLE ROW LEVEL SECURITY;
3. (Isso é emergência apenas!)
4. Depois corrigir as policies
5. Reabilitar RLS
```

### Se app redireciona incorretamente

**Problema:** Validação de ownership não funciona
```
Solução:
1. Abrir Console (F12)
2. Ver erro exato
3. Verificar if obterMinhaLoja() está sendo chamada
4. Se retorna null, verificar se user está logado
5. Debugar passo a passo
```

### Se RPC não funciona

**Problema:** Função não encontrada
```
Solução:
1. Verificar se função foi criada em Supabase
2. Verificar nome exato da função
3. Verificar parâmetros
4. Testar no SQL Editor: SELECT incrementar_views(1);
```

---

## 📝 NOTAS DURANTE IMPLEMENTAÇÃO

### Dia: ____-____-______

Hora | Tarefa | Status | Notas
-----|--------|--------|-------
___:___ | | | 
___:___ | | | 
___:___ | | | 
___:___ | | | 

### Problemas Encontrados
```
1. _____________________________________________________________
2. _____________________________________________________________
3. _____________________________________________________________
```

### Soluções Aplicadas
```
1. _____________________________________________________________
2. _____________________________________________________________
3. _____________________________________________________________
```

---

## ✅ CHECKLIST FINAL (Antes de Deploy)

### Código
- [ ] Sem erros no console
- [ ] Sem warnings críticos
- [ ] Todos os testes passaram
- [ ] RLS policies aplicadas
- [ ] Security validada

### Banco de Dados
- [ ] user_id em comercios: ✅
- [ ] Índices criados: ✅
- [ ] RLS habilitado: ✅
- [ ] Policies aplicadas: ✅
- [ ] RPC functions: ✅

### Frontend
- [ ] Home funciona
- [ ] Login/logout funciona
- [ ] Stories upload funciona
- [ ] Promoções upload funciona
- [ ] Curtidas funciona
- [ ] Busca/filtros funciona

### Segurança
- [ ] Visitor não consegue postar
- [ ] Lojista A não edita loja B
- [ ] Lojista A não deleta promo B
- [ ] RLS bloqueando corretamente

### Documentação
- [ ] Documentação atualizada
- [ ] README claro
- [ ] APIs documentadas

### Deploy
- [ ] Backup feito
- [ ] Testes em desenvolvimento ✅
- [ ] Pronto para produção

---

## 🎯 RESPONDA ANTES DE COMEÇAR

**Você fez backup do código?**
- [ ] SIM (git commit)
- [ ] NÃO (fazer antes!)

**Você leu a documentação?**
- [ ] RELATORIO_AUDITORIA_FINAL.md
- [ ] COMECE_AQUI_AUDITORIA_RESUMIDA.md

**Você entende o que vai fazer?**
- [ ] SIM (posso começar)
- [ ] NÃO (ler documentação)

**Tempo disponível hoje?**
- [ ] 1 hora (para crítico)
- [ ] 3+ horas (para completo)

---

## 📊 ACOMPANHAMENTO

### Checklist Completado: ___% (___/___ itens)

### Tempo Gasto: ___ horas

### Problemas Encontrados: ___

### Tudo OK?
- [ ] SIM ✅ 
- [ ] NÃO ❌ (ver Troubleshooting)

### Próximo Passo?
- [ ] Nada (pronto para produção!)
- [ ] Esperar semana que vem (para complementos)
- [ ] Fazer limpeza (opcional)
- [ ] Modularizar JS (opcional)

---

**Boa sorte! Seu app vai ficar incrível! 🚀**

Qualquer dúvida: Ler documentação criada (tudo explicado)

---

**Checklist criado:** 27 de Dezembro de 2025  
**Tempo estimado:** 1-2 dias  
**Risco:** ZERO (pode desfazer com git reset)  
**Benefício:** ALTO (app 100% seguro e pronto)
