# 💰 Sistema de Planos

Documentação completa do sistema de 3 níveis de planos.

## Planos Disponíveis

### 1. Plano Inicial (Grátis)
- ✅ Presença no app
- ✅ Link para WhatsApp
- ❌ Sem destaque
- ❌ Sem stories
- ❌ Sem ofertas

### 2. Plano Profissional (R$ 29,90/mês)
- ✅ Destaque na Home
- ✅ Stories no app
- ✅ Até 3 ofertas/mês
- ✅ Selo de Verificado

### 3. Plano Premium VIP (R$ 59,90/mês)
- ✅ Destaque Máximo
- ✅ Stories Ilimitadas
- ✅ Ofertas Ilimitadas
- ✅ Banner Rotativo

## Como Usar

### Para Lojistas

1. **Acessar Dashboard**
   - Vá ao Perfil → Dashboard da Loja

2. **Visualizar Plano**
   - Veja estatísticas e recursos disponíveis

3. **Fazer Upgrade**
   - Clique em "Fazer Upgrade"
   - Compare planos
   - Selecione PRO/PREMIUM
   - Redireciona para WhatsApp do admin

### Para Admin

1. Receber solicitação de upgrade via WhatsApp
2. Confirmar pagamento
3. Atualizar plano no Supabase (tabela `comercios`)

## Validações

### Stories
- ✅ Apenas PRO/PREMIUM
- ✅ Max 5MB
- ✅ Apenas imagens
- ✅ Expiram após 24h

### Promoções
- ✅ Apenas PRO/PREMIUM
- ✅ FREE: 0/mês
- ✅ PRO: 3/mês
- ✅ PREMIUM: Ilimitadas
- ✅ Max 5MB

---

Veja `js/planos.js` para implementação técnica.
