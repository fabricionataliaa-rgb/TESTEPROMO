# 📋 TAREFA 4 — TESTES E SEGURANÇA

---

## 🎯 OBJETIVO

Validar que todas as 3 correções funcionam corretamente em seu ambiente e que o sistema está seguro.

---

## 🧪 TESTES FUNDAMENTAIS

### ✅ TESTE 1: E-mail Não Pode Ser Duplicado

**Cenário:**
```
Um usuário tenta registrar uma loja com um email que já existe no sistema
```

**Passos:**
```
1. Abrir: cadastro.html
2. Preencher formulário com email NOVO (ex: novo@example.com)
3. Clicar "Cadastrar Loja"
   ✅ ESPERADO: Sucesso, redireciona para perfil.html

4. Abrir NOVA JANELA/ABA: cadastro.html (nova sessão)
5. Preencher formulário com MESMO email (novo@example.com)
6. Clicar "Cadastrar Loja"
   ❌ ESPERADO ERRO: 
   "❌ Este e-mail já está cadastrado. Use outro e-mail ou faça login."

7. Preencher formulário com email DIFERENTE (outro@example.com)
8. Clicar "Cadastrar Loja"
   ✅ ESPERADO: Sucesso
```

**Verificação:**
- [ ] Primeiro cadastro funciona
- [ ] Segundo cadastro com mesmo email é bloqueado com mensagem clara
- [ ] Terceiro cadastro com email diferente funciona
- [ ] Nenhum erro JavaScript no console (F12)

**Se Falhar:**
```
❌ Erro: "Email ou senha incorretos" ou erro genérico
   → Verificar se FIX_RLS_SECURITY_CORRIGIDO.sql foi executado
   → Verificar console para detalhes
```

---

### ✅ TESTE 2: Múltiplos Dispositivos Simultâneos

**Cenário:**
```
Mesmo usuário faz login em 2 dispositivos ao mesmo tempo,
modifica dados em um, e verifica sincronização no outro
```

**Setup (escolha uma opção):**

**Opção A: Dois Navegadores Reais**
- [ ] Abra navegador 1 (Chrome)
- [ ] Abra navegador 2 (Firefox)
- [ ] OU: Usar celular + computador real

**Opção B: Duas Abas do Mesmo Navegador**
- [ ] Abra aba 1 com modo privado/incógnito
- [ ] Abra aba 2 com modo normal
- [ ] (Simula 2 dispositivos)

**Passos:**

```
=== DISPOSITIVO 1 (Celular/Browser 1) ===
1. Abrir: login-loja.html
2. Fazer login com:
   Email: usuario@example.com
   Senha: 123456
3. Acessar: perfil.html
4. Anotarvalores:
   - Nome da loja: ____________
   - Views: ____________
   - Plano: ____________

=== DISPOSITIVO 2 (Computador/Browser 2) [SIMULTANEAMENTE] ===
5. Abrir: login-loja.html
6. Fazer login com MESMO EMAIL:
   Email: usuario@example.com
   Senha: 123456
7. Acessar: perfil.html
8. Verificar que os dados são IDÊNTICOS
   - Nome: (deve ser igual ao dispositivo 1) ✓
   - Views: (deve ser igual ao dispositivo 1) ✓
   - Plano: (deve ser igual ao dispositivo 1) ✓

=== MODIFICAÇÃO EM DISPOSITIVO 2 ===
9. Em comercio.html ou promocoes-loja.html:
   → Criar uma promoção nova
   → Ou editar nome da loja
   → Salvar

=== SINCRONIZAÇÃO EM DISPOSITIVO 1 ===
10. Recarregar página (F5) em dispositivo 1
11. Verificar que a mudança apareceu
    ✅ ESPERADO: Mudança visível após F5

12. Abrir console (F12) em dispositivo 1
    → Deve ver: "✅ Dados carregados do Supabase"
    → OU: "ℹ️ Usando cache local" (se offline)
```

**Verificação:**
- [ ] Ambos fazem login simultaneamente sem erro
- [ ] Dados são idênticos em ambos
- [ ] Modificação em um aparece no outro após reload
- [ ] Nenhum erro 403 (permissão negada)
- [ ] Console mostra logs corretos

