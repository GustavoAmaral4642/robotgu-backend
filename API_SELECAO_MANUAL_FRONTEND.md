# 📋 API - Seleção Manual de Contexto (Para Frontend)

**Data:** 2026-07-09  
**Versão da API:** 2.0  
**Status:** ✅ Implementado e Testado

---

## 🎯 RESUMO DAS MUDANÇAS

Foi implementada a funcionalidade de **seleção manual de contexto**, permitindo que o usuário escolha quais conversas anteriores usar como contexto ao fazer uma nova pergunta.

### O que mudou:
1. ✅ **Novo endpoint:** `GET /chat/history/{subject}` - Lista conversas disponíveis
2. ✅ **Endpoint atualizado:** `POST /chat` - Aceita seleção manual (campo opcional)
3. ✅ **100% Retrocompatível** - Funcionalidade antiga continua funcionando normalmente

---

## 🔌 ENDPOINTS

### 1. GET /chat/history/{subject} ⭐ NOVO

**Descrição:** Retorna lista de conversas anteriores de um assunto para seleção manual.

**URL:** `GET http://localhost:8080/chat/history/{subject}`

**Path Parameter:**
- `subject` (string, required) - Assunto/tópico das conversas (ex: "java", "python", "react")

**Response 200 OK:**
```json
{
  "subject": "java",
  "total": 15,
  "conversations": [
    {
      "id": 23,
      "question": "O que é Singleton Pattern?",
      "answerPreview": "Singleton é um design pattern que garante uma só instância...",
      "createdAt": "2026-01-15T10:30:00",
      "characterCount": 450
    },
    {
      "id": 45,
      "question": "Como usar Builder Pattern?",
      "answerPreview": "Builder Pattern permite construir objetos complexos...",
      "createdAt": "2026-01-14T15:20:00",
      "characterCount": 532
    },
    {
      "id": 67,
      "question": "Diferença entre Abstract Factory e Factory Method?",
      "answerPreview": "Abstract Factory cria famílias de objetos relacionados...",
      "createdAt": "2026-01-13T09:45:00",
      "characterCount": 678
    }
  ]
}
```

**Campos do objeto `conversation`:**
| Campo | Tipo | Descrição |
|-------|------|-----------|
| `id` | Long | ID único da conversa (usar para seleção) |
| `question` | String | Pergunta original feita pelo usuário |
| `answerPreview` | String | Preview da resposta (primeiros 100 caracteres) |
| `createdAt` | DateTime | Data/hora da conversa (ISO 8601) |
| `characterCount` | Integer | Tamanho total da conversa (pergunta + resposta) |

**Ordenação:** Conversas mais recentes primeiro (decrescente por `createdAt`)

**Exemplo de Chamada (JavaScript/Fetch):**
```javascript
async function loadConversations(subject) {
  const response = await fetch(`http://localhost:8080/chat/history/${subject}`);
  const data = await response.json();
  return data.conversations;
}
```

**Exemplo de Chamada (Axios):**
```javascript
const { data } = await axios.get(`/chat/history/${subject}`);
const conversations = data.conversations;
```

---

### 2. POST /chat ⭐ ATUALIZADO

**Descrição:** Cria uma nova pergunta. Agora aceita campo opcional `selectedConversationIds` para seleção manual de contexto.

**URL:** `POST http://localhost:8080/chat`

**Request Body:**
```json
{
  "subject": "java",
  "question": "Como combinar Singleton com Builder?",
  "selectedConversationIds": [23, 45, 67]  // ⭐ CAMPO NOVO (opcional)
}
```

**Campos do Request:**
| Campo | Tipo | Obrigatório | Descrição |
|-------|------|-------------|-----------|
| `subject` | String | ✅ Sim | Assunto/tópico da pergunta |
| `question` | String | ✅ Sim | Pergunta do usuário |
| `keywords` | String | ❌ Não | Keywords para busca de contexto (modo busca inteligente) |
| `selectedConversationIds` | Array<Long> | ❌ Não | IDs das conversas selecionadas (modo manual) ⭐ NOVO |

