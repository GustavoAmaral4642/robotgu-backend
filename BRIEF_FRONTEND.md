# 📧 BRIEF PARA FRONTEND: Seleção Manual de Contexto

**De:** Backend Team  
**Para:** Frontend Team  
**Data:** 2026-07-09  
**Prioridade:** 🔥 Alta

---

## 🎯 O QUE IMPLEMENTAR

Nova funcionalidade: **Seleção Manual de Contexto**

Usuário poderá escolher exatamente quais conversas anteriores usar como contexto ao fazer uma pergunta.

---

## 🔌 API PRONTA (Backend 100%)

### 1. Novo Endpoint: Listar Conversas
```http
GET /chat/history/{subject}
→ Retorna lista de conversas disponíveis com ID, pergunta, preview, data, tamanho
```

### 2. Endpoint Atualizado: Enviar Pergunta
```http
POST /chat
{
  "subject": "java",
  "question": "Como usar?",
  "selectedConversationIds": [23, 45]  ← NOVO (opcional)
}
→ Se IDs fornecidos: usa seleção manual
→ Se IDs ausentes: usa busca automática (como antes)
```

**Retrocompatível:** Tudo que funciona hoje continua funcionando!

---

## 🎨 UI REQUERIDA

### 1. Toggle de Modo (2 botões)
```
[🤖 Automático] [👤 Manual]
```

### 2. Lista de Conversas (renderiza se modo = manual)
- Carregar via `GET /chat/history/{subject}`
- Mostrar com checkboxes
- Exibir: pergunta, preview, data, tamanho
- Permitir seleção múltipla

### 3. Enviar com Contexto
- Se modo manual + conversas selecionadas → enviar `selectedConversationIds`
- Se modo automático → enviar como antes (sem o campo)

---

## 💻 CÓDIGO EXEMPLO

```javascript
// 1. Carregar conversas
const { conversations } = await fetch(`/chat/history/${subject}`).then(r => r.json());

// 2. Usuário seleciona IDs [23, 45]
const selectedIds = [23, 45];

// 3. Enviar pergunta
await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: 'java',
    question: 'Como combinar?',
    selectedConversationIds: selectedIds  // ← Adicionar isso
  })
});
```

---

## 📋 CHECKLIST

**MVP (3-5h):**
- [ ] Toggle Auto/Manual
- [ ] Chamar GET /chat/history quando modo = manual
- [ ] Lista com checkboxes
- [ ] Enviar selectedConversationIds no POST /chat
- [ ] Testar fluxo completo

**Nice-to-have:**
- [ ] Contador de caracteres
- [ ] Busca na lista
- [ ] Loading states

---

## 📚 DOCUMENTAÇÃO DISPONÍVEL

1. **RESUMO_API_PARA_FRONTEND.md** - Leia primeiro (5 min)
2. **API_SELECAO_MANUAL_FRONTEND.md** - Documentação completa (15 min)
3. **EXEMPLOS_REQUESTS_POSTMAN.md** - Testar endpoints (10 min)
4. **DIAGRAMAS_FRONTEND.md** - Wireframes e componentes
5. **INDICE_DOCUMENTACAO_FRONTEND.md** - Navegação entre docs

**Todos os arquivos estão no repositório raiz.**

---

## 🧪 COMO TESTAR O BACKEND

```powershell
# Verificar se endpoint /history funciona
Invoke-RestMethod -Uri "http://localhost:8080/chat/history/java"

# Testar seleção manual
.\test-selecao-manual-contexto.ps1
```

---

## ⏰ ESTIMATIVA

- **Tempo:** 3-5 horas
- **Complexidade:** Média
- **Impacto:** Alto (feature muito solicitada)

---

## 💡 DÚVIDAS?

Consulte as documentações acima ou pergunte ao backend team.

**Backend status:** ✅ 100% Pronto e Testado  
**Aguardando:** Implementação Frontend

---

## 🚀 PRÓXIMOS PASSOS

1. ✅ Ler `RESUMO_API_PARA_FRONTEND.md`
2. ✅ Testar endpoints com Postman
3. ✅ Implementar UI seguindo specs
4. ✅ Integrar com API
5. ✅ Testar E2E

---

**Let's ship it! 🚀**

