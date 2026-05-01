# 🎯 GUIA DE INTEGRAÇÃO FRONTEND - Memory Chat API

Este guia te ajuda a integrar o frontend com os endpoints de pesquisa de memórias criados.

---

## 📁 ARQUIVOS DISPONÍVEIS

### Para uso no VSCode/IDE:

| Arquivo | Use quando |
|---------|------------|
| **PROMPT_FRONTEND.md** | Quer explicação COMPLETA e detalhada dos endpoints + exemplos |
| **API_EXAMPLES.md** | Quer ver requests/responses REAIS com exemplos práticos |
| **PROMPT_RAPIDO.txt** | Quer COPIAR E COLAR direto no ChatGPT/Claude/Copilot |

---

## 🚀 QUICK START (3 passos)

### 1️⃣ Escolha seu fluxo:

**Opção A - Gerar código com IA:**
1. Abra `PROMPT_RAPIDO.txt`
2. Edite as linhas `[ESPECIFIQUE: ...]` com seu stack (React, Vue, etc.)
3. Copie TUDO e cole no ChatGPT/Claude/Copilot
4. Ele vai gerar componentes prontos para você!

**Opção B - Implementar manualmente:**
1. Abra `API_EXAMPLES.md` para ver requests/responses reais
2. Copie as interfaces TypeScript
3. Implemente as funções fetch
4. Crie os componentes visuais

---

### 2️⃣ Endpoints que você vai usar:

```
GET  /chat/subjects              → Lista assuntos únicos
GET  /chat/search?subject=X      → Busca memórias por assunto
GET  /chat/memories              → Lista TODAS as memórias
POST /chat                       → Faz nova pergunta
```

**Base URL:** `http://localhost:8080`

---

### 3️⃣ Estrutura básica:

```javascript
// 1. Buscar assuntos para autocomplete
const subjects = await fetch('http://localhost:8080/chat/subjects')
  .then(r => r.json());

// 2. Buscar memórias sobre "java"
const memories = await fetch('http://localhost:8080/chat/search?subject=java')
  .then(r => r.json());

// 3. Fazer nova pergunta
const response = await fetch('http://localhost:8080/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    subject: 'java',
    question: 'O que é herança?'
  })
}).then(r => r.json());

console.log(response.answer);
```

---

## 📋 TIPOS TYPESCRIPT (copie no seu projeto)

```typescript
interface MemoryResponse {
  id: number;
  subject: string;
  question: string;
  answer: string;
  createdAt: string; // ISO-8601: "2026-04-25T23:10:00"
}

interface ChatRequest {
  subject: string;
  question: string;
}

interface ChatResponse {
  answer: string;
}
```

---

## 🎨 COMPONENTES SUGERIDOS

### 1. SearchBar com Autocomplete
- Input de busca
- Dropdown com assuntos (GET /chat/subjects)
- Ao selecionar, dispara busca (GET /chat/search)

### 2. MemoryList
- Exibe array de memórias
- Cada item: question, answer, data formatada
- Estados: loading, erro, vazio

### 3. NewQuestionModal
- Formulário: subject (autocomplete) + question (textarea)
- Envia POST /chat
- Exibe resposta

### 4. HistoryPage
- Lista completa (GET /chat/memories)
- Filtro local por assunto/data
- Paginação

---

## 🧪 COMO TESTAR

### **Backend deve estar rodando:**
```powershell
.\mvnw.cmd spring-boot:run
```

### **Teste rápido no navegador:**
```javascript
// Abra DevTools (F12) > Console
fetch('http://localhost:8080/chat/subjects')
  .then(r => r.json())
  .then(console.log)
```

Deve retornar:
```json
["gemini", "java", "python", "spring boot"]
```

---

## 📚 DOCUMENTAÇÃO COMPLETA

### `PROMPT_FRONTEND.md`
**O QUE TEM:**
- Explicação detalhada de cada endpoint
- Tipos TypeScript completos
- Exemplos de código JavaScript/fetch
- Casos de uso (autocomplete, histórico, dashboard)
- Tratamento de erros
- Formatação de datas
- Checklist de implementação

**QUANDO USAR:**
- Primeira vez implementando
- Quer entender todos os detalhes
- Precisa de referência completa

---

