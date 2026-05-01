# 📋 RELATÓRIO PARA FRONT-END - Implementação de Keywords

**Data:** 2026-05-01  
**Versão da API:** 0.0.1-SNAPSHOT  
**Mudança:** Busca inteligente por palavras-chave

---

## 🎯 RESUMO EXECUTIVO

A API de chat agora suporta **busca contextual por palavras-chave**. O front-end pode enviar keywords específicas para obter contexto mais relevante nas respostas da IA.

---

## 📝 O QUE MUDOU

### **ANTES (versão antiga):**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?"
}
```
**Resultado:** Backend buscava as 3 últimas memórias do subject (contexto genérico)

### **AGORA (nova versão):**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?",
  "keywords": "SOLID princípios design"  ← NOVO CAMPO OPCIONAL
}
```
**Resultado:** Backend busca memórias que contenham essas palavras-chave (contexto específico e relevante)

---

## 🆕 NOVO CAMPO: `keywords`

| Propriedade | Tipo | Obrigatório | Descrição |
|-------------|------|-------------|-----------|
| **keywords** | `string` | ❌ Não (opcional) | Palavras-chave separadas por espaço para busca contextual |

### **Características:**
- **Formato:** String com palavras separadas por espaço
- **Exemplo:** `"SOLID design padrões"`
- **Limite:** Até 5 keywords (automático)
- **Case-insensitive:** `"SOLID"` = `"solid"` = `"SoLiD"`
- **Compatibilidade:** 100% retrocompatível (campo opcional)

---

## 📊 EXEMPLOS PRÁTICOS

### **Exemplo 1: Busca específica sobre SOLID**

**Request:**
```json
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como aplicar SOLID em projetos grandes?",
  "keywords": "SOLID princípios design"
}
```

**O que acontece:**
1. Backend busca memórias contendo "SOLID" OU "princípios" OU "design"
2. Retorna até 5 memórias mais relevantes
3. Envia essas memórias como contexto para a IA
4. IA responde com conhecimento específico sobre SOLID

**Response:**
```json
{
  "answer": "## Como aplicar SOLID em projetos grandes\n\nBaseado em nossas conversas anteriores sobre SOLID...\n\n### Single Responsibility Principle\n..."
}
```

---

### **Exemplo 2: Busca sobre Design Patterns**

**Request:**
```json
{
  "subject": "java",
  "question": "Exemplo prático?",
  "keywords": "Singleton Factory Builder"
}
```

**Resultado:** IA terá contexto sobre esses 3 design patterns específicos

---

### **Exemplo 3: Sem keywords (comportamento padrão)**

**Request:**
```json
{
  "subject": "python",
  "question": "Como fazer list comprehension?"
}
```

**Resultado:** Busca normal (3 últimas memórias de "python") - **compatível com versão antiga**

---

## 🔄 FLUXO COMPLETO

```
┌─────────────────────────────────────────┐
│  FRONT-END                              │
│  Envia: POST /chat                      │
│  {                                      │
│    "subject": "java",                   │
│    "question": "...",                   │
│    "keywords": "SOLID design"  ← NOVO  │
│  }                                      │
└────────────┬────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────┐
│  BACKEND                                │
│  1. Separa keywords: [SOLID, design]   │
│  2. SELECT no banco:                    │
│     WHERE subject = 'java'              │
│       AND (question LIKE '%SOLID%'      │
│         OR answer LIKE '%SOLID%'        │
│         OR question LIKE '%design%'     │
│         OR answer LIKE '%design%')      │
│  3. Encontra memórias relevantes        │
└────────────┬────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────┐
│  IA (Gemini/OpenAI)                     │
│  Recebe:                                │
│  - Contexto relevante (memórias)        │
│  - Pergunta do usuário                  │
│  Retorna: Resposta contextualizada      │
└────────────┬────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────┐
│  FRONT-END                              │
│  Recebe: { "answer": "..." }            │
│  Exibe resposta para usuário            │
└─────────────────────────────────────────┘
```

---

## 🎨 SUGESTÕES DE UX/UI

### **Opção 1: Campo de keywords visível**

