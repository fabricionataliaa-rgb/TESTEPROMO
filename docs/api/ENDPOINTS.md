# 🔗 Referência de Endpoints

API REST usada pelo PromoCity (Supabase).

## Autenticação

### Sign Up (Criar Conta)
```
POST /auth/v1/signup
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}

Response: { user, session }
```

### Sign In (Login)
```
POST /auth/v1/token?grant_type=password
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}

Response: { access_token, refresh_token }
```

### Sign Out (Logout)
```
POST /auth/v1/logout
Authorization: Bearer <token>
```

## Comercios (Lojas)

### Listar Todas
```
GET /rest/v1/comercios
```

### Buscar por ID
```
GET /rest/v1/comercios?id=eq.123
```

### Inserir Nova
```
POST /rest/v1/comercios
Content-Type: application/json

{
  "nome": "Loja ABC",
  "email": "contato@loja.com",
  "categoria": "Alimentação",
  "plano": "free"
}
```

### Atualizar
```
PATCH /rest/v1/comercios?id=eq.123
Content-Type: application/json

{
  "plano": "pro",
  "views": 150
}
```

## Stories

### Listar Stories
```
GET /rest/v1/stories_loja
```

### Stories de uma Loja
```
GET /rest/v1/stories_loja?loja_id=eq.123
```

### Inserir Story
```
POST /rest/v1/stories_loja
Content-Type: application/json

{
  "loja_id": 123,
  "imagem_url": "https://...",
  "caption": "Novo produto!",
  "expires_at": "2025-01-21T10:00:00Z"
}
```

## Promoções

### Listar Promoções
```
GET /rest/v1/promocoes_loja
```

### Ativas Apenas
```
GET /rest/v1/promocoes_loja?ativa=eq.true
```

### Inserir Promoção
```
POST /rest/v1/promocoes_loja
Content-Type: application/json

{
  "loja_id": 123,
  "titulo": "50% OFF",
  "preco_original": 100,
  "preco_promocional": 50,
  "data_termino": "2025-01-30"
}
```

## Curtidas (Likes)

### Inserir Curtida
```
POST /rest/v1/likes
Content-Type: application/json
Authorization: Bearer <token>

{
  "user_id": "uuid...",
  "story_id": 123
}
```

### Remover Curtida
```
DELETE /rest/v1/likes?user_id=eq.uuid&story_id=eq.123
Authorization: Bearer <token>
```

---

## Headers Obrigatórios

```
Authorization: Bearer <ANON_KEY>
apikey: <ANON_KEY>
Content-Type: application/json
```

## Exemplo com cURL

```bash
curl -X GET 'https://seu-projeto.supabase.co/rest/v1/comercios' \
  -H 'apikey: sua-chave-aqui' \
  -H 'Authorization: Bearer sua-chave-aqui'
```

---

Veja `js/lojas-supabase.js` para implementação em JavaScript.