### `API_EXAMPLES.md`
**O QUE TEM:**
- Requests/responses REAIS com dados de exemplo
- Exemplos cURL e fetch lado a lado
- Dados de mock para testes
- Fluxo completo de uso (passo a passo)
- Formatação de datas com date-fns

**QUANDO USAR:**
- Quer copiar/colar código rapidamente
- Precisa ver exemplos reais de JSON
- Está debugando e quer comparar respostas

---

### `PROMPT_RAPIDO.txt`
**O QUE TEM:**
- Prompt de 1 página para copiar no ChatGPT/Claude
- Resume tudo em formato otimizado para IA
- Gera código completo automaticamente

**QUANDO USAR:**
- Quer gerar componentes com IA
- Tem pressa e quer código pronto
- Prefere ajustar código gerado do que escrever do zero

---

## ⚡ FLUXO RECOMENDADO

```
1. Leia PROMPT_FRONTEND.md (10 min)
   ↓
2. Copie as interfaces TypeScript
   ↓
3. Veja exemplos práticos em API_EXAMPLES.md
   ↓
4. [OPÇÃO A] Implemente manualmente
   OU
   [OPÇÃO B] Use PROMPT_RAPIDO.txt no ChatGPT
   ↓
5. Teste no navegador
   ↓
6. Ajuste estilos e UX
```

---

## 🎯 EXEMPLO REAL DE USO

### Cenário: Criar página de busca

**1. Backend (já está pronto):**
- Endpoints funcionando ✅
- Dados salvos no SQLite ✅

**2. Frontend (você vai criar):**
```jsx
// Exemplo React + Tailwind

function SearchPage() {
  const [subjects, setSubjects] = useState([]);
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(false);
  
  // Carregar assuntos ao montar
  useEffect(() => {
    fetch('http://localhost:8080/chat/subjects')
      .then(r => r.json())
      .then(setSubjects);
  }, []);
  
  // Buscar quando usuário seleciona assunto
  const handleSearch = async (subject) => {
    setLoading(true);
    const memories = await fetch(
      `http://localhost:8080/chat/search?subject=${subject}`
    ).then(r => r.json());
    setResults(memories);
    setLoading(false);
  };
  
  return (
    <div>
      <Autocomplete 
        options={subjects} 
        onSelect={handleSearch} 
      />
      
      {loading && <Spinner />}
      
      {results.map(memory => (
        <MemoryCard key={memory.id} {...memory} />
      ))}
    </div>
  );
}
```

**3. Testar:**
- Digite "java" → vê memórias sobre Java
- Digite "python" → vê memórias sobre Python

---

## ✅ CHECKLIST

- [ ] Li `PROMPT_FRONTEND.md` para entender os endpoints
- [ ] Copiei as interfaces TypeScript
- [ ] Decidi: implementar manual OU gerar com IA?
- [ ] Backend está rodando (localhost:8080)
- [ ] Testei GET /chat/subjects no navegador
- [ ] Criei componentes de busca
- [ ] Criei componente de listagem de memórias
- [ ] Adicionei tratamento de erros
- [ ] Adicionei estados de loading
- [ ] Formatei datas em pt-BR
- [ ] Testei fluxo completo

---

## 🆘 PROBLEMAS COMUNS

### "CORS error ao fazer fetch"
**Solução:** Backend já está configurado com CORS aberto. Certifique-se que está acessando `http://localhost:8080` (não `https`).

### "Retorna array vazio"
**Solução:** Banco pode estar vazio. Faça um POST /chat primeiro para criar memórias.

### "Datas aparecem estranhas"
**Solução:** Use o código de formatação do `API_EXAMPLES.md` seção "Formatação de Datas".

---

## 🎉 PRONTO!

Você tem tudo que precisa para integrar o frontend:

📄 **PROMPT_FRONTEND.md** → Documentação completa  
📋 **API_EXAMPLES.md** → Exemplos práticos  
⚡ **PROMPT_RAPIDO.txt** → Gerar código com IA  

**Escolha o arquivo que melhor se adequa ao seu estilo de desenvolvimento e comece!** 🚀

---

**Dúvidas?** Consulte os arquivos na ordem:
1. PROMPT_RAPIDO.txt (se quer rapidez)
2. API_EXAMPLES.md (se quer exemplos)
3. PROMPT_FRONTEND.md (se quer detalhes)

