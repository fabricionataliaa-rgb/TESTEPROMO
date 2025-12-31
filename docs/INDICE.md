# 📚 Índice de Documentação

Bem-vindo aos docs! Use este índice para navegar.

---

## 🚀 Começar

**Você é novo aqui?**
→ Volte e leia `COMECE_AQUI.md` na raiz do projeto

---

## 📁 Pastas

### `implementacao/`
Guias de como cada feature foi implementada:
- Estrutura de código
- Padrões usados
- Integrações Supabase
- Configurações

**Use quando:**
- Precisa entender como algo foi feito
- Vai implementar nova feature similar
- Está fazendo refactor

### `testes/`
Como testar e validar funcionalidades:
- Checklists de teste
- Procedimentos de validação
- Guias de debugging
- Instruções de teste manual

**Use quando:**
- Terminou uma implementação e quer validar
- Está debugando um problema
- Quer garantir que algo funciona

### `auditoria/`
Análises, auditorias e troubleshooting:
- Problemas encontrados e soluções
- Auditorias de segurança
- Análises de estrutura
- Relatórios de correção

**Use quando:**
- Encontrou um bug
- Quer entender decisões passadas
- Precisa debugar algo complexo
- Quer contexto histórico

---

## 🔍 Exemplos de Uso

### "Como funciona o login?"
1. Leia `COMECE_AQUI.md` para visão geral
2. Vá em `implementacao/` e procure por `auth` ou `login`
3. Se não funcionar, vá em `auditoria/` procure relatórios sobre autenticação

### "Quero testar a publicação de promoções"
1. Vá em `testes/`
2. Procure por `TESTE_*` ou `CHECKLIST_*` sobre promoções
3. Siga o procedimento

### "Erro ao deletar uma publicação"
1. Vá em `auditoria/`
2. Procure por `VALIDACAO_*` ou `CORRECAO_*` sobre delete
3. Leia o problema e solução

---

## 🎯 Roadmap de Documentação

```
docs/
├── implementacao/
│   ├── Auth e Login.md
│   ├── Lojas e Comercios.md
│   ├── Stories Upload.md
│   ├── Promoções.md
│   ├── Supabase Storage.md
│   └── ... mais
│
├── testes/
│   ├── TESTE_LOGIN.md
│   ├── TESTE_STORIES.md
│   ├── CHECKLIST_VALIDACAO.md
│   └── ... mais
│
└── auditoria/
    ├── AUDITORIA_STORAGE.md
    ├── CORRECAO_BUG_*.md
    ├── RELATORIO_*.md
    └── ... mais
```

---

## 💡 Dicas

### Navegação rápida
- Pressione `Ctrl+F` (Find) para buscar por palavra-chave
- Se a pasta é grande, procure por nome do arquivo com prefixo

### Organizando seus docs
Se criar novo doc:
- Feature → `implementacao/`
- Validação/teste → `testes/`
- Bug/auditoria → `auditoria/`

### Atualizando docs
Quando fazer mudanças no código:
- Atualize o doc correspondente em `implementacao/`
- Se foi fix, documente em `auditoria/`
- Se precisa teste, crie em `testes/`

---

## 🔗 Links Úteis

- [README principal](../README.md)
- [Guia Rápido](../COMECE_AQUI.md)
- [Limpeza Concluída](../LIMPEZA_CONCLUIDA.md)

---

**Última atualização**: 26 de Dezembro de 2025
