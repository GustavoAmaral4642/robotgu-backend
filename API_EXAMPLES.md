# 🔗 EXEMPLOS PRÁTICOS DE REQUEST/RESPONSE - API Memory Chat

Use este arquivo como referência rápida durante o desenvolvimento do frontend.

---

## 📋 ENDPOINT 1: GET /chat/subjects

### Request (cURL)
```bash
curl http://localhost:8080/chat/subjects
```

### Request (JavaScript fetch)
```javascript
fetch('http://localhost:8080/chat/subjects')
  .then(res => res.json())
  .then(data => console.log(data));
```

### Response (exemplo real)
```json
[
  "gemini",
  "java",
  "python",
  "spring boot",
  "teste-api"
]
```

**Tipo:** Array de strings, ordenado alfabeticamente

**Quando retorna vazio:**
```json
[]
```

---

## 📋 ENDPOINT 2: GET /chat/search?subject=java

### Request (cURL)
```bash
curl "http://localhost:8080/chat/search?subject=java"
```

### Request (JavaScript fetch)
```javascript
const subject = 'java';
fetch(`http://localhost:8080/chat/search?subject=${encodeURIComponent(subject)}`)
  .then(res => res.json())
  .then(data => console.log(data));
```

### Response (exemplo com 2 resultados)
```json
[
  {
    "id": 1,
    "subject": "java",
    "question": "O que é polimorfismo?",
    "answer": "Polimorfismo em Java é a capacidade de um objeto assumir múltiplas formas. Existem dois tipos: polimorfismo de sobrecarga (compile-time) e polimorfismo de sobrescrita (runtime).",
    "createdAt": "2026-04-25T23:10:00"
  },
  {
    "id": 3,
    "subject": "java avançado",
    "question": "Como funciona garbage collection?",
    "answer": "O Garbage Collector em Java é responsável por liberar automaticamente a memória de objetos que não estão mais em uso. Ele opera em gerações (Young, Old, Permanent) para otimizar a performance.",
    "createdAt": "2026-04-25T23:15:30"
  }
]
```

### Response (quando não encontra nada)
```json
[]
```

**Tipo:** Array de objetos MemoryResponse

**Observação:** Busca é case-insensitive e por substring. Ex: "java" encontra "Java", "java avançado", "javascript", etc.

---

## 📋 ENDPOINT 3: GET /chat/memories

### Request (cURL)
```bash
curl http://localhost:8080/chat/memories
```

### Request (JavaScript fetch)
```javascript
fetch('http://localhost:8080/chat/memories')
  .then(res => res.json())
  .then(data => console.log(data));
```

### Response (exemplo com 4 memórias)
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
    "subject": "python",
    "question": "Como funciona list comprehension?",
    "answer": "List comprehension é uma forma concisa de criar listas em Python usando uma sintaxe especial...",
    "createdAt": "2026-04-25T23:12:15"
  },
  {
    "id": 3,
    "subject": "spring boot",
    "question": "O que é injeção de dependência?",
    "answer": "Dependency Injection é um padrão de design onde as dependências de uma classe são fornecidas externamente...",
    "createdAt": "2026-04-25T23:18:42"
  },
  {
    "id": 4,
    "subject": "teste-api",
    "question": "Explique o conceito de REST API em 2 linhas",
    "answer": "REST API é um estilo arquitetural que usa HTTP para comunicação entre sistemas...",
    "createdAt": "2026-04-26T14:30:00"
  }
]
```

### Response (quando banco está vazio)
```json
[]
```

**Tipo:** Array de objetos MemoryResponse (sem ordenação garantida - ordene no frontend se necessário)

---

## 📋 ENDPOINT 4: POST /chat

### Request (cURL)
```bash
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{
    "subject": "java",
    "question": "Explique herança"
  }'
```

### Request (JavaScript fetch)
```javascript
fetch('http://localhost:8080/chat', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    subject: 'java',
    question: 'Explique herança'
  })
})
  .then(res => res.json())
  .then(data => console.log(data.answer));
```

### Request Body
```json
{
  "subject": "java",
  "question": "Explique herança"
}
```

**Campos obrigatórios:** 
- `subject` (string)
- `question` (string)

### Response (sucesso)
```json
{
  "answer": "Herança em Java é um mecanismo que permite que uma classe (subclasse) herde atributos e métodos de outra classe (superclasse). É implementada usando a palavra-chave 'extends' e permite reuso de código e criação de hierarquias de classes."
}
```

**Tipo:** Objeto ChatResponse

**Observação:** A resposta é automaticamente salva no banco com os dados: subject, question, answer, createdAt.

### Response (erro - IA indisponível)
```json
{
  "error": "429 Too Many Requests: insufficient_quota - You exceeded your current quota"
}
```

**Status HTTP:** 500

---

## ⚠️ TRATAMENTO DE ERROS

### Exemplo de erro genérico
```json
{
  "error": "Erro ao processar chat: Connection timeout"
}
```

**Status HTTP:** 500

### Como tratar no frontend
```javascript
async function fetchWithErrorHandling(url, options = {}) {
  try {
    const response = await fetch(url, options);
    const data = await response.json();
    
    if (!response.ok) {
      // Erro HTTP (400, 500, etc.)
      throw new Error(data.error || `Erro HTTP ${response.status}`);
    }
    
    return data;
  } catch (error) {
    // Erro de rede ou parsing
    console.error('Erro:', error);
    alert(`Erro: ${error.message}`);
    throw error;
  }
}

// Uso:
const subjects = await fetchWithErrorHandling('http://localhost:8080/chat/subjects');
```

---

## 🎨 EXEMPLO COMPLETO DE FLUXO

### Cenário: Usuário busca memórias sobre "java"