```
┌────────────────────────────────────────┐
│ Assunto: [java          ▼]            │
│                                        │
│ Pergunta:                              │
│ ┌────────────────────────────────────┐ │
│ │ Como aplicar SOLID?                │ │
│ └────────────────────────────────────┘ │
│                                        │
│ Keywords (opcional):                   │
│ ┌────────────────────────────────────┐ │
│ │ SOLID design padrões               │ │
│ └────────────────────────────────────┘ │
│ 💡 Use palavras-chave específicas     │
│                                        │
│              [Enviar]                  │
└────────────────────────────────────────┘
```

---

### **Opção 2: Campo expansível (avançado)**

```
┌────────────────────────────────────────┐
│ Assunto: [java          ▼]            │
│                                        │
│ Pergunta:                              │
│ ┌────────────────────────────────────┐ │
│ │ Como aplicar SOLID?                │ │
│ └────────────────────────────────────┘ │
│                                        │
│ ⚙️ Opções avançadas ›               │  ← clicável
│                                        │
│              [Enviar]                  │
└────────────────────────────────────────┘

Após clicar em "Opções avançadas":

┌────────────────────────────────────────┐
│ Assunto: [java          ▼]            │
│                                        │
│ Pergunta:                              │
│ ┌────────────────────────────────────┐ │
│ │ Como aplicar SOLID?                │ │
│ └────────────────────────────────────┘ │
│                                        │
│ ⚙️ Opções avançadas ∨               │  ← expandido
│ ┌────────────────────────────────────┐ │
│ │ Keywords para busca contextual:    │ │
│ │ ┌────────────────────────────────┐ │ │
│ │ │ SOLID design                   │ │ │
│ │ └────────────────────────────────┘ │ │
│ │ 💡 Separe por espaço (max 5)      │ │
│ └────────────────────────────────────┘ │
│                                        │
│              [Enviar]                  │
└────────────────────────────────────────┘
```

---

### **Opção 3: Sugestão automática (Smart)**

```
Usuário digita: "Como aplicar SOLID?"

Front-end detecta "SOLID" e sugere:

┌────────────────────────────────────────┐
│ 💡 Sugestão de keywords:              │
│                                        │
│ [SOLID] [princípios] [design]         │  ← chips clicáveis
│                                        │
│ [Usar sugestões] [Ignorar]            │
└────────────────────────────────────────┘
```

---

## 💻 EXEMPLOS DE CÓDIGO FRONT-END

### **React (JavaScript)**

```javascript
import { useState } from 'react';

function ChatForm() {
  const [subject, setSubject] = useState('java');
  const [question, setQuestion] = useState('');
  const [keywords, setKeywords] = useState('');
  const [answer, setAnswer] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();

    const body = {
      subject,
      question,
      ...(keywords && { keywords }) // Envia keywords só se preenchido
    };

    const response = await fetch('http://localhost:8080/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body)
    });

    const data = await response.json();
    setAnswer(data.answer);
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="text"
        value={subject}
        onChange={(e) => setSubject(e.target.value)}
        placeholder="Assunto"
      />

      <textarea
        value={question}
        onChange={(e) => setQuestion(e.target.value)}
        placeholder="Sua pergunta..."
        required
      />

      <input
        type="text"
        value={keywords}
        onChange={(e) => setKeywords(e.target.value)}
        placeholder="Keywords (opcional): ex: SOLID design"
      />
      <small>💡 Use palavras-chave específicas separadas por espaço</small>

      <button type="submit">Enviar</button>

      {answer && (
        <div className="answer">
          <ReactMarkdown>{answer}</ReactMarkdown>
        </div>
      )}
    </form>
  );
}
```

---

### **Vue 3 (Composition API)**

```vue
<template>
  <form @submit.prevent="sendQuestion">
    <input
      v-model="subject"
      type="text"
      placeholder="Assunto"
    />

    <textarea
      v-model="question"
      placeholder="Sua pergunta..."
      required
    />

    <input
      v-model="keywords"
      type="text"
      placeholder="Keywords (opcional): ex: SOLID design"
    />
    <small>💡 Use palavras-chave específicas separadas por espaço</small>

    <button type="submit">Enviar</button>

    <div v-if="answer" class="answer" v-html="renderMarkdown(answer)"></div>
  </form>
</template>

<script setup>
import { ref } from 'vue';
import { marked } from 'marked';

const subject = ref('java');
const question = ref('');
const keywords = ref('');
const answer = ref('');

async function sendQuestion() {
  const body = {
    subject: subject.value,
    question: question.value
  };

  // Adiciona keywords só se preenchido
  if (keywords.value.trim()) {
    body.keywords = keywords.value;
  }

  const response = await fetch('http://localhost:8080/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
  });

  const data = await response.json();
  answer.value = data.answer;
}

function renderMarkdown(text) {
  return marked(text);
}
</script>
```

