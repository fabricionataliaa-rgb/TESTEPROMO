-- ============================================
-- RLS POLICIES PARA SEGURANÇA
-- PromoCity - Proteção de Dados por Usuário
-- ============================================
-- Execute essas políticas no Supabase SQL Editor
-- Após executar, teste em "Auth" > "Policies"

-- ============================================
-- 1. COMERCIOS (Lojas)
-- ============================================

-- ✅ Qualquer um pode ler (SELECT) - já existe
-- CREATE POLICY "Anyone can view comercios"
-- ON comercios FOR SELECT
-- USING (true);

-- Remover policy genérica antiga se existir e substituir por:

-- ✅ UPDATE: Apenas o dono (lojista) pode editar sua loja
CREATE POLICY "Lojista pode editar sua loja"
ON comercios FOR UPDATE
USING (auth.uid()::text = user_id::text)
WITH CHECK (auth.uid()::text = user_id::text);

-- ✅ DELETE: Apenas o dono pode deletar sua loja
CREATE POLICY "Lojista pode deletar sua loja"
ON comercios FOR DELETE
USING (auth.uid()::text = user_id::text);

-- ✅ INSERT: Apenas usuários autenticados podem criar lojas (já existe)
-- CREATE POLICY "Users can insert comercios"
-- ON comercios FOR INSERT
-- WITH CHECK (auth.role() = 'authenticated');

-- ============================================
-- 2. STORIES_LOJA (Stories das Lojas)
-- ============================================

-- ✅ Qualquer um pode ler (SELECT) - já existe
-- CREATE POLICY "Anyone can view stories"
-- ON stories_loja FOR SELECT
-- USING (true);

-- ✅ INSERT: Apenas lojista daquela loja pode postar stories
CREATE POLICY "Lojista pode postar stories de sua loja"
ON stories_loja FOR INSERT
WITH CHECK (
    -- Verificar se o usuário autenticado é o dono da loja
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ✅ UPDATE: Apenas lojista pode editar suas stories
CREATE POLICY "Lojista pode editar suas stories"
ON stories_loja FOR UPDATE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
)
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ✅ DELETE: Apenas lojista pode deletar suas stories
CREATE POLICY "Lojista pode deletar suas stories"
ON stories_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ============================================
-- 3. PROMOCOES_LOJA (Promoções)
-- ============================================

-- ✅ Qualquer um pode ler (SELECT) - já existe
-- CREATE POLICY "Anyone can view promos"
-- ON promocoes_loja FOR SELECT
-- USING (true);

-- ✅ INSERT: Apenas lojista daquela loja pode criar promoções
CREATE POLICY "Lojista pode criar promoções de sua loja"
ON promocoes_loja FOR INSERT
WITH CHECK (
    -- Verificar se o usuário autenticado é o dono da loja
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ✅ UPDATE: Apenas lojista pode editar suas promoções
CREATE POLICY "Lojista pode editar suas promoções"
ON promocoes_loja FOR UPDATE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
)
WITH CHECK (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ✅ DELETE: Apenas lojista pode deletar suas promoções
CREATE POLICY "Lojista pode deletar suas promoções"
ON promocoes_loja FOR DELETE
USING (
    auth.uid()::text IN (
        SELECT user_id FROM comercios WHERE id = loja_id
    )
);

-- ============================================
-- 4. LIKES (Curtidas)
-- ============================================

-- ✅ Qualquer um pode ler (SELECT) - já existe
-- CREATE POLICY "Anyone can view likes"
-- ON likes FOR SELECT
-- USING (true);

-- ✅ INSERT: Apenas o usuário pode curtir com seu próprio ID
-- CREATE POLICY "Users can insert likes"
-- ON likes FOR INSERT
-- WITH CHECK (auth.uid() = user_id);

-- ✅ DELETE: Apenas quem curtiu pode descurtir
CREATE POLICY "Usuário pode descurtir suas curtidas"
ON likes FOR DELETE
USING (auth.uid() = user_id);

-- ============================================
-- VERIFICAÇÃO APÓS APLICAR
-- ============================================

/*
Após executar as policies acima, teste:

1. Faça login como lojista A
   - Tente postar story: ✅ Deve funcionar
   - Tente editar story de lojista B: ❌ Deve falhar
   - Tente deletar promoção de lojista B: ❌ Deve falhar

2. Faça login como lojista B
   - Tente deletar story de lojista A: ❌ Deve falhar
   - Tente editar loja de lojista A: ❌ Deve falhar

3. Como visitor (não autenticado)
   - Tente postar story: ❌ Deve falhar
   - Tente curtir: ❌ Deve falhar

Se os testes falharem diferente do esperado:
- Verificar console do navegador (erro exato)
- Verificar logs do Supabase (SQL errors)
- Ajustar policies conforme necessário
*/
