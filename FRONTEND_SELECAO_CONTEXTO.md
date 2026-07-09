# 🎯 Nova Funcionalidade: Seleção Manual de Contexto

## 📋 RESUMO EXECUTIVO

Adicionar opção para o **usuário escolher manualmente** quais conversas antigas usar como contexto ao fazer uma nova pergunta.

**Benefícios:**
- ✅ Controle total sobre qual contexto enviar
- ✅ Combinar conversas distantes no tempo
- ✅ Evitar contexto irrelevante
- ✅ Usuário decide o tamanho do contexto (gerencia tokens)

---

## 🎨 UX/UI PROPOSTA

### Modo de operação

```
┌──────────────────────────────────────────────┐
│  Assunto: [Java          ▼]                 │
├──────────────────────────────────────────────┤
│                                              │
│  Modo de contexto:                           │
│  ○ Automático (sistema escolhe)             │
│  ● Manual (eu escolho)          ← NOVO!     │
│                                              │
│  [Quando manual está selecionado:]          │
│  ┌────────────────────────────────────────┐ │
│  │ 🔍 Buscar conversas...                 │ │
│  └────────────────────────────────────────┘ │
│                                              │
│  Conversas disponíveis:                     │
│  ┌────────────────────────────────────────┐ │
│  │ ☑️ #23 - Singleton Pattern              │ │
│  │   "Singleton garante uma só instância..."│
│  │   15/01/2026 • 450 caracteres           │ │
│  │                                         │ │
│  │ ☐ #45 - Factory Pattern                │ │
│  │   "Factory encapsula criação..."        │ │
│  │   20/02/2026 • 380 caracteres           │ │
│  │                                         │ │
│  │ ☑️ #67 - Builder Pattern                │ │
│  │   "Builder constrói objetos complexos..."│
│  │   05/03/2026 • 520 caracteres           │ │
│  └────────────────────────────────────────┘ │
│                                              │
│  📊 2 conversas selecionadas                │
│  📏 970 caracteres (✅ dentro do limite)    │
│                                              │
│  Sua pergunta:                               │
│  ┌────────────────────────────────────────┐ │
│  │ Como combinar Singleton com Builder?   │ │
│  └────────────────────────────────────────┘ │
│                                              │
│              [Enviar Pergunta]               │
└──────────────────────────────────────────────┘
```

---

## 🔌 MUDANÇAS NA API

### 1. **Novo Endpoint: Listar Conversas** (GET)

```http
GET /chat/history/{subject}

Response 200 OK:
{
  "subject": "java",
  "total": 100,
  "conversations": [
    {
      "id": 23,
      "question": "O que é Singleton Pattern?",
      "answerPreview": "Singleton garante uma só instância...",
      "createdAt": "2026-01-15T10:30:00",
      "characterCount": 450
    },
    {
      "id": 45,
      "question": "Como usar Factory Pattern?",
      "answerPreview": "Factory encapsula a criação...",
      "createdAt": "2026-02-20T14:20:00",
      "characterCount": 380
    }
  ]
}
```

**Uso:**
- Chamado quando usuário seleciona "Modo Manual"
- Exibe lista de conversas disponíveis
- Permite checkbox de seleção

---

### 2. **Endpoint Existente: Enviar Pergunta** (POST) - ATUALIZADO

```http
POST /chat

Request (ATUALIZADO):
{
  "subject": "java",
  "question": "Como combinar Singleton com Builder?",
  "selectedConversationIds": [23, 67]  ← NOVO CAMPO OPCIONAL!
}

Response 200 OK:
{
  "answer": "Para combinar Singleton com Builder...",
  "contextUsed": {
    "mode": "manual",
    "conversationsUsed": 2,
    "totalCharacters": 970
  }
}
```

**Comportamento:**
- Se `selectedConversationIds` estiver presente e não-vazio → usa essas conversas
- Se `selectedConversationIds` estiver ausente ou vazio → busca automática (comportamento atual)

---

## 💻 IMPLEMENTAÇÃO FRONTEND

### React (Exemplo Completo)