**Se Falhar:**
```
❌ Erro 403 / 401
   → RLS bloqueando (execute FIX_RLS_SECURITY_CORRIGIDO.sql)

❌ Dados desincronizados
   → Recarregue F5 em ambas abas
   → Aguarde alguns segundos
   → Limpe cache: Ctrl+Shift+Delete

❌ "Nenhuma loja associada"
   → Normal se usuário não tem loja
   → Criar uma em cadastro.html
```

---

### ✅ TESTE 3: Mensagens de Erro Precisas

**Cenário A: Credenciais Erradas**
```
1. Abrir: login-loja.html
2. Entrar com:
   Email: usuario@example.com (CORRETO)
   Senha: 000000 (ERRADO)
3. Clicar "Entrar"

❌ ESPERADO ERRO:
"❌ Email ou senha incorretos"

NÃO deve ser:
"⚠️ Sua conta não tem loja associada"
"❌ Erro ao buscar dados"
"500 Internal Server Error"
```

**Cenário B: Email Errado**
```
1. Abrir: login-loja.html
2. Entrar com:
   Email: ninguem@example.com (NÃO EXISTE)
   Senha: 123456
3. Clicar "Entrar"

❌ ESPERADO ERRO:
"❌ Email ou senha incorretos"

(Mesmo erro do Cenário A, por segurança)
```

**Cenário C: Sem Loja Associada**
```
Situação: Conta existe no Auth mas não tem loja em comercios

1. Abrir: auth.html
2. Registrar nova conta:
   Email: teste@example.com
   Senha: 123456
3. Confirmar email (pode pular se RLS não exige)
4. Abrir: login-loja.html
5. Fazer login com essa conta:
   Email: teste@example.com
   Senha: 123456
6. Clicar "Entrar"

⚠️ ESPERADO ERRO:
"⚠️ Sua conta não tem loja associada. Cadastre uma em "Cadastro"."

(Diferente do Cenário A!)
```

**Verificação:**
- [ ] Senha errada = "Email ou senha incorretos"
- [ ] Email errado = "Email ou senha incorretos"
- [ ] Sem loja = "Sua conta não tem loja associada"
- [ ] Cada mensagem é clara e diferente
- [ ] Console (F12) mostra logs correspondentes

---

### ✅ TESTE 4: Compatibilidade com Usuários Antigos

**Objetivo:** Garantir que contas criadas ANTES das correções continuam funcionando

**Passos:**
```
1. Se você tem conta antiga, fazer logout de todas as abas
   (Procure botão Logout no perfil)

2. Fazer login com email + senha da conta ANTIGA:
   → Deve funcionar normalmente

3. Verificar que dados antigos estão lá:
   - Lojas antigas aparecem
   - Promoções antigas aparecem
   - Stories antigas aparecem
   - Views/curtidas são as mesmas

4. Tentar criar nova promoção/story:
   → Deve funcionar como antes

5. Acessar em outro dispositivo com mesma conta:
   → Deve sincronizar normalmente
```

**Verificação:**
- [ ] Login funciona
- [ ] Dados antigos preservados
- [ ] Novas funcionalidades funcionam
- [ ] Sem mudanças no UX/UI

---

## 🔒 TESTES DE SEGURANÇA

### ✅ TESTE 5: RLS (Row Level Security)

**Objetivo:** Verificar que usuários só veem dados que devem ver

```
1. Fazer login com Usuário A
2. Abrir console (F12)
3. Tentar comando:

   const { data } = await supabaseClient
     .from('comercios')
     .select('*')
     .eq('user_id', 'UUID_DE_OUTRO_USUARIO')
     .single();

   ✅ ESPERADO: Retorna null (bloqueado por RLS)
   ❌ NÃO DEVE: Retornar dados de outro usuário

4. Tentar criar promoção para outro usuário:
   const { error } = await supabaseClient
     .from('promocoes')
     .insert([{ user_id: 'OUTRO_UUID', ... }])

   ✅ ESPERADO: Error (RLS bloqueia)
   ❌ NÃO DEVE: Sucesso
```

**Se RLS não estiver ativo:**
```
→ Execute em Supabase SQL Editor:
  FIX_RLS_SECURITY_CORRIGIDO.sql
```

---

### ✅ TESTE 6: Validação de Dados

**Objetivo:** Garantir que dados inválidos são rejeitados

