# 🛠️ CORREÇÕES NECESSÁRIAS - SUPABASE STORAGE

**Prioridade:** 🔴 CRÍTICA + 🟡 ALTA  
**Risco:** Baixo (alterações isoladas, sem afetar dados existentes)  
**Tempo Estimado:** 30-45 minutos

---

## CORREÇÃO #1: Implementar Delete Completo (CRÍTICO)

### 📍 Localização
Arquivo: `deletar-publicacoes.html`  
Linhas: 775-842 (função de delete)

### ❌ CÓDIGO ATUAL (INCOMPLETO)
```javascript
if (deleteType === 'story') {
    // ❌ Delete APENAS da tabela - arquivo fica órfão!
    const { error, data } = await supabaseClient
        .from('stories')
        .delete()
        .eq('id', deleteItem);
    
    if (error) throw error;
}
```

### ✅ CÓDIGO CORRIGIDO
```javascript
if (deleteType === 'story') {
    try {
        // PASSO 1: Buscar URL da imagem ANTES de deletar
        const { data: storyData, error: selectError } = await supabaseClient
            .from('stories')
            .select('image_url')
            .eq('id', deleteItem)
            .single();
        
        if (selectError) throw selectError;
        
        // PASSO 2: Deletar arquivo do Storage se existir
        if (storyData?.image_url) {
            try {
                // Extrair path da URL pública
                // URL format: https://{project}.supabase.co/storage/v1/object/public/stories/{path}
                const urlParts = storyData.image_url.split('/object/public/');
                if (urlParts.length > 1) {
                    const fullPath = urlParts[1]; // "stories/..."
                    const bucketAndPath = fullPath.split('/').slice(1).join('/'); // Remove bucket
                    
                    console.log('🗑️ Deletando arquivo do Storage:', bucketAndPath);
                    const { error: deleteStorageError } = await supabaseClient.storage
                        .from('stories')
                        .remove([bucketAndPath]);
                    
                    if (deleteStorageError) {
                        console.warn('⚠️ Aviso ao deletar do Storage:', deleteStorageError);
                        // Não falha aqui - continua mesmo se Storage falhar
                    } else {
                        console.log('✅ Arquivo do Storage deletado');
                    }
                }
            } catch (storageError) {
                console.warn('⚠️ Erro ao processar delete do Storage:', storageError);
                // Não falha aqui - continua mesmo se Storage falhar
            }
        }
        
        // PASSO 3: Deletar registro da tabela
        const { error: deleteDbError } = await supabaseClient
            .from('stories')
            .delete()
            .eq('id', deleteItem);
        
        if (deleteDbError) throw deleteDbError;
        
        console.log('✅ Story deletada completamente (banco + storage)');
        
    } catch (error) {
        console.error('❌ Erro ao deletar story:', error);
        throw error;
    }
}
```

### ⚠️ VERSÃO ALTERNATIVA (SE CAMINHO NÃO FUNCIONAR)
Se a extração do path da URL não funcionar, usar esta função auxiliar:

```javascript
// Adicionar no topo do arquivo deletar-publicacoes.html
function extractStoragePath(publicUrl) {
    try {
        // Formato esperado: https://xxxxx.supabase.co/storage/v1/object/public/bucket_name/path/to/file
        const match = publicUrl.match(/\/public\/([^?]+)/);
        return match ? match[1] : null;
    } catch (e) {
        console.warn('Erro ao extrair path:', e);
        return null;
    }
}

// Usar na função de delete:
const storagePath = extractStoragePath(storyData.image_url);
if (storagePath) {
    const { error: deleteStorageError } = await supabaseClient.storage
        .from('stories')
        .remove([storagePath]);
}
```

---

## CORREÇÃO #2: Implementar Delete de Promoções (CRÍTICO)

### 📍 Localização
Arquivo: `deletar-publicacoes.html`  
Linhas: 808-842 (função de delete - promoções)

### ❌ CÓDIGO ATUAL
```javascript
else if (deleteType === 'promo') {
    // ❌ Delete APENAS da tabela - arquivo fica órfão!
    const { error, data } = await supabaseClient
        .from('promocoes')
        .delete()
        .eq('id', deleteItem);
    
    if (error) throw error;
}
```