```jsx
import { useState, useEffect } from 'react';

function ChatWithContextSelector() {
  const [subject, setSubject] = useState('java');
  const [question, setQuestion] = useState('');
  const [contextMode, setContextMode] = useState('auto'); // 'auto' ou 'manual'
  
  // Estado para seleção manual
  const [availableConversations, setAvailableConversations] = useState([]);
  const [selectedIds, setSelectedIds] = useState([]);
  const [searchTerm, setSearchTerm] = useState('');

  // Buscar conversas quando modo manual é ativado
  useEffect(() => {
    if (contextMode === 'manual' && subject) {
      fetch(`/chat/history/${subject}`)
        .then(res => res.json())
        .then(data => setAvailableConversations(data.conversations));
    }
  }, [contextMode, subject]);

  // Calcular estatísticas
  const selectedConversations = availableConversations.filter(c => 
    selectedIds.includes(c.id)
  );
  const totalChars = selectedConversations.reduce((sum, c) => 
    sum + c.characterCount, 0
  );
  const isOverLimit = totalChars > 2500;

  // Filtrar conversas pela busca
  const filteredConversations = availableConversations.filter(c =>
    c.question.toLowerCase().includes(searchTerm.toLowerCase())
  );

  // Toggle seleção
  const toggleSelection = (id) => {
    setSelectedIds(prev => 
      prev.includes(id) 
        ? prev.filter(i => i !== id)
        : [...prev, id]
    );
  };

  // Enviar pergunta
  const handleSubmit = async () => {
    const body = {
      subject,
      question,
      ...(contextMode === 'manual' && selectedIds.length > 0 && {
        selectedConversationIds: selectedIds
      })
    };

    const response = await fetch('/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body)
    });

    const data = await response.json();
    console.log('Resposta:', data.answer);
  };

  return (
    <div className="chat-container">
      {/* Seleção de assunto */}
      <select value={subject} onChange={e => setSubject(e.target.value)}>
        <option value="java">Java</option>
        <option value="python">Python</option>
        <option value="javascript">JavaScript</option>
      </select>

      {/* Modo de contexto */}
      <div className="context-mode">
        <label>
          <input
            type="radio"
            value="auto"
            checked={contextMode === 'auto'}
            onChange={e => setContextMode(e.target.value)}
          />
          Automático (sistema escolhe)
        </label>
        <label>
          <input
            type="radio"
            value="manual"
            checked={contextMode === 'manual'}
            onChange={e => setContextMode(e.target.value)}
          />
          Manual (eu escolho)
        </label>
      </div>

      {/* Seletor de conversas (só aparece no modo manual) */}
      {contextMode === 'manual' && (
        <div className="context-selector">
          <input
            type="search"
            placeholder="🔍 Buscar conversas..."
            value={searchTerm}
            onChange={e => setSearchTerm(e.target.value)}
          />

          <div className="conversation-list">
            {filteredConversations.map(conv => (
              <label key={conv.id} className="conversation-item">
                <input
                  type="checkbox"
                  checked={selectedIds.includes(conv.id)}
                  onChange={() => toggleSelection(conv.id)}
                />
                <div className="conversation-details">
                  <strong>#{conv.id} - {conv.question}</strong>
                  <p className="preview">{conv.answerPreview}</p>
                  <small>
                    {new Date(conv.createdAt).toLocaleDateString()} • 
                    {conv.characterCount} caracteres
                  </small>
                </div>
              </label>
            ))}
          </div>

          {/* Estatísticas */}
          <div className={`stats ${isOverLimit ? 'warning' : 'ok'}`}>
            📊 {selectedIds.length} conversas selecionadas
            <br />
            📏 {totalChars} caracteres 
            {isOverLimit && ' ⚠️ Muito grande! Máx recomendado: 2500'}
          </div>
        </div>
      )}

      {/* Campo de pergunta */}
      <textarea
        placeholder="Sua pergunta..."
        value={question}
        onChange={e => setQuestion(e.target.value)}
      />

      {/* Botão enviar */}
      <button onClick={handleSubmit}>
        Enviar Pergunta
      </button>
    </div>
  );
}

export default ChatWithContextSelector;
```

---

### CSS Sugerido