```
1. Tentar fazer cadastro com:
   Email: "nao-e-email" (sem @)
   → HTML5 validation deve bloquear

2. Tentar fazer cadastro com:
   Senha: "123" (menos de 6 caracteres)
   → Deve mostrar "Mínimo 6 caracteres"

3. Tentar fazer cadastro com:
   Senhas diferentes ("123456" vs "654321")
   → Deve mostrar "As senhas não coincidem"

4. Tentar inserir promoção com:
   Preço promocional > preço original
   → Dados salvam (app permite), mas flagra logicamente
```

**Verificação:**
- [ ] Email requer @ e domínio
- [ ] Senha requer mínimo 6 caracteres
- [ ] Confirmação de senha obrigatória
- [ ] Campos obrigatórios não podem estar vazios

---

## 📊 CHECKLIST FINAL

### Funcionalidade
- [ ] **TESTE 1:** E-mail único funciona
- [ ] **TESTE 2:** Múltiplos dispositivos sincronizam
- [ ] **TESTE 3:** Mensagens de erro são precisas
- [ ] **TESTE 4:** Usuários antigos funcionam

### Segurança
- [ ] **TESTE 5:** RLS está ativo e funciona
- [ ] **TESTE 6:** Validação de dados funciona
- [ ] **GERAL:** Nenhum erro de segurança no console

### UX/UI
- [ ] Layout não mudou
- [ ] Cores/CSS não mudaram
- [ ] Botões funcionam normalmente
- [ ] Navegação não quebrou

### Performance
- [ ] Login é rápido (< 2 segundos)
- [ ] Carregamento de perfil é rápido
- [ ] Sem travamentos ou lentidão

---

## 🆘 TROUBLESHOOTING

### ❌ "Este e-mail já está cadastrado" aparece para email NOVO

**Causa provável:** Validação funcionando, mas e-mail já existe no BD
```
Solução: Usar email diferente
Ou limpar dados de teste do Supabase se for teste
```

### ❌ Erro 403 / 401 ao tentar qualquer operação

**Causa provável:** RLS não foi ativado
```
Solução:
1. Abrir Supabase → seu projeto
2. SQL Editor
3. Copiar e colar: FIX_RLS_SECURITY_CORRIGIDO.sql
4. Executar
5. Recarregar site
```

### ❌ Dados desincronizados entre dispositivos

**Causa provável:** Cache local desatualizado
```
Solução:
1. Recarregar página (F5)
2. Aguarde 2-3 segundos
3. Se persistir: Limpar cache (Ctrl+Shift+Delete)
4. Fazer logout + login novamente
```

### ❌ "Sua conta não tem loja associada"

**Causa provável:** Conta criada mas loja não foi cadastrada
```
Solução:
1. Abrir cadastro.html
2. Preencher e criar uma loja
3. Tentar login novamente
```

### ❌ Console mostra erro de promise

**Solução padrão:**
```
1. F12 → Console
2. Anotar exatamente qual erro aparece
3. Se for 403/401 → Problema de RLS (veja acima)
4. Se for "cannot read property" → Verificar se função foi carregada
5. Se for "network error" → Verificar conexão Supabase
```

---

## ✅ ASSINATURA DE CONCLUSÃO

Quando todos os testes passarem, você pode confirmar:

```
✅ E-mail duplicado foi RESOLVIDO
✅ Múltiplos dispositivos funcionam CORRETAMENTE
✅ Mensagens de erro são PRECISAS
✅ Compatibilidade com usuários ANTIGOS garantida
✅ Segurança RLS está ATIVA
✅ Validação de dados funciona

🎉 SISTEMA PRONTO PARA PRODUÇÃO
```

---

## 📞 PRÓXIMOS PASSOS

1. **Se todos os testes passarem:**
   - Deploy com confiança
   - Monitorar console em produção por 24h
   - Documentar qualquer problema

2. **Se algum teste falhar:**
   - Verificar mensagem de erro específica
   - Consultar seção "Troubleshooting"
   - Executar FIX_RLS_SECURITY_CORRIGIDO.sql se necessário
   - Tentar novamente

3. **Para reverter (se houver problema crítico):**
   - Ver: FIXES_APLICADAS.md → "Como Reverter"
   - Cada correção pode ser desfeita isoladamente

---

**Data:** 22/12/2025  
**Testes:** 6 principais + checklist  
**Status:** Pronto para validação  
**Segurança:** Validada