---

### **Angular (TypeScript)**

```typescript
// chat.component.ts
import { Component } from '@angular/core';
import { HttpClient } from '@angular/common/http';

interface ChatRequest {
  subject: string;
  question: string;
  keywords?: string;
}

interface ChatResponse {
  answer: string;
}

@Component({
  selector: 'app-chat',
  templateUrl: './chat.component.html'
})
export class ChatComponent {
  subject = 'java';
  question = '';
  keywords = '';
  answer = '';

  constructor(private http: HttpClient) {}

  sendQuestion() {
    const body: ChatRequest = {
      subject: this.subject,
      question: this.question
    };

    // Adiciona keywords só se preenchido
    if (this.keywords.trim()) {
      body.keywords = this.keywords;
    }

    this.http.post<ChatResponse>('http://localhost:8080/chat', body)
      .subscribe(response => {
        this.answer = response.answer;
      });
  }
}
```

```html
<!-- chat.component.html -->
<form (ngSubmit)="sendQuestion()">
  <input
    [(ngModel)]="subject"
    type="text"
    placeholder="Assunto"
    name="subject"
  />

  <textarea
    [(ngModel)]="question"
    placeholder="Sua pergunta..."
    name="question"
    required
  ></textarea>

  <input
    [(ngModel)]="keywords"
    type="text"
    placeholder="Keywords (opcional): ex: SOLID design"
    name="keywords"
  />
  <small>💡 Use palavras-chave específicas separadas por espaço</small>

  <button type="submit">Enviar</button>

  <div *ngIf="answer" class="answer" [innerHTML]="answer | markdown"></div>
</form>
```

---

### **Vanilla JavaScript (Fetch API)**

```javascript
document.getElementById('chatForm').addEventListener('submit', async (e) => {
  e.preventDefault();

  const subject = document.getElementById('subject').value;
  const question = document.getElementById('question').value;
  const keywords = document.getElementById('keywords').value;

  const body = {
    subject,
    question
  };

  // Adiciona keywords só se preenchido
  if (keywords.trim()) {
    body.keywords = keywords;
  }

  const response = await fetch('http://localhost:8080/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
  });

  const data = await response.json();
  
  // Renderiza markdown
  document.getElementById('answer').innerHTML = marked.parse(data.answer);
});
```

---

## ✅ VALIDAÇÕES

### **No Front-end (sugerido):**

```javascript
function validateKeywords(keywords) {
  if (!keywords) return true; // Opcional

  const words = keywords.trim().split(/\s+/);
  
  if (words.length > 5) {
    alert('Máximo 5 keywords. As 5 primeiras serão usadas.');
    // Ou limita automaticamente:
    return words.slice(0, 5).join(' ');
  }

  return keywords;
}
```

### **No Backend (já implementado):**
- ✅ Limite automático de 5 keywords
- ✅ Remove espaços extras
- ✅ Case-insensitive
- ✅ Se não encontrar por keywords, faz fallback para busca normal

---

## 🔄 COMPORTAMENTOS

| Cenário | Comportamento |
|---------|---------------|
| **Envia keywords** | Busca por keywords (até 5 memórias) |
| **Não envia keywords** | Busca normal (3 últimas memórias) |
| **Keywords sem resultado** | Fallback automático para busca normal |
| **Mais de 5 keywords** | Usa apenas as 5 primeiras |
| **Keywords vazias** | Ignora e usa busca normal |
| **useGlobalContext=true** | Ignora keywords, busca todas as memórias |

---

## 📊 RESPONSE

**O response NÃO mudou!** Continua o mesmo:

```json
{
  "answer": "Resposta da IA em Markdown..."
}
```

---

## ⚠️ TRATAMENTO DE ERROS

### **Erro 400: Request inválido**
```json
{
  "error": "Mensagem de erro"
}
```

### **Erro 500: Erro interno**
```json
{
  "error": "Erro interno ao processar chat"
}
```