### ✅ CÓDIGO CORRIGIDO
```javascript
else if (deleteType === 'promo') {
    try {
        // PASSO 1: Buscar URL da imagem ANTES de deletar
        const { data: promoData, error: selectError } = await supabaseClient
            .from('promocoes')
            .select('imagem_url')
            .eq('id', deleteItem)
            .single();
        
        if (selectError && selectError.code !== 'PGRST116') {
            throw selectError;
        }
        
        // PASSO 2: Deletar arquivo do Storage se existir
        if (promoData?.imagem_url) {
            try {
                // Extrair path da URL pública
                const urlParts = promoData.imagem_url.split('/object/public/');
                if (urlParts.length > 1) {
                    const fullPath = urlParts[1]; // "promocoes/..."
                    const bucketAndPath = fullPath.split('/').slice(1).join('/'); // Remove bucket
                    
                    console.log('🗑️ Deletando arquivo de promoção do Storage:', bucketAndPath);
                    const { error: deleteStorageError } = await supabaseClient.storage
                        .from('promocoes')
                        .remove([bucketAndPath]);
                    
                    if (deleteStorageError) {
                        console.warn('⚠️ Aviso ao deletar do Storage:', deleteStorageError);
                    } else {
                        console.log('✅ Arquivo de promoção do Storage deletado');
                    }
                }
            } catch (storageError) {
                console.warn('⚠️ Erro ao processar delete do Storage:', storageError);
            }
        }
        
        // PASSO 3: Deletar registro da tabela
        const { error: deleteDbError } = await supabaseClient
            .from('promocoes')
            .delete()
            .eq('id', deleteItem);
        
        if (deleteDbError) throw deleteDbError;
        
        console.log('✅ Promoção deletada completamente (banco + storage)');
        
    } catch (error) {
        console.error('❌ Erro ao deletar promoção:', error);
        throw error;
    }
}
```

---

## CORREÇÃO #3: Criar Storage Configuration (ALTA)

### 📍 Novo Arquivo
Criar: `js/storage-config.js`

### 📝 CONTEÚDO
```javascript
/**
 * CONFIGURAÇÃO CENTRALIZADA DO SUPABASE STORAGE
 * Padroniza nomes de buckets e paths
 * 
 * ✅ BENEFÍCIOS:
 * - Uma única fonte de verdade para nomes
 * - Fácil manutenção e refatoração
 * - Evita typos em nomes de bucket
 * - Padroniza paths de upload
 */

const STORAGE_CONFIG = {
    // Nomes dos buckets (NUNCA MUDAR SEM MIGRAÇÃO)
    buckets: {
        STORIES: 'stories',
        PROMOTIONS: 'promocoes',
        AVATARS: 'avatars',
        POSTS: 'posts'
    },
    
    // Padrões de path para cada tipo
    paths: {
        // Stories: stories/{loja_id}/{timestamp}-{filename}
        story: (lojaId) => `stories/${lojaId}`,
        
        // Promoções: promocoes/{user_id}/{timestamp}-{filename}
        promotion: (userId) => `promocoes/${userId}`,
        
        // Avatars: avatars/{user_id}/{timestamp}-{filename}
        avatar: (userId) => `avatars/${userId}`,
        
        // Posts/Capas: posts/{user_id}/{timestamp}-{filename}
        post: (userId) => `posts/${userId}`
    },
    
    // Limites de arquivo por tipo
    limits: {
        story: {
            maxSize: 5 * 1024 * 1024, // 5MB
            allowedTypes: ['image/jpeg', 'image/png', 'image/gif', 'image/webp']
        },
        promotion: {
            maxSize: 5 * 1024 * 1024, // 5MB
            allowedTypes: ['image/jpeg', 'image/png', 'image/gif', 'image/webp']
        },
        avatar: {
            maxSize: 2 * 1024 * 1024, // 2MB
            allowedTypes: ['image/jpeg', 'image/png', 'image/webp']
        },
        post: {
            maxSize: 10 * 1024 * 1024, // 10MB
            allowedTypes: ['image/jpeg', 'image/png', 'image/gif', 'image/webp']
        }
    },
    
    // Validar arquivo antes de upload
    validateFile(file, type) {
        const config = this.limits[type];
        if (!config) throw new Error(`Tipo desconhecido: ${type}`);
        
        if (file.size > config.maxSize) {
            throw new Error(`Arquivo muito grande. Máximo: ${config.maxSize / 1024 / 1024}MB`);
        }
        
        if (!config.allowedTypes.includes(file.type)) {
            throw new Error(`Tipo de arquivo não permitido: ${file.type}`);
        }
        
        return true;
    },
    
    // Sanitizar nome de arquivo
    sanitizeFilename(filename) {
        return filename
            .replace(/[^a-zA-Z0-9.-]/g, '_') // Apenas alfanuméricos, ponto, hífen
            .replace(/_{2,}/g, '_') // Remove underscores múltiplos
            .toLowerCase()
            .slice(0, 100); // Limitar a 100 caracteres
    },
    
    // Gerar path completo para upload
    generateUploadPath(type, userId, filename) {
        const basePath = this.paths[type](userId);
        const sanitized = this.sanitizeFilename(filename);
        const timestamp = Date.now();
        return `${basePath}/${timestamp}-${sanitized}`;
    },
    
    // Extrair bucket da URL pública
    extractStoragePath(publicUrl, bucketName) {
        try {
            // Formato: https://xxxxx.supabase.co/storage/v1/object/public/bucket_name/path/to/file
            const match = publicUrl.match(/\/public\/[^/]+\/(.+?)(?:\?|$)/);
            return match ? match[1] : null;
        } catch (e) {
            console.warn('Erro ao extrair path da URL:', e);
            return null;
        }
    }
};

// Exportar para uso global
window.STORAGE_CONFIG = STORAGE_CONFIG;
```

