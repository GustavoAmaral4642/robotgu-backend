# ✅ CONTEXTO GLOBAL IMPLEMENTADO!

## 🎯 O que foi feito

Implementado parâmetro opcional `useGlobalContext` no endpoint POST /chat.

Agora você pode escolher entre:
- **Contexto isolado** (padrão) → IA vê apenas conversas do mesmo subject
- **Contexto global** → IA vê TODAS as conversas de TODOS os subjects

---

## 📋 COMO USAR

### **Modo 1: Contexto isolado (padrão - comportamento antigo)**

```http
POST /chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

**Contexto que a IA recebe:** Apenas conversas sobre "java"

---

### **Modo 2: Contexto global (NOVO!)**

```http
POST /chat?useGlobalContext=true
Content-Type: application/json

{
  "subject": "java",
  "question": "Compare polimorfismo em Java e Python"
}
```

**Contexto que a IA recebe:** TODAS as conversas (java, python, spring boot, etc.)

---

## 🔍 COMPARAÇÃO PRÁTICA

### **Cenário:** Você já teve estas conversas:

1. Subject "java": "O que é polimorfismo?" → "Polimorfismo em Java..."
2. Subject "python": "Como funciona polimorfismo em Python?" → "Em Python, polimorfismo..."
3. Subject "javascript": "Explique callbacks" → "Callbacks são..."

---

### **Pergunta nova:** "Compare polimorfismo em Java e Python"

#### ❌ **Com contexto isolado** (`useGlobalContext=false` ou sem parâmetro)

```http
POST /chat
{
  "subject": "java",
  "question": "Compare polimorfismo em Java e Python"
}
```

**Contexto enviado para IA:**
```
Pergunta: O que é polimorfismo?
Resposta: Polimorfismo em Java...
```

**Problema:** IA não vê o que você perguntou sobre Python!

---

#### ✅ **Com contexto global** (`useGlobalContext=true`)

```http
POST /chat?useGlobalContext=true
{
  "subject": "java",
  "question": "Compare polimorfismo em Java e Python"
}
```

**Contexto enviado para IA:**
```
Pergunta: O que é polimorfismo?
Resposta: Polimorfismo em Java...

Pergunta: Como funciona polimorfismo em Python?
Resposta: Em Python, polimorfismo...

Pergunta: Explique callbacks
Resposta: Callbacks são...
```

**Vantagem:** IA vê tudo e pode comparar Java com Python baseado nas conversas anteriores!

---

## 💡 QUANDO USAR CADA MODO

### **Contexto isolado** (padrão)
✅ Perguntas focadas em um único assunto  
✅ Discussões aprofundadas sobre um tópico específico  
✅ Evitar confusão entre assuntos diferentes  
✅ Performance (menos tokens enviados)

**Exemplo:**
- "Explique herança em Java"
- "Dê mais exemplos de polimorfismo"
- "Como debugar NullPointerException?"

---

### **Contexto global** (`useGlobalContext=true`)
✅ Comparações entre tecnologias/linguagens  
✅ Perguntas que envolvem múltiplos assuntos  
✅ Análises cruzadas  
✅ Resumos gerais do que foi aprendido

**Exemplo:**
- "Compare polimorfismo em Java, Python e JavaScript"
- "Qual linguagem é melhor para X baseado no que conversamos?"
- "Resuma tudo que aprendi sobre programação"
- "Qual a relação entre callbacks (JS) e lambdas (Java)?"

---

## 🧪 TESTES

### **Teste 1: Contexto isolado (default)**

```bash
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{
    "subject": "java",
    "question": "O que é herança?"
  }'
```

**Log esperado:**
```
Memórias encontradas: 2 (contexto isolado)
```

---

### **Teste 2: Contexto global**

```bash
curl -X POST "http://localhost:8080/chat?useGlobalContext=true" \
  -H "Content-Type: application/json" \
  -d '{
    "subject": "comparacao",
    "question": "Compare Java e Python"
  }'
```

**Log esperado:**
```
Memórias encontradas: 15 (contexto global)
```

---

## 🎨 FRONTEND - COMO IMPLEMENTAR

### **JavaScript/Fetch**

```javascript
async function askQuestion(subject, question, useGlobalContext = false) {
  const url = useGlobalContext
    ? 'http://localhost:8080/chat?useGlobalContext=true'
    : 'http://localhost:8080/chat';

  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ subject, question })
  });

  return response.json();
}

// Uso:
// Contexto isolado
await askQuestion('java', 'O que é herança?');