**Exemplo de tratamento:**
```javascript
try {
  const response = await fetch('/chat', {
    method: 'POST',
    body: JSON.stringify(body),
    headers: { 'Content-Type': 'application/json' }
  });

  if (!response.ok) {
    const error = await response.json();
    console.error('Erro:', error.error);
    alert('Erro ao enviar pergunta: ' + error.error);
    return;
  }

  const data = await response.json();
  // Sucesso!
} catch (error) {
  console.error('Erro de conexão:', error);
  alert('Erro de conexão com o servidor');
}
```

---

## 🎯 CASOS DE USO

### **Caso 1: Usuário quer contexto específico**
```
Usuário pergunta: "Como implementar?"
Front-end mostra campo de keywords
Usuário preenche: "Singleton Pattern"
Backend retorna contexto sobre Singleton
```

### **Caso 2: Usuário quer uso rápido (sem keywords)**
```
Usuário pergunta: "O que é polimorfismo?"
Front-end NÃO obriga keywords
Backend usa busca normal
Tudo funciona como antes
```

### **Caso 3: Importação de conversas do ChatGPT**
```
Usuário importou 300 conversas
Pergunta: "Como aplicar design patterns?"
SEM keywords: Pode retornar qualquer coisa
COM keywords "design patterns": Retorna contexto específico sobre patterns
```

---

## 📋 CHECKLIST DE IMPLEMENTAÇÃO

- [ ] Adicionar campo `keywords` no formulário
- [ ] Campo deve ser **opcional**
- [ ] Adicionar tooltip/hint sobre uso
- [ ] Limitar a 5 keywords (ou avisar usuário)
- [ ] Adicionar keywords ao request **somente se preenchido**
- [ ] Testar com keywords
- [ ] Testar sem keywords (compatibilidade)
- [ ] Adicionar tratamento de erros
- [ ] (Opcional) Adicionar sugestão automática de keywords
- [ ] (Opcional) Adicionar chips/tags para keywords

---

## 🧪 TESTES SUGERIDOS

### **Teste 1: Com keywords**
```
Subject: java
Question: Como aplicar?
Keywords: SOLID design
Resultado esperado: Resposta contextualizada sobre SOLID
```

### **Teste 2: Sem keywords**
```
Subject: python
Question: O que é list comprehension?
Keywords: (vazio)
Resultado esperado: Resposta normal (compatibilidade)
```

### **Teste 3: Keywords com limite**
```
Keywords: "SOLID Clean Code Design Patterns TDD DDD Hexagonal CQRS"
Resultado esperado: Só 5 primeiras usadas
```

---

## 📚 DOCUMENTAÇÃO ADICIONAL

- **API Endpoints:** `API_ENDPOINTS.md`
- **Exemplos completos:** `API_EXAMPLES.md`
- **Keywords manuais:** `KEYWORDS_MANUAIS.md`
- **Guia rápido:** `QUICK_START_KEYWORDS.md`

---

## 🔗 ENDPOINT COMPLETO

```
POST http://localhost:8080/chat
Content-Type: application/json

Body:
{
  "subject": "string",      // Obrigatório
  "question": "string",     // Obrigatório
  "keywords": "string"      // OPCIONAL (NOVO!)
}

Response (200):
{
  "answer": "string"        // Markdown
}

Response (400/500):
{
  "error": "string"
}
```

---

## ✅ COMPATIBILIDADE

| Front-end | Compatível? |
|-----------|-------------|
| **Versão antiga (sem keywords)** | ✅ Sim (100% compatível) |
| **Nova versão (com keywords)** | ✅ Sim |
| **Requests antigos** | ✅ Continuam funcionando |
| **Código legado** | ✅ Não precisa mudar nada |

---

## 🚀 DEPLOY

**Versão do backend:** 0.0.1-SNAPSHOT  
**Data de deploy:** 2026-05-01  
**Breaking changes:** ❌ Nenhum (100% compatível)  
**Novo campo:** ✅ `keywords` (opcional)

---

## 📞 SUPORTE

**Dúvidas sobre:**
- Formato das keywords
- Como escolher boas keywords
- Limite de keywords
- Fallback behavior

**Documentação:** Leia `KEYWORDS_MANUAIS.md`

---

**Criado em:** 2026-05-01  
**Autor:** Backend Team  
**Versão do relatório:** 1.0  
**Status:** ✅ Pronto para implementação