```css
.context-selector {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 16px;
  margin: 16px 0;
  background: #f9f9f9;
}

.context-selector input[type="search"] {
  width: 100%;
  padding: 8px;
  margin-bottom: 12px;
  border: 1px solid #ccc;
  border-radius: 4px;
}

.conversation-list {
  max-height: 300px;
  overflow-y: auto;
  border: 1px solid #ddd;
  border-radius: 4px;
  background: white;
}

.conversation-item {
  display: flex;
  gap: 12px;
  padding: 12px;
  border-bottom: 1px solid #eee;
  cursor: pointer;
  transition: background 0.2s;
}

.conversation-item:hover {
  background: #f5f5f5;
}

.conversation-item input[type="checkbox"] {
  flex-shrink: 0;
  margin-top: 4px;
}

.conversation-details strong {
  display: block;
  color: #333;
  margin-bottom: 4px;
}

.conversation-details .preview {
  color: #666;
  font-size: 0.9em;
  margin: 4px 0;
}

.conversation-details small {
  color: #999;
  font-size: 0.85em;
}

.stats {
  margin-top: 12px;
  padding: 12px;
  border-radius: 4px;
  font-size: 0.9em;
}

.stats.ok {
  background: #e8f5e9;
  color: #2e7d32;
}

.stats.warning {
  background: #fff3e0;
  color: #e65100;
  border: 1px solid #ffb74d;
}
```

---

## 📱 RESPONSIVIDADE (Mobile)

Para telas pequenas, considerar:

```jsx
// Mobile: modo lista simplificado
{isMobile ? (
  <select 
    multiple 
    onChange={handleMultiSelect}
    className="mobile-selector"
  >
    {conversations.map(c => (
      <option key={c.id} value={c.id}>
        #{c.id} - {c.question}
      </option>
    ))}
  </select>
) : (
  // Desktop: checkboxes com preview
  <ConversationList />
)}
```

---

## 🎯 FLUXO COMPLETO

```
1. Usuário seleciona "Modo Manual"
   ↓
2. Frontend chama GET /chat/history/{subject}
   ↓
3. Backend retorna lista de conversas
   ↓
4. Frontend exibe lista com checkboxes
   ↓
5. Usuário seleciona conversas relevantes
   ↓
6. Usuário digita pergunta
   ↓
7. Frontend envia POST /chat com selectedConversationIds
   ↓
8. Backend busca APENAS as conversas selecionadas
   ↓
9. Backend monta contexto com conversas escolhidas
   ↓
10. Backend envia para IA
    ↓
11. IA responde considerando o contexto escolhido
    ↓
12. Frontend exibe resposta
```

---

## ⚠️ VALIDAÇÕES IMPORTANTES

### Frontend deve validar:

```javascript
// 1. Limite de caracteres
if (totalChars > 2500) {
  showWarning('Contexto muito grande! Remova algumas conversas.');
}

// 2. Limite de conversas (recomendado: máx 10)
if (selectedIds.length > 10) {
  showWarning('Muitas conversas selecionadas! Máximo recomendado: 10');
}

// 3. Modo manual sem seleção
if (contextMode === 'manual' && selectedIds.length === 0) {
  // Avisar ou permitir (sem contexto)
  showInfo('Nenhuma conversa selecionada. Enviando sem contexto.');
}
```

---

## 🚀 FEATURES OPCIONAIS (FASE 2)

### 1. Sugestões Automáticas
```jsx
// Quando usuário digita pergunta, sugerir conversas relevantes
const suggestConversations = (question) => {
  // Busca keywords na pergunta
  const keywords = extractKeywords(question);
  
  // Destaca conversas que contém as keywords
  return conversations.filter(c => 
    keywords.some(kw => 
      c.question.includes(kw) || c.answerPreview.includes(kw)
    )
  );
};

// UI
{suggestions.length > 0 && (
  <div className="suggestions">
    💡 Conversas sugeridas: 
    <button onClick={() => setSelectedIds(suggestions.map(s => s.id))}>
      Adicionar todas ({suggestions.length})
    </button>
  </div>
)}
```

