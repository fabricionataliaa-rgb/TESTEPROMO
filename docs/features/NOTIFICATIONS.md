# 🔔 Sistema de Notificações

Alertas em tempo real de atividades importantes.

## Tipos de Notificações

1. **Oferta Relâmpago** 🔥
   - Nova promoção postada
   - Desconto significativo

2. **Nova Loja** ⭐
   - Loja cadastrada na região
   - Seu ramo de negócio

3. **Story Novo** 📸
   - Loja que você segue
   - Postou novo story

4. **Bem-vindo** 👋
   - Primeira utilização
   - Onboarding

## Armazenamento

- **localStorage**: Estado local do usuário
- **Supabase**: Histórico de notificações

## Badge de Notificações

- Aparece no header
- Contador em tempo real
- Desaparece ao ler

## Acesso

- **Sem login**: Notificações públicas
- **Com login**: Notificações personalizadas
- **Lojista**: Notificações sobre sua loja

---

Implementação: `js/script.js` (função `setupNotifications()`)