**Response 200 OK:**
```json
{
  "id": 124,
  "subject": "java",
  "question": "Como combinar Singleton com Builder?",
  "answer": "Você pode usar Builder dentro do Singleton...",
  "createdAt": "2026-07-09T14:30:00",
  "contextUsed": [
    {
      "id": 23,
      "question": "O que é Singleton Pattern?",
      "relevance": "manual"
    },
    {
      "id": 45,
      "question": "Como usar Builder Pattern?",
      "relevance": "manual"
    },
    {
      "id": 67,
      "question": "Diferença entre Abstract Factory e Factory Method?",
      "relevance": "manual"
    }
  ]
}
```

---

## 🔄 MODOS DE CONTEXTO

O backend agora suporta **4 modos de contexto**, na seguinte ordem de prioridade:

### Ordem de Prioridade:
```
1. Contexto Global (se useGlobalContext=true)
   ↓
2. Seleção Manual (se selectedConversationIds fornecido) ⭐ NOVO
   ↓
3. Busca por Keywords (se keywords fornecido)
   ↓
4. Busca Automática (últimas 5 conversas do subject)
```

### Modo 1: Seleção Manual ⭐ NOVO
```json
{
  "subject": "java",
  "question": "Como usar?",
  "selectedConversationIds": [23, 45, 67]
}
```
✅ Usa exatamente as conversas selecionadas  
✅ Controle total do usuário  
✅ Ignora busca automática

### Modo 2: Busca por Keywords (existente)
```json
{
  "subject": "java",
  "question": "Como usar?",
  "keywords": "singleton builder pattern"
}
```
✅ Busca inteligente por keywords  
✅ Ignora seleção manual

### Modo 3: Busca Automática (padrão, existente)
```json
{
  "subject": "java",
  "question": "Como usar?"
}
```
✅ Pega últimas 5 conversas do subject  
✅ Comportamento padrão (retrocompatível)

---

## 💡 FLUXO DE USO RECOMENDADO (Frontend)

### Cenário 1: Modo Manual (Nova Funcionalidade)

```javascript
// 1. Usuário seleciona o subject e clica em "Seleção Manual"
const subject = "java";

// 2. Carregar conversas disponíveis
const response = await fetch(`/chat/history/${subject}`);
const { conversations } = await response.json();

// 3. Exibir lista com checkboxes para o usuário selecionar
// (UI: mostrar question, answerPreview, characterCount)

// 4. Usuário seleciona conversas (ex: IDs 23, 45, 67)
const selectedIds = [23, 45, 67];

// 5. Enviar pergunta com seleção manual
const chatResponse = await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: subject,
    question: "Como combinar esses patterns?",
    selectedConversationIds: selectedIds
  })
});

const result = await chatResponse.json();
console.log(result.answer);
```

### Cenário 2: Modo Automático (Comportamento Existente)

```javascript
// Usuário apenas digita e envia (sem seleção)
const chatResponse = await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: "java",
    question: "Como usar polimorfismo?"
    // Sem selectedConversationIds = busca automática
  })
});
```

---

## 🎨 COMPONENTES SUGERIDOS (React)

### 1. Componente de Seleção de Modo
```jsx
function ContextModeSelector({ mode, onModeChange }) {
  return (
    <div className="context-mode-selector">
      <button 
        className={mode === 'auto' ? 'active' : ''}
        onClick={() => onModeChange('auto')}
      >
        🤖 Automático
      </button>
      <button 
        className={mode === 'manual' ? 'active' : ''}
        onClick={() => onModeChange('manual')}
      >
        👤 Seleção Manual
      </button>
    </div>
  );
}
```

