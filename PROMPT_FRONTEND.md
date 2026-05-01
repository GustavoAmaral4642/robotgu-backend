# PROMPT PARA INTEGRAÇÃO FRONTEND - API DE PESQUISA DE MEMÓRIAS

Preciso integrar os novos endpoints de pesquisa de memórias no meu frontend.

## 📋 CONTEXTO DO BACKEND

Acabei de implementar uma API REST em Java/Spring Boot que permite fazer perguntas com memória contextual usando IA (Gemini/OpenAI). O sistema salva todas as conversas em SQLite e agora possui endpoints para consultar o histórico.

---

## 🎯 ENDPOINTS DISPONÍVEIS

### Base URL
```
http://localhost:8080
```

### 1. GET /chat/subjects
**Descrição:** Retorna lista de assuntos únicos (ordenados alfabeticamente)

**Request:**
```http
GET /chat/subjects
```

**Response:** `200 OK`
```json
[
  "java",
  "python",
  "spring boot"
]
```

**Tipo:** `string[]`

---

### 2. GET /chat/search?subject={termo}
**Descrição:** Busca memórias por assunto (case-insensitive, substring match)

**Request:**
```http
GET /chat/search?subject=java
```

**Query Parameters:**
- `subject` (string, required): Termo para buscar nos assuntos

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "subject": "java",
    "question": "O que é polimorfismo?",
    "answer": "Polimorfismo em Java é a capacidade de um objeto assumir múltiplas formas...",
    "createdAt": "2026-04-25T23:10:00"
  },
  {
    "id": 2,
    "subject": "java avançado",
    "question": "Como funciona garbage collection?",
    "answer": "O Garbage Collector em Java é responsável por...",
    "createdAt": "2026-04-25T23:15:00"
  }
]
```

**Tipo:** `MemoryResponse[]`

---

### 3. GET /chat/memories
**Descrição:** Lista TODAS as memórias (sem filtro)

**Request:**
```http
GET /chat/memories
```

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "subject": "java",
    "question": "O que é polimorfismo?",
    "answer": "Polimorfismo em Java é...",
    "createdAt": "2026-04-25T23:10:00"
  },
  {
    "id": 2,
    "subject": "python",
    "question": "Como funciona list comprehension?",
    "answer": "List comprehension é uma forma concisa de...",
    "createdAt": "2026-04-25T23:12:00"
  }
]
```

**Tipo:** `MemoryResponse[]`

---

### 4. POST /chat (já existia antes)
**Descrição:** Faz uma pergunta com contexto de memórias anteriores

**Request:**
```http
POST /chat
Content-Type: application/json
```

**Body:**
```json
{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

**Response:** `200 OK`
```json
{
  "answer": "Polimorfismo em Java é a capacidade de um objeto assumir múltiplas formas..."
}
```

---

## 📦 TIPOS/INTERFACES TYPESCRIPT

```typescript
// Response dos endpoints de pesquisa
interface MemoryResponse {
  id: number;
  subject: string;
  question: string;
  answer: string;
  createdAt: string; // ISO-8601 format
}

// Request para POST /chat
interface ChatRequest {
  subject: string;
  question: string;
}

// Response do POST /chat
interface ChatResponse {
  answer: string;
}