### 📍 Onde Incluir
Adicionar em `index.html` (após Supabase):
```html
<!-- Antes do script.js -->
<script src="js/storage-config.js"></script>
```

---

## CORREÇÃO #4: Melhorar uploadImagemSupabase() (ALTA)

### 📍 Localização
Arquivo: `cadastro.html`  
Linhas: 362-380

### ✅ CÓDIGO MELHORADO
```javascript
async function uploadImagemSupabase(file, bucket, caminho) {
    try {
        // Validar se bucket é conhecido
        if (!STORAGE_CONFIG.buckets[Object.keys(STORAGE_CONFIG.buckets).find(
            k => STORAGE_CONFIG.buckets[k] === bucket
        )]) {
            throw new Error(`Bucket desconhecido: ${bucket}`);
        }
        
        // Validar arquivo
        const tipoMap = {
            'avatars': 'avatar',
            'posts': 'post',
            'stories': 'story',
            'promocoes': 'promotion'
        };
        const tipo = tipoMap[bucket];
        if (tipo) {
            STORAGE_CONFIG.validateFile(file, tipo);
        }
        
        // Upload com melhor error handling
        const { data, error } = await supabaseClient.storage
            .from(bucket)
            .upload(caminho, file, { 
                cacheControl: '3600',
                upsert: false 
            });
        
        if (error) {
            console.error(`Erro ao fazer upload para ${bucket}:`, error);
            throw new Error(`Falha no upload: ${error.message}`);
        }

        // Retornar URL pública
        const { data: { publicUrl } } = supabaseClient.storage
            .from(bucket)
            .getPublicUrl(caminho);
        
        console.log(`✅ Upload bem-sucedido para ${bucket}:`, publicUrl);
        return publicUrl;
        
    } catch (error) {
        console.error('❌ Erro ao fazer upload:', error);
        return null;
    }
}
```

---

## CORREÇÃO #5: Atualizar Paths de Upload (MÉDIA)

### 📍 Localização 1: `promocoes-loja.html`
**Linhas:** 772-777

### ❌ ATUAL
```javascript
const fileName = `promo_${Date.now()}.jpg`;
const { error: uploadError } = await supabaseClient.storage
    .from('promocoes')
    .upload(`${session.user.id}/${fileName}`, blob);
```

