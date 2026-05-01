# 📚 API Endpoints - Memory Chat

## 🎯 Visão Geral

A API possui **4 endpoints** para interagir com o sistema de memórias.

---

## 📋 Endpoints Disponíveis

### **1. 💬 Fazer uma pergunta (com memória)**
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

**Resposta:**
```json
{
  "answer": "Polimorfismo em Java é a capacidade de um objeto assumir múltiplas formas..."
}
```

**Fluxo:**
1. Busca memórias anteriores sobre o assunto
2. Monta contexto com conversas passadas
3. Envia para Gemini/OpenAI
4. Salva resposta no banco
5. Retorna resposta

---

### **2. 🔍 Buscar memórias por assunto**
```http
GET /chat/search?subject=java
```

**Parâmetros:**
- `subject` (obrigatório): termo para buscar nos assuntos

**Resposta:**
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
    "subject": "java avançado",
    "question": "Como funciona garbage collection?",
    "answer": "O Garbage Collector em Java...",
    "createdAt": "2026-04-25T23:15:00"
  }
]
```

**Obs:** Busca é **case-insensitive** e busca por **substring** (ex: "java" encontra "java", "Java", "java avançado").

---

### **3. 📖 Listar TODAS as memórias**
```http
GET /chat/memories
```

**Sem parâmetros**

**Resposta:**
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
    "answer": "List comprehension é...",
    "createdAt": "2026-04-25T23:12:00"
  },
  {
    "id": 3,
    "subject": "spring boot",
    "question": "O que é injeção de dependência?",
    "answer": "Dependency Injection é...",
    "createdAt": "2026-04-25T23:18:00"
  }
]
```

**Útil para:**
- Ver todo o histórico de conversas
- Exportar dados
- Análise de uso

---

### **4. 🏷️ Listar todos os assuntos únicos**
```http
GET /chat/subjects
```

**Sem parâmetros**

**Resposta:**
```json
[
  "java",
  "python",
  "spring boot"
]
```

**Útil para:**
- Criar um dropdown/autocomplete de assuntos
- Ver quais tópicos já foram discutidos
- Navegação por categorias

---

## 🧪 Exemplos de Testes

### **Teste 1: Perguntar sobre Java**
```bash
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{"subject":"java","question":"O que é uma interface?"}'
```

### **Teste 2: Buscar memórias sobre Java**
```bash
curl http://localhost:8080/chat/search?subject=java
```

### **Teste 3: Listar todas as memórias**
```bash
curl http://localhost:8080/chat/memories
```

### **Teste 4: Listar assuntos**
```bash
curl http://localhost:8080/chat/subjects
```

---

## 🔧 Testando no Postman

### **Import Collection**

Crie uma **Collection** no Postman com estas requests:

**1. POST - Nova Pergunta**
- URL: `http://localhost:8080/chat`
- Method: `POST`
- Body (raw JSON):
```json
{
  "subject": "java",
  "question": "Explique herança"
}
```

**2. GET - Buscar por Assunto**
- URL: `http://localhost:8080/chat/search?subject=java`
- Method: `GET`

**3. GET - Todas as Memórias**
- URL: `http://localhost:8080/chat/memories`
- Method: `GET`

**4. GET - Lista de Assuntos**
- URL: `http://localhost:8080/chat/subjects`
- Method: `GET`

---

## 📊 Estrutura de Resposta

### **MemoryResponse (objeto)**
```typescript
{
  id: number,           // ID único da memória
  subject: string,      // Assunto/categoria
  question: string,     // Pergunta feita
  answer: string,       // Resposta da IA
  createdAt: string     // Data/hora ISO-8601
}
```

### **ChatResponse (objeto)**
```typescript
{
  answer: string        // Resposta da IA
}
```

### **Subjects (array)**
```typescript
string[]                // Lista de strings únicas
```

---

## ⚡ Casos de Uso Práticos

### **Caso 1: Frontend com autocomplete**
```javascript
// 1. Buscar todos os assuntos para preencher dropdown
fetch('/chat/subjects')
  .then(res => res.json())
  .then(subjects => {
    // ["java", "python", "spring boot"]
    populateAutocomplete(subjects);
  });

// 2. Quando usuário seleciona um assunto, buscar memórias
fetch('/chat/search?subject=java')
  .then(res => res.json())
  .then(memories => {
    displayHistory(memories);
  });
```

### **Caso 2: Análise de dados**
```javascript
// Buscar todas as memórias e analisar
fetch('/chat/memories')
  .then(res => res.json())
  .then(memories => {
    const stats = {
      total: memories.length,
      bySubject: countBySubject(memories),
      avgAnswerLength: avgLength(memories.map(m => m.answer))
    };
    console.log(stats);
  });
```

### **Caso 3: Chat com contexto**
```javascript
// Antes de perguntar, mostrar conversas anteriores
async function askWithContext(subject, question) {
  // 1. Buscar contexto
  const memories = await fetch(`/chat/search?subject=${subject}`)
    .then(r => r.json());
  
  console.log(`Encontradas ${memories.length} memórias sobre ${subject}`);
  
  // 2. Fazer pergunta (backend já inclui contexto)
  const response = await fetch('/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ subject, question })
  }).then(r => r.json());
  
  return response.answer;
}
```

---

## 🎯 Status Codes

| Código | Significado | Quando ocorre |
|--------|-------------|---------------|
| **200** | OK | Requisição bem-sucedida |
| **400** | Bad Request | JSON inválido ou parâmetro faltando |
| **500** | Internal Server Error | Erro na IA, banco de dados, etc. |

---

## 🐛 Tratamento de Erros

Todos os endpoints retornam o mesmo formato de erro:

```json
{
  "error": "Descrição do erro"
}
```

**Exemplos:**
- API OpenAI/Gemini fora do ar
- Chave da IA inválida/expirada
- Erro de conexão com banco de dados
- Parâmetro obrigatório faltando

---

## 📈 Melhorias Futuras (opcional)

- [ ] Paginação em `/chat/memories` (quando tiver muitos registros)
- [ ] Filtro por data em `/chat/search`
- [ ] Endpoint DELETE para remover memórias antigas
- [ ] Endpoint PUT para editar respostas
- [ ] Estatísticas: `/chat/stats` (total, por assunto, etc.)
- [ ] Export CSV/JSON: `/chat/export`
- [ ] Rate limiting (limitar requests por IP)

---

## ✅ Checklist de Testes

Antes de considerar pronto, teste:

- [x] POST `/chat` funciona com Gemini
- [x] POST `/chat` salva no banco
- [x] GET `/chat/search?subject=java` retorna resultados
- [x] GET `/chat/search?subject=inexistente` retorna array vazio
- [x] GET `/chat/memories` retorna todas
- [x] GET `/chat/subjects` retorna lista única
- [ ] ⏳ Testar manualmente com Postman
- [ ] ⏳ Verificar dados no SQLite (DB Browser)

---

## 🚀 Pronto para usar!

A aplicação agora tem uma **API REST completa** para gerenciar memórias de conversas com IA.

**Como iniciar:**
```powershell
.\mvnw.cmd spring-boot:run
```

**Teste rápido:**
```powershell
# Windows PowerShell
Invoke-WebRequest -Uri "http://localhost:8080/chat/subjects" -Method GET
```

**Sucesso esperado:**
```powershell
StatusCode: 200
Content: ["java","python","spring boot"]
```