### 2. Componente de Lista de Conversas
```jsx
function ConversationList({ conversations, selectedIds, onToggle }) {
  return (
    <div className="conversation-list">
      <h3>Selecione as conversas para usar como contexto:</h3>
      {conversations.map(conv => (
        <div key={conv.id} className="conversation-item">
          <input 
            type="checkbox"
            checked={selectedIds.includes(conv.id)}
            onChange={() => onToggle(conv.id)}
          />
          <div className="conversation-content">
            <h4>{conv.question}</h4>
            <p className="preview">{conv.answerPreview}</p>
            <small>
              {new Date(conv.createdAt).toLocaleString()} 
              | {conv.characterCount} caracteres
            </small>
          </div>
        </div>
      ))}
    </div>
  );
}
```

### 3. Hook de Gerenciamento de Estado
```javascript
function useManualContext(initialSubject) {
  const [mode, setMode] = useState('auto'); // 'auto' ou 'manual'
  const [conversations, setConversations] = useState([]);
  const [selectedIds, setSelectedIds] = useState([]);
  const [loading, setLoading] = useState(false);

  // Carregar conversas quando entrar em modo manual
  useEffect(() => {
    if (mode === 'manual' && initialSubject) {
      loadConversations(initialSubject);
    }
  }, [mode, initialSubject]);

  async function loadConversations(subject) {
    setLoading(true);
    try {
      const response = await fetch(`/chat/history/${subject}`);
      const data = await response.json();
      setConversations(data.conversations);
    } catch (error) {
      console.error('Erro ao carregar conversas:', error);
    } finally {
      setLoading(false);
    }
  }

  function toggleConversation(id) {
    setSelectedIds(prev => 
      prev.includes(id) 
        ? prev.filter(i => i !== id)
        : [...prev, id]
    );
  }

  function buildChatRequest(subject, question) {
    const baseRequest = { subject, question };
    
    if (mode === 'manual' && selectedIds.length > 0) {
      return { ...baseRequest, selectedConversationIds: selectedIds };
    }
    
    return baseRequest;
  }

  return {
    mode,
    setMode,
    conversations,
    selectedIds,
    toggleConversation,
    buildChatRequest,
    loading
  };
}
```

---

## ⚠️ VALIDAÇÕES E EDGE CASES

### 1. **IDs Inválidos**
```javascript
// Se enviar IDs que não existem:
selectedConversationIds: [999, 888, 777]

// Backend retorna apenas os que encontrou (pode ser 0)
// Não gera erro, apenas usa o que encontrar
```

### 2. **Array Vazio**
```javascript
// Se enviar array vazio:
selectedConversationIds: []

// Backend ignora e faz busca automática normal
```

### 3. **IDs de Subjects Diferentes**
```javascript
// Backend não valida se os IDs são do mesmo subject
// Mas é recomendado que o frontend só mostre conversas do subject atual
```

### 4. **Limite de Contexto**
```javascript
// Backend tem limite de caracteres (ex: 2000)
// Se selecionar muitas conversas, backend pode:
// - Truncar contexto
// - Usar ordem de prioridade (mais recentes primeiro)
// 
// RECOMENDAÇÃO: Mostrar contador no frontend
const totalChars = selectedConversations.reduce(
  (sum, conv) => sum + conv.characterCount, 
  0
);

if (totalChars > 2000) {
  alert('Atenção: Contexto muito grande, pode ser truncado');
}
```

---

## 📊 EXEMPLOS PRÁTICOS

### Exemplo 1: Seleção Manual Completo
```javascript
// Step 1: Carregar histórico
const historyResponse = await fetch('/chat/history/java');
const { conversations } = await historyResponse.json();

console.log(`Encontradas ${conversations.length} conversas`);

// Step 2: Usuário seleciona 3 conversas
const selectedIds = [23, 45, 67];

// Step 3: Enviar pergunta
const chatResponse = await fetch('/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: 'java',
    question: 'Como combinar esses 3 patterns em um exemplo prático?',
    selectedConversationIds: selectedIds
  })
});

const result = await chatResponse.json();
console.log('Resposta:', result.answer);
console.log('Contexto usado:', result.contextUsed);
```

