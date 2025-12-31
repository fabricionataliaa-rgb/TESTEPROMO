# 👍 Sistema de Curtidas

Interação dos usuários com stories e promoções.

## Características

- **Simples**: Um clique para curtir/descurtir
- **Visibilidade**: Contador de curtidas visível
- **Persistência**: Salvo em localStorage e Supabase
- **Feedback**: Animação visual ao curtir

## Tabela de Dados

```sql
CREATE TABLE likes (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  story_id BIGINT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, story_id)
);

CREATE INDEX idx_likes_story ON likes(story_id);
```

## Como Funciona

1. Usuário clica no ícone de curtida
2. Sistema verifica autenticação
3. Registra a curtida no banco
4. Incrementa contador visual
5. Salva em localStorage para offline

## Validações

- ✅ Usuário autenticado?
- ✅ Story/Promo ainda ativa?
- ✅ Usuário já curtiu?

---

Implementação: `js/curtidas.js`