// Em caso de erro (status 500)
interface ErrorResponse {
  error: string;
}
```

---

## 🔧 EXEMPLOS DE INTEGRAÇÃO

### Exemplo 1: Buscar assuntos para autocomplete/dropdown
```javascript
async function loadSubjects() {
  try {
    const response = await fetch('http://localhost:8080/chat/subjects');
    const subjects = await response.json(); // ["java", "python", ...]
    
    // Popular dropdown/autocomplete
    populateDropdown(subjects);
  } catch (error) {
    console.error('Erro ao buscar assuntos:', error);
  }
}
```

### Exemplo 2: Buscar memórias por assunto
```javascript
async function searchMemories(subject) {
  try {
    const response = await fetch(
      `http://localhost:8080/chat/search?subject=${encodeURIComponent(subject)}`
    );
    const memories = await response.json();
    
    // Exibir resultados
    displaySearchResults(memories);
  } catch (error) {
    console.error('Erro ao buscar memórias:', error);
  }
}
```

### Exemplo 3: Listar todo o histórico
```javascript
async function loadFullHistory() {
  try {
    const response = await fetch('http://localhost:8080/chat/memories');
    const allMemories = await response.json();
    
    // Exibir timeline/lista
    displayTimeline(allMemories);
  } catch (error) {
    console.error('Erro ao carregar histórico:', error);
  }
}
```

### Exemplo 4: Fazer pergunta (já existia)
```javascript
async function askQuestion(subject, question) {
  try {
    const response = await fetch('http://localhost:8080/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ subject, question })
    });
    
    const data = await response.json();
    
    if (!response.ok) {
      throw new Error(data.error || 'Erro ao fazer pergunta');
    }
    
    return data.answer;
  } catch (error) {
    console.error('Erro:', error);
    throw error;
  }
}
```

---

## 🎨 CASOS DE USO SUGERIDOS

### Caso 1: Página de busca com autocomplete
1. Carregar assuntos via `/chat/subjects`
2. Criar input com autocomplete
3. Ao selecionar assunto, chamar `/chat/search?subject=X`
4. Exibir resultados em cards/lista

### Caso 2: Histórico completo com filtro
1. Carregar todas via `/chat/memories`
2. Implementar filtro local por assunto/data
3. Paginação no frontend
4. Destaque de texto buscado

### Caso 3: Sidebar com assuntos navegáveis
1. Carregar `/chat/subjects` para criar menu
2. Ao clicar em assunto, buscar memórias via `/chat/search`
3. Exibir em área principal

### Caso 4: Dashboard com estatísticas
1. Carregar `/chat/memories`
2. Calcular:
   - Total de conversas
   - Assuntos mais frequentes
   - Conversas por dia/semana
   - Tamanho médio das respostas

---

## ⚠️ TRATAMENTO DE ERROS

Todos os endpoints retornam o mesmo formato de erro:

**Status:** `500 Internal Server Error`
```json
{
  "error": "Descrição do erro"
}
```

**Exemplo de tratamento:**
```javascript
async function safeFetch(url, options = {}) {
  try {
    const response = await fetch(url, options);
    const data = await response.json();
    
    if (!response.ok) {
      throw new Error(data.error || `HTTP ${response.status}`);
    }
    
    return data;
  } catch (error) {
    console.error('Erro na requisição:', error);
    // Mostrar toast/notificação ao usuário
    showError(error.message);
    throw error;
  }
}
```

---

## 🔄 FLUXO COMPLETO DE USO

```
1. Usuário acessa página
   ↓
2. Frontend carrega assuntos (/chat/subjects)
   ↓
3. Usuário pesquisa "java"
   ↓
4. Frontend busca memórias (/chat/search?subject=java)
   ↓
5. Exibe resultados (lista de perguntas/respostas antigas)
   ↓
6. Usuário clica "fazer nova pergunta"
   ↓
7. Frontend envia POST /chat com subject e question
   ↓
8. Backend busca contexto e chama IA
   ↓
9. Retorna resposta que é salva automaticamente
   ↓
10. Frontend exibe resposta
```

---

## 📊 FORMATO DAS DATAS

As datas vêm no formato **ISO-8601**: `2026-04-25T23:10:00`

**Para exibir formatado:**
```javascript
function formatDate(isoString) {
  const date = new Date(isoString);
  return date.toLocaleDateString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
}

// Uso:
// formatDate("2026-04-25T23:10:00") 
// → "25/04/2026, 23:10"
```

---

## ✅ CHECKLIST DE IMPLEMENTAÇÃO

- [ ] Criar TypeScript interfaces (MemoryResponse, ChatRequest, etc.)
- [ ] Implementar função `loadSubjects()` para autocomplete
- [ ] Implementar função `searchMemories(subject)` para busca
- [ ] Implementar função `loadFullHistory()` para listar tudo
- [ ] Criar componente de card/lista para exibir memórias
- [ ] Adicionar formatação de datas
- [ ] Implementar tratamento de erros
- [ ] Adicionar loading states
- [ ] Testar todos os endpoints
- [ ] Adicionar feedback visual (toasts/notificações)

---

## 🎯 TAREFA

Preciso que você me ajude a:

1. Criar os componentes React/Vue/Angular (especifique qual) para:
   - Input de busca com autocomplete de assuntos
   - Lista de resultados de memórias
   - Card individual de memória (question + answer + data)
   - Página de histórico completo

2. Implementar as funções de API client para os 3 novos endpoints

3. Adicionar estados de loading, erro e vazio

4. Estilizar de forma moderna e responsiva

**Framework/library do meu frontend:** [ESPECIFIQUE AQUI: React, Vue, Angular, Vanilla JS, etc.]

**Biblioteca de UI (se usar):** [ESPECIFIQUE: Material-UI, Ant Design, Tailwind, Bootstrap, etc.]

Por favor, gere o código completo e funcional para integração com esses endpoints.