### Exemplo 2: Toggle Entre Modos
```javascript
function ChatInterface() {
  const [mode, setMode] = useState('auto');
  const [subject] = useState('java');
  const [question, setQuestion] = useState('');
  const { conversations, selectedIds, toggleConversation } = 
    useManualContext(subject);

  async function handleSubmit() {
    const requestBody = {
      subject,
      question
    };

    // Adiciona seleção manual apenas se modo = manual
    if (mode === 'manual' && selectedIds.length > 0) {
      requestBody.selectedConversationIds = selectedIds;
    }

    const response = await fetch('/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(requestBody)
    });

    const result = await response.json();
    // ... mostrar resultado
  }

  return (
    <div>
      <ContextModeSelector mode={mode} onModeChange={setMode} />
      
      {mode === 'manual' && (
        <ConversationList 
          conversations={conversations}
          selectedIds={selectedIds}
          onToggle={toggleConversation}
        />
      )}

      <textarea 
        value={question} 
        onChange={(e) => setQuestion(e.target.value)}
        placeholder="Digite sua pergunta..."
      />
      
      <button onClick={handleSubmit}>Enviar</button>
    </div>
  );
}
```

---

## 🐛 TROUBLESHOOTING

### Problema: "Endpoint /chat/history retorna 404"
**Solução:** Verificar se o backend está atualizado. Endpoint foi adicionado recentemente.

### Problema: "Campo selectedConversationIds não funciona"
**Solução:** Verificar:
1. Backend está na versão 2.0
2. Campo está sendo enviado como array de números: `[1, 2, 3]`
3. Content-Type está como `application/json`

### Problema: "Conversas retornadas estão vazias"
**Solução:** 
1. Criar algumas conversas primeiro usando POST /chat
2. Verificar se o subject está correto (case-sensitive)

### Problema: "Contexto não está sendo usado"
**Solução:** Verificar nos logs do backend:
```
👤 Seleção manual de contexto: X IDs fornecidos → Y memórias encontradas
```
Se aparecer emoji 👤, a seleção manual está funcionando.

---

## 📝 CHECKLIST DE IMPLEMENTAÇÃO

### 🎯 Tarefas Frontend:

#### Básico (MVP):
- [ ] Criar botão/toggle "Modo Manual" vs "Modo Automático"
- [ ] Implementar chamada GET /chat/history/{subject}
- [ ] Exibir lista de conversas disponíveis
- [ ] Permitir seleção múltipla (checkboxes)
- [ ] Enviar `selectedConversationIds` no POST /chat
- [ ] Testar fluxo completo

#### Melhorias (Opcional):
- [ ] Mostrar contador de caracteres total
- [ ] Alerta se exceder limite de contexto
- [ ] Busca/filtro na lista de conversas
- [ ] Preview expandido ao clicar
- [ ] Persistir seleção no localStorage
- [ ] Animações de loading
- [ ] Paginação (se muitas conversas)
- [ ] Ordenação customizada (data, relevância, tamanho)

---

## 📚 REFERÊNCIAS

- **Implementação Backend:** `IMPLEMENTACAO_SELECAO_MANUAL.md`
- **Script de Teste:** `test-selecao-manual-contexto.ps1`
- **Endpoint Base:** `http://localhost:8080`

---

## 🎉 CONCLUSÃO

A API está **100% pronta e testada**. O contrato está estável e retrocompatível.

**Próximos passos:**
1. ✅ Implementar UI de seleção de modo
2. ✅ Implementar lista de conversas
3. ✅ Integrar com POST /chat
4. ✅ Testar fluxo completo

**Tempo estimado de implementação frontend:** 3-5 horas

---

**Dúvidas?** Consulte os exemplos práticos acima ou teste diretamente com cURL/Postman.

**Status:** 🟢 API Estável e Documentada  
**Versão:** 2.0  
**Data:** 2026-07-09