### ✅ MELHORADO
```javascript
const fileName = `promo_${Date.now()}.jpg`;
const uploadPath = STORAGE_CONFIG.generateUploadPath(
    'promotion',
    session.user.id,
    fileName
);
const { error: uploadError } = await supabaseClient.storage
    .from('promocoes')
    .upload(uploadPath, blob);
```

### 📍 Localização 2: `cadastro.html`
**Linhas:** 454-460

### ❌ ATUAL
```javascript
const logoPath = `${authData.user.id}-logo-${Date.now()}`;
logoUrl = await uploadImagemSupabase(logoFile, 'avatars', logoPath);

const capaPath = `${authData.user.id}-capa-${Date.now()}`;
capaUrl = await uploadImagemSupabase(capaFile, 'posts', capaPath);
```

### ✅ MELHORADO
```javascript
const logoPath = STORAGE_CONFIG.generateUploadPath('avatar', authData.user.id, logoFile.name);
logoUrl = await uploadImagemSupabase(logoFile, 'avatars', logoPath) || logoUrl;

const capaPath = STORAGE_CONFIG.generateUploadPath('post', authData.user.id, capaFile.name);
capaUrl = await uploadImagemSupabase(capaFile, 'posts', capaPath) || capaUrl;
```

---

## TABELA DE MUDANÇAS

| Arquivo | Tipo | Seção | Alteração | Risco |
|---------|------|-------|-----------|-------|
| `deletar-publicacoes.html` | CRÍTICO | Delete Stories | Adicionar delete do Storage | Baixo |
| `deletar-publicacoes.html` | CRÍTICO | Delete Promos | Adicionar delete do Storage | Baixo |
| `js/storage-config.js` | NOVO | Configuração | Criar arquivo novo | Nenhum |
| `cadastro.html` | ALTA | Uploads | Melhorar paths e validação | Baixo |
| `promocoes-loja.html` | ALTA | Upload de Promos | Usar storage-config | Baixo |
| `index.html` | ALTA | Scripts | Adicionar storage-config.js | Nenhum |

---

## 🔐 SEGURANÇA - RLS Policies

### 📝 Recomendação
Adicionar RLS (Row Level Security) no Supabase Console > Storage > Policies

```sql
-- Permitir upload apenas do seu próprio diretório
create policy "Users can upload to their own folder"
on storage.objects
for insert
with check (
  (bucket_id = 'stories' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'promocoes' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'posts' AND auth.uid()::text = (storage.foldername(name))[1])
);

-- Permitir delete apenas dos próprios arquivos
create policy "Users can delete their own files"
on storage.objects
for delete
using (
  (bucket_id = 'stories' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'promocoes' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]) OR
  (bucket_id = 'posts' AND auth.uid()::text = (storage.foldername(name))[1])
);

-- Permitir leitura pública (já é padrão)
create policy "Anyone can read from public buckets"
on storage.objects
for select
using (bucket_id IN ('stories', 'promocoes', 'avatars', 'posts'));
```

---

## ✅ CHECKLIST DE IMPLEMENTAÇÃO

### Antes de Começar
- [ ] Fazer backup do código atual
- [ ] Validar que nenhum delete está em uso simultâneo

### Implementação
- [ ] Criar `js/storage-config.js`
- [ ] Adicionar referência em `index.html`
- [ ] Atualizar `deletar-publicacoes.html` - Delete Stories
- [ ] Atualizar `deletar-publicacoes.html` - Delete Promos
- [ ] Atualizar `cadastro.html` - Paths de upload
- [ ] Atualizar `promocoes-loja.html` - Paths de upload

### Testes
- [ ] Upload de story funciona
- [ ] Upload de promoção funciona
- [ ] Upload de avatar funciona
- [ ] Upload de capa funciona
- [ ] Delete de story remove do Storage
- [ ] Delete de promoção remove do Storage
- [ ] Nenhum erro no console
- [ ] URLs públicas funcionam

### Validação
- [ ] Nenhum arquivo órfão criado
- [ ] RLS policies aplicadas no Supabase
- [ ] Documentação atualizada

---

**Tempo Total de Implementação:** ~45 minutos  
**Tempo Total de Testes:** ~15 minutos