### 2. Filtros Avançados
```jsx
// Filtrar por data
<select onChange={e => setDateFilter(e.target.value)}>
  <option value="all">Todas as datas</option>
  <option value="week">Última semana</option>
  <option value="month">Último mês</option>
  <option value="year">Último ano</option>
</select>

// Ordenação
<select onChange={e => setSortBy(e.target.value)}>
  <option value="date">Mais recentes</option>
  <option value="date-asc">Mais antigas</option>
  <option value="chars">Maior conteúdo</option>
</select>
```

### 3. Salvar Seleções Favoritas
```jsx
// Salvar combo de conversas para reutilizar
const savePreset = () => {
  const preset = {
    name: "Design Patterns - Core",
    conversationIds: selectedIds
  };
  
  localStorage.setItem('preset_1', JSON.stringify(preset));
};

// Carregar preset
const loadPreset = (presetId) => {
  const preset = JSON.parse(localStorage.getItem(presetId));
  setSelectedIds(preset.conversationIds);
};
```

---

## 📊 RESUMO DE MUDANÇAS

### Backend (necessário implementar):
- ✅ `GET /chat/history/{subject}` - Retorna lista de conversas
- ✅ `POST /chat` - Aceitar campo opcional `selectedConversationIds`

### Frontend (necessário implementar):
- ✅ Radio button: Modo Automático vs Manual
- ✅ Lista de conversas com checkboxes (quando manual)
- ✅ Busca/filtro de conversas
- ✅ Contador de caracteres
- ✅ Validação de limite
- ✅ Preview das conversas
- ✅ Enviar IDs selecionados no request

### Compatibilidade:
- ✅ 100% retrocompatível (campo novo é opcional)
- ✅ Comportamento atual continua funcionando (modo automático)

---

## 📋 CHECKLIST DE IMPLEMENTAÇÃO

### Backend:
- [ ] Criar endpoint GET /chat/history/{subject}
- [ ] Adicionar campo selectedConversationIds em ChatRequest
- [ ] Lógica: se campo presente, buscar por IDs, senão usar busca automática
- [ ] Retornar metadados do contexto usado (quantas conversas, chars)
- [ ] Testar com Postman/curl

### Frontend:
- [ ] Componente de seleção de modo (auto/manual)
- [ ] Componente de lista de conversas
- [ ] Checkboxes de seleção
- [ ] Campo de busca/filtro
- [ ] Contador de caracteres e avisos
- [ ] Integrar com endpoint de envio
- [ ] Testar fluxo completo
- [ ] Responsividade mobile

### Opcional (Fase 2):
- [ ] Sugestões automáticas
- [ ] Filtros avançados (data, ordenação)
- [ ] Salvar presets de seleção
- [ ] Paginação (se muitas conversas)

---

## ⏱️ ESTIMATIVA DE TEMPO

| Tarefa | Tempo |
|--------|-------|
| Backend - Endpoint /history | 30 min |
| Backend - Campo opcional IDs | 30 min |
| Backend - Testes | 30 min |
| Frontend - UI básica | 2h |
| Frontend - Lógica de seleção | 1h |
| Frontend - Validações | 30 min |
| Testes integrados | 30 min |
| **TOTAL** | **~5 horas** |

---

## 🎯 PRIORIDADE

**ALTA** ⭐⭐⭐⭐⭐

**Motivos:**
- Resolve problema real (contexto limitado)
- Simples de implementar (5h)
- Custo zero
- Melhora UX significativamente
- Não quebra nada existente

---

## 📞 DÚVIDAS COMUNS

**P: E se usuário não selecionar nada no modo manual?**  
R: Enviar sem contexto (só a pergunta) ou mostrar aviso. Decisão de UX.

**P: Limite máximo de seleções?**  
R: Recomendado: 10 conversas ou 2500 caracteres. Backend pode validar.

**P: Mobile funciona bem?**  
R: Sim, mas considerar UI simplificada (select múltiplo ao invés de checkboxes).

**P: Precisa paginação?**  
R: Se tiver >50 conversas, sim. Adicionar limit/offset no endpoint.

**P: Como ordenar conversas?**  
R: Padrão: mais recentes primeiro. Opcional: permitir ordenar por relevância.

---

**Pronto para implementar!** 🚀

Qualquer dúvida, consulte este documento ou entre em contato.

