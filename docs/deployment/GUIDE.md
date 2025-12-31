# 🚀 Guia de Deploy

Como publicar PromoCity em produção.

## Opções de Hosting

### 1. Vercel (Recomendado)
Grátis, rápido, integração Git perfeita.

**Passo 1: Preparar Código**
```bash
git add .
git commit -m "Deploy: PromoCity v1.0"
git push origin main
```

**Passo 2: Conectar Vercel**
1. Acesse [vercel.com](https://vercel.com)
2. Clique "New Project"
3. Selecione seu repositório
4. Clique "Deploy"

**Passo 3: Configurar Variáveis**
1. Vá para Settings → Environment Variables
2. Adicione:
   ```
   VITE_SUPABASE_URL=https://seu-projeto.supabase.co
   VITE_SUPABASE_ANON_KEY=sua-chave-aqui
   ```

### 2. Netlify
Alternativa popular, muito similar a Vercel.

1. Acesse [netlify.com](https://netlify.com)
2. Clique "New site from Git"
3. Selecione repositório
4. Configure variáveis de ambiente
5. Deploy automático a cada push

### 3. GitHub Pages
Grátis mas limitado (apenas estático).

1. Habilite GitHub Pages em Settings
2. Selecione branch `main`
3. Acesse seu site em `https://seu-usuario.github.io/promocity`

## Pré-Deploy Checklist

- [ ] Todas as variáveis de ambiente configuradas
- [ ] Credentials do Supabase corretas
- [ ] Service Worker registrado
- [ ] Manifest.json validado
- [ ] Imagens otimizadas
- [ ] Cache limpo no navegador
- [ ] Testes passando

## Otimizações para Produção

### 1. Minificar CSS/JS
```bash
npm install -D esbuild
esbuild js/*.js --minify --outdir=dist
```

### 2. Comprimir Imagens
```bash
npm install -g imagemin imagemin-mozjpeg
imagemin assets/img/* --plugin=mozjpeg --out-dir=assets/img
```

### 3. Service Worker Cache
Atualizar `sw.js` com versão:
```javascript
const CACHE_VERSION = 'v1.0.0';
const CACHE_NAME = `promocity-${CACHE_VERSION}`;
```

## Monitoramento

### Rastrear Erros
1. Conectar Sentry ou similar
2. Adicionar logging
3. Monitorar performance

### Métricas
- Tempo de carregamento
- Taxa de erro
- Usuários ativos
- Taxa de conversão

## Rollback

Se algo der errado:

```bash
# Revert último deploy
git revert HEAD
git push

# Ou manual
git reset --hard <commit-anterior>
```

---

**Primeira publicação?** Comece com Vercel, é mais fácil! 🚀