// Contexto global
await askQuestion('java', 'Compare Java e Python', true);
```

---

### **React - Componente com checkbox**

```jsx
function NewQuestionForm() {
  const [subject, setSubject] = useState('');
  const [question, setQuestion] = useState('');
  const [useGlobalContext, setUseGlobalContext] = useState(false);
  const [answer, setAnswer] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    const url = useGlobalContext
      ? 'http://localhost:8080/chat?useGlobalContext=true'
      : 'http://localhost:8080/chat';

    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ subject, question })
    });

    const data = await response.json();
    setAnswer(data.answer);
    setLoading(false);
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        value={subject}
        onChange={(e) => setSubject(e.target.value)}
        placeholder="Assunto (ex: java)"
      />
      
      <textarea
        value={question}
        onChange={(e) => setQuestion(e.target.value)}
        placeholder="Sua pergunta..."
      />

      <label>
        <input
          type="checkbox"
          checked={useGlobalContext}
          onChange={(e) => setUseGlobalContext(e.target.checked)}
        />
        Usar contexto global (todas as conversas)
      </label>

      <button type="submit" disabled={loading}>
        {loading ? 'Enviando...' : 'Perguntar'}
      </button>

      {answer && <div className="answer">{answer}</div>}
    </form>
  );
}
```

---

### **HTML/JavaScript puro**

```html
<form id="questionForm">
  <input type="text" id="subject" placeholder="Assunto" required>
  <textarea id="question" placeholder="Pergunta" required></textarea>
  
  <label>
    <input type="checkbox" id="globalContext">
    Usar contexto global
  </label>
  
  <button type="submit">Perguntar</button>
</form>

<div id="answer"></div>

<script>
document.getElementById('questionForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  
  const subject = document.getElementById('subject').value;
  const question = document.getElementById('question').value;
  const useGlobal = document.getElementById('globalContext').checked;
  
  const url = useGlobal
    ? 'http://localhost:8080/chat?useGlobalContext=true'
    : 'http://localhost:8080/chat';
  
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ subject, question })
  });
  
  const data = await response.json();
  document.getElementById('answer').textContent = data.answer;
});
</script>
```

---

## 📊 LOGS - Como identificar

Ao fazer requisição, o log mostra qual modo foi usado:

### **Contexto isolado:**
```
Recebendo pergunta sobre 'java': O que é herança? [Contexto global: false]
Memórias encontradas: 3 (contexto isolado)
```

### **Contexto global:**
```
Recebendo pergunta sobre 'comparacao': Compare Java e Python [Contexto global: true]
Memórias encontradas: 15 (contexto global)
```

---

## ⚠️ ATENÇÃO - CUSTOS

**Contexto global consome mais tokens!**

| Modo | Memórias enviadas | Custo aproximado |
|------|-------------------|------------------|
| Isolado | ~3-5 conversas | Baixo |
| Global | ~50-100 conversas | Alto |

**Recomendação:** Use contexto global apenas quando realmente necessário (comparações, análises cruzadas).

---

## ✅ RESUMO TÉCNICO

### **Alteração no código:**

```java
@PostMapping
public ResponseEntity<?> chat(
    @RequestBody ChatRequest request,
    @RequestParam(defaultValue = "false") boolean useGlobalContext
) {
    // Busca memórias: global ou por subject
    List<Memory> memories = useGlobalContext
        ? memoryRepository.findAll()
        : searchMemoryUseCase.execute(request.subject());
    
    // ... resto do código
}
```

### **Compatibilidade:**

✅ **100% backward compatible**  
- Requisições antigas (`POST /chat`) continuam funcionando  
- Default = `false` (contexto isolado)  
- Não quebra nenhum código existente

---

## 🎯 ATUALIZAÇÃO DO PROMPT_RAPIDO.txt

Adicione ao prompt do frontend:

```
5. POST /chat?useGlobalContext=true (OPCIONAL)
   Body: { "subject": "java", "question": "Compare Java e Python" }
   Retorna: { "answer": "..." }
   
   Nota: useGlobalContext=true faz a IA ver TODAS as conversas, 
         não apenas as do subject especificado.
```

---

## 🎉 PRONTO PARA USAR!

**Testando agora:**

```powershell
# Contexto isolado (padrão)
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"java","question":"O que é herança?"}'

# Contexto global
Invoke-RestMethod -Uri "http://localhost:8080/chat?useGlobalContext=true" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"comparacao","question":"Compare Java e Python"}'
```

**Implemente o checkbox no frontend e estará resolvido o problema do ChatGPT!** 🚀

