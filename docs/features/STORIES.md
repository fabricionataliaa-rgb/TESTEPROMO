# 📸 Sistema de Stories

Histórias temporárias que expiram em 24 horas.

## Características

- **Duração**: 24 horas (auto-expira)
- **Limite**: Disponível para PRO e PREMIUM
- **Upload**: Arrastar e soltar ou selecionar arquivo
- **Formatos**: JPG, PNG, WebP
- **Tamanho**: Máximo 5MB
- **Legenda**: Até 500 caracteres
- **Hashtags**: Suporte completo

## Como Postar

1. Acesse **Dashboard da Loja**
2. Clique em **"+ Postar Story"**
3. Selecione ou arraste uma imagem
4. Adicione legenda (opcional)
5. Adicione hashtags (opcional)
6. Clique **"Postar Story"**

## No Feed

Stories aparecem em:
- Carrousel no topo da Home
- Notificação para seguidores
- Desaparecem automaticamente após 24h

## Dados Armazenados

```javascript
{
  id: 1,
  loja_id: 123,
  imagem_url: "https://...",
  caption: "Confira nosso novo produto!",
  hashtags: "#novo #promo",
  created_at: "2025-01-20T10:00:00Z",
  expires_at: "2025-01-21T10:00:00Z",
  likes: 0
}
```

---

Implementação: `js/stories-upload.js`
