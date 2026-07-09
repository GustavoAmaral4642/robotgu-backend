# 📚 ÍNDICE: Documentação para Frontend - Seleção Manual de Contexto

**Última atualização:** 2026-07-09  
**Status:** ✅ Documentação Completa

---

## 🎯 COMEÇO RÁPIDO

**Novo no projeto?** Siga esta ordem:

1. 📄 **[RESUMO_API_PARA_FRONTEND.md](RESUMO_API_PARA_FRONTEND.md)** ⭐ **LEIA PRIMEIRO!**
   - Resumo executivo (5 minutos de leitura)
   - O que foi implementado
   - O que precisa ser feito
   - Checklist rápido

2. 📮 **[EXEMPLOS_REQUESTS_POSTMAN.md](EXEMPLOS_REQUESTS_POSTMAN.md)**
   - Exemplos práticos de requests HTTP
   - Collection do Postman (copiar/colar)
   - Como testar cada endpoint
   - Edge cases documentados

3. 📖 **[API_SELECAO_MANUAL_FRONTEND.md](API_SELECAO_MANUAL_FRONTEND.md)**
   - Documentação completa da API
   - Código React pronto (hooks, componentes)
   - Fluxo de integração detalhado
   - Troubleshooting

---

## 📁 DOCUMENTOS DISPONÍVEIS

### 🚀 Para Implementação Frontend

| Documento | Descrição | Tempo de Leitura | Prioridade |
|-----------|-----------|------------------|------------|
| **RESUMO_API_PARA_FRONTEND.md** | Resumo executivo e quick start | 5 min | ⭐⭐⭐ |
| **API_SELECAO_MANUAL_FRONTEND.md** | Documentação completa da API | 15 min | ⭐⭐⭐ |
| **EXEMPLOS_REQUESTS_POSTMAN.md** | Exemplos práticos de HTTP requests | 10 min | ⭐⭐ |

### 🔧 Para Referência Backend

| Documento | Descrição | Quando Consultar |
|-----------|-----------|------------------|
| **IMPLEMENTACAO_SELECAO_MANUAL.md** | Implementação completa do backend | Se precisar entender a lógica interna |
| **test-selecao-manual-contexto.ps1** | Script de testes automatizados | Para validar backend funcionando |

---

## 📊 FLUXO VISUAL

```
┌─────────────────────────────────────────────────────────────┐
│                    USUÁRIO FRONTEND                          │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │ Seleciona Subject     │
         │ (ex: "java")          │
         └───────────┬───────────┘
                     │
        ┌────────────▼────────────┐
        │ Quer seleção manual?    │
        └─────┬──────────┬────────┘
              │          │
         NÃO  │          │  SIM
              │          │
              ▼          ▼
    ┌──────────────┐  ┌──────────────────────────┐
    │ Modo AUTO    │  │ Modo MANUAL              │
    │              │  │                          │
    │ Digita       │  │ 1. GET /chat/history/java│
    │ pergunta     │  │    (carregar conversas)  │
    │              │  │                          │
    │ POST /chat   │  │ 2. Mostrar lista com ☑  │
    │ {subject,    │  │    (checkboxes)          │
    │  question}   │  │                          │
    │              │  │ 3. Usuário seleciona     │
    │              │  │    IDs [23, 45, 67]      │
    │              │  │                          │
    │              │  │ 4. POST /chat            │
    │              │  │    {subject, question,   │
    │              │  │     selectedIds: [23,45]}│
    └──────┬───────┘  └───────────┬──────────────┘
           │                      │
           └──────────┬───────────┘
                      │
                      ▼
           ┌──────────────────┐
           │ BACKEND PROCESSA │
           └──────────┬───────┘
                      │
                      ▼
           ┌──────────────────┐
           │ Retorna Resposta │
           │ + contextUsed    │
           └──────────┬───────┘
                      │
                      ▼
           ┌──────────────────┐
           │ Exibe no Frontend│
           └──────────────────┘
```

---

## 🔌 ENDPOINTS RESUMO

### GET /chat/history/{subject} ⭐ NOVO
- **Função:** Lista conversas disponíveis para seleção
- **Quando usar:** Ao entrar em modo "Seleção Manual"
- **Retorna:** Array de conversas com id, question, preview, data, tamanho

### POST /chat ⭐ ATUALIZADO
- **Função:** Envia pergunta (com ou sem seleção manual)
- **Campo novo:** `selectedConversationIds` (array de Long, opcional)
- **Comportamento:**
  - Se campo presente: Usa seleção manual
  - Se campo ausente: Usa busca automática (retrocompatível)

---

## 💻 CÓDIGO QUICK REFERENCE

### Carregar Conversas
```javascript
const response = await fetch(`/chat/history/${subject}`);
const { conversations } = await response.json();
```

### Enviar com Seleção Manual
```javascript
await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: 'java',
    question: 'Como usar?',
    selectedConversationIds: [23, 45]  // ← Novo campo
  })
});
```

### Enviar sem Seleção (Auto)
```javascript
await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: 'java',
    question: 'Como usar?'
    // Sem selectedConversationIds = busca automática
  })
});
```