**1. Carregar assuntos para autocomplete (ao abrir página)**
```javascript
// Request
GET /chat/subjects

// Response
["gemini", "java", "python", "spring boot", "teste-api"]
```

**2. Usuário digita "jav" → autocomplete sugere "java"**
```javascript
// Filtro local no frontend
const subjects = ["gemini", "java", "python", "spring boot", "teste-api"];
const filtered = subjects.filter(s => s.toLowerCase().includes("jav"));
// Resultado: ["java"]
```

**3. Usuário clica em "java" → buscar memórias**
```javascript
// Request
GET /chat/search?subject=java

// Response
[
  {
    "id": 1,
    "subject": "java",
    "question": "O que é polimorfismo?",
    "answer": "Polimorfismo em Java é...",
    "createdAt": "2026-04-25T23:10:00"
  },
  {
    "id": 3,
    "subject": "java avançado",
    "question": "Como funciona garbage collection?",
    "answer": "O Garbage Collector em Java...",
    "createdAt": "2026-04-25T23:15:30"
  }
]
```

**4. Frontend exibe 2 cards com as conversas antigas**

**5. Usuário clica "fazer nova pergunta" → abre modal/formulário**

**6. Usuário preenche e envia**
```javascript
// Request
POST /chat
Body: {
  "subject": "java",
  "question": "O que é interface?"
}

// Response
{
  "answer": "Uma interface em Java é um contrato que define métodos que uma classe deve implementar..."
}
```

**7. Frontend exibe resposta + salva automaticamente no banco**

**8. Se usuário buscar "java" novamente, verá 3 memórias (incluindo a nova)**

---

## 📅 FORMATAÇÃO DE DATAS

### Formato que vem da API
```
"2026-04-25T23:10:00"
```

Padrão ISO-8601 (sem timezone - horário local do servidor)

### Conversão para exibição

**JavaScript puro:**
```javascript
const formatDate = (isoString) => {
  const date = new Date(isoString);
  return date.toLocaleDateString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};

// "2026-04-25T23:10:00" → "25/04/2026, 23:10"
```

**Com date-fns:**
```javascript
import { format, parseISO } from 'date-fns';
import { ptBR } from 'date-fns/locale';

const formatDate = (isoString) => 
  format(parseISO(isoString), "dd 'de' MMMM 'de' yyyy 'às' HH:mm", { locale: ptBR });

// "2026-04-25T23:10:00" → "25 de abril de 2026 às 23:10"
```

**Relativo (há X tempo):**
```javascript
import { formatDistanceToNow, parseISO } from 'date-fns';
import { ptBR } from 'date-fns/locale';

const relativeDate = (isoString) =>
  formatDistanceToNow(parseISO(isoString), { addSuffix: true, locale: ptBR });

// "2026-04-25T23:10:00" → "há 2 horas"
```

---

## 🧪 DADOS DE TESTE

### Para testar frontend sem backend rodando (mock)

```javascript
const mockSubjects = ["gemini", "java", "python", "spring boot"];

const mockMemories = [
  {
    id: 1,
    subject: "java",
    question: "O que é polimorfismo?",
    answer: "Polimorfismo em Java é a capacidade de um objeto assumir múltiplas formas. Permite que métodos tenham diferentes implementações dependendo do objeto que os chama.",
    createdAt: "2026-04-25T23:10:00"
  },
  {
    id: 2,
    subject: "python",
    question: "Como funciona list comprehension?",
    answer: "List comprehension é uma forma concisa de criar listas em Python. Sintaxe: [expressão for item in iterável if condição]",
    createdAt: "2026-04-25T23:12:15"
  },
  {
    id: 3,
    subject: "spring boot",
    question: "O que é injeção de dependência?",
    answer: "Dependency Injection é um padrão onde as dependências são fornecidas externamente, facilitando testes e desacoplamento.",
    createdAt: "2026-04-25T23:18:42"
  }
];

// Simular API
const mockAPI = {
  getSubjects: () => Promise.resolve(mockSubjects),
  searchMemories: (subject) => 
    Promise.resolve(mockMemories.filter(m => 
      m.subject.toLowerCase().includes(subject.toLowerCase())
    )),
  getAllMemories: () => Promise.resolve(mockMemories),
  askQuestion: (subject, question) => 
    Promise.resolve({ answer: "Mock answer from AI" })
};
```

---

## 📦 TIPOS COMPLETOS (TypeScript)

```typescript
// Copie e cole no seu projeto TypeScript

export interface MemoryResponse {
  id: number;
  subject: string;
  question: string;
  answer: string;
  createdAt: string; // ISO-8601
}

export interface ChatRequest {
  subject: string;
  question: string;
}

export interface ChatResponse {
  answer: string;
}

export interface ErrorResponse {
  error: string;
}

// Função helper para type guard
export function isErrorResponse(data: any): data is ErrorResponse {
  return 'error' in data;
}

// Exemplo de uso:
const response = await fetch('/chat/subjects');
const data = await response.json();

if (isErrorResponse(data)) {
  console.error(data.error);
} else {
  // TypeScript sabe que data é string[]
  console.log(data);
}
```

---

## ✅ PRONTO PARA COPIAR

Este arquivo contém tudo que você precisa para conectar seu frontend à API. Basta:

1. Copiar as interfaces TypeScript
2. Implementar as funções de fetch
3. Criar os componentes visuais
4. Testar com os exemplos fornecidos

**Base URL:** `http://localhost:8080`

**Endpoints:**
- `GET /chat/subjects`
- `GET /chat/search?subject={termo}`
- `GET /chat/memories`
- `POST /chat`

Cole este arquivo no seu projeto frontend para referência rápida! 📋