---

## ✅ CHECKLIST DE IMPLEMENTAÇÃO

### Fase 1: Básico (MVP - 2-3h)
- [ ] Criar toggle "Automático" vs "Manual"
- [ ] Implementar chamada GET /chat/history/{subject}
- [ ] Exibir lista de conversas
- [ ] Permitir seleção múltipla (checkboxes)
- [ ] Enviar selectedConversationIds no POST /chat
- [ ] Testar fluxo completo

### Fase 2: Melhorias (2-3h)
- [ ] Contador de caracteres total
- [ ] Alerta se exceder limite
- [ ] Busca/filtro na lista
- [ ] Loading states
- [ ] Preview expandido
- [ ] Persistir preferências

---

## 🧪 COMO TESTAR

### 1. Backend está funcionando?
```powershell
# Testar endpoint de histórico
Invoke-RestMethod -Uri "http://localhost:8080/chat/history/java"
```

### 2. Seleção manual funciona?
```powershell
# Criar conversa de teste
$body = @{subject="java"; question="O que é Java?"} | ConvertTo-Json
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"

# Listar conversas
$history = Invoke-RestMethod -Uri "http://localhost:8080/chat/history/java"
$ids = $history.conversations[0..1].id  # Pegar primeiros 2 IDs

# Testar seleção manual
$body = @{
  subject="java"
  question="Como combinar?"
  selectedConversationIds=$ids
} | ConvertTo-Json
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

### 3. Script automatizado
```powershell
# Executar todos os testes
.\test-selecao-manual-contexto.ps1
```

---

## 📖 LEITURA RECOMENDADA POR PERFIL

### 👨‍💻 Desenvolvedor Frontend (vai implementar)
1. **RESUMO_API_PARA_FRONTEND.md** - 5 min
2. **EXEMPLOS_REQUESTS_POSTMAN.md** - 10 min (testar endpoints)
3. **API_SELECAO_MANUAL_FRONTEND.md** - 15 min (copiar código React)
4. Começar implementação

### 🎨 Designer/UX
1. **RESUMO_API_PARA_FRONTEND.md** - Seção "UI SUGERIDA"
2. **API_SELECAO_MANUAL_FRONTEND.md** - Seção "COMPONENTES SUGERIDOS"

### 🧪 QA/Tester
1. **EXEMPLOS_REQUESTS_POSTMAN.md** - Todos os casos de teste
2. Executar: `test-selecao-manual-contexto.ps1`

### 👔 Tech Lead/Arquiteto
1. **IMPLEMENTACAO_SELECAO_MANUAL.md** - Decisões de arquitetura
2. **API_SELECAO_MANUAL_FRONTEND.md** - Contrato completo da API

---

## 🐛 PROBLEMAS COMUNS

### Frontend não consegue chamar /chat/history
**Solução:** Verificar se backend está atualizado e rodando na porta 8080

### Campo selectedConversationIds não funciona
**Solução:** Verificar:
1. Backend versão 2.0 ou superior
2. Enviando como array: `[1, 2, 3]` (não string)
3. Content-Type: application/json

### Lista de conversas vazia
**Solução:** Criar conversas primeiro usando POST /chat

---

## 📞 SUPORTE

### Documentação:
- 💬 API Endpoints: `API_SELECAO_MANUAL_FRONTEND.md`
- 🔧 Backend: `IMPLEMENTACAO_SELECAO_MANUAL.md`
- 📮 Exemplos HTTP: `EXEMPLOS_REQUESTS_POSTMAN.md`

### Ferramentas:
- Script de teste: `test-selecao-manual-contexto.ps1`
- Banco de dados: `memorychat.db`
- Logs: Console do Spring Boot

---

## 🎯 OBJETIVOS

### Backend: ✅ Concluído
- [x] Endpoint GET /chat/history/{subject}
- [x] Campo selectedConversationIds em POST /chat
- [x] Lógica de seleção manual
- [x] Testes implementados
- [x] Documentação completa

### Frontend: 🔄 Em andamento
- [ ] Toggle de modo
- [ ] Lista de conversas
- [ ] Integração completa
- [ ] Testes E2E

---

## 📈 PROGRESSO

```
Backend:  ████████████████████ 100%
Docs:     ████████████████████ 100%
Frontend: ░░░░░░░░░░░░░░░░░░░░   0%
```

**Próximo passo:** Implementar frontend seguindo a documentação acima

---

## 🎉 CONCLUSÃO

Toda a documentação necessária está disponível e organizada. O backend está 100% pronto e testado.

**Para começar:**
1. Leia `RESUMO_API_PARA_FRONTEND.md` (5 min)
2. Teste endpoints com `EXEMPLOS_REQUESTS_POSTMAN.md` (10 min)
3. Implemente seguindo `API_SELECAO_MANUAL_FRONTEND.md` (3-5h)

**Dúvidas?** Consulte os documentos acima ou execute o script de teste.

---

**Status Geral:** 🟢 Backend Pronto | 🟡 Aguardando Frontend  
**Última atualização:** 2026-07-09  
**Próxima revisão:** Após implementação frontend

