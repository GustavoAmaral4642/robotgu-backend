# ✅ SUBJECT AUTOMÁTICO IMPLEMENTADO!

## 🎯 O que foi feito

Implementado **detecção automática de assunto** pela IA quando o campo `subject` vier vazio ou nulo.

---

## 🚀 COMO FUNCIONA

### **Cenário 1: Subject preenchido (comportamento atual)**

```json
POST /chat
{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

**Resultado:**
- ✅ Usa "java" como subject
- ✅ Busca contexto de conversas sobre "java"
- ✅ Salva com subject = "java"

---

### **Cenário 2: Subject vazio (NOVO! ⭐)**

```json
POST /chat
{
  "subject": "",
  "question": "Como usar hooks no React?"
}
```

**O que acontece:**

1. **Backend detecta** subject vazio
2. **Adiciona instrução** no prompt para IA classificar
3. **IA responde** com formato especial:
   ```
   ASSUNTO: react hooks
   
   RESPOSTA:
   ## Hooks no React
   Hooks são funções que permitem...
   ```
4. **Backend extrai** "react hooks" da resposta
5. **Remove** a parte "ASSUNTO:" antes de retornar ao frontend
6. **Salva** com subject = "react hooks"
7. **Frontend recebe** apenas a resposta em Markdown

---

## 📊 EXEMPLOS PRÁTICOS

### **Exemplo 1:**

**Request:**
```json
{
  "subject": "",
  "question": "Qual a diferença entre var, let e const em JavaScript?"
}
```

**IA classifica como:**
```
ASSUNTO: javascript variáveis var let const
```

**Salvo no banco:**
```sql
subject: "javascript variáveis var let const"
question: "Qual a diferença entre var, let e const..."
answer: "## Diferença entre var, let e const..."
```

---

### **Exemplo 2:**

**Request:**
```json
{
  "subject": "",
  "question": "Como configurar Spring Security com JWT?"
}
```

**IA classifica como:**
```
ASSUNTO: spring security jwt autenticação
```

**Salvo no banco:**
```sql
subject: "spring security jwt autenticação"
```

---

### **Exemplo 3:**

**Request:**
```json
{
  "subject": "",
  "question": "Explique o padrão Singleton"
}
```

**IA classifica como:**
```
ASSUNTO: design patterns singleton
```

---

## 🎨 LIMITES E REGRAS

| Aspecto | Configuração |
|---------|--------------|
| **Máximo de palavras** | 10 palavras |
| **Formato** | Minúsculas |
| **Descrição** | Descritivo e específico |
| **Fallback** | "geral" (se falhar extração) |

**Exemplos válidos:**
- ✅ "java polimorfismo orientação a objetos"
- ✅ "spring boot rest api"
- ✅ "react hooks usestate useeffect"
- ✅ "comparação entre java e python"

**Exemplos que a IA evita:**
- ❌ "programação" (muito genérico)
- ❌ "JAVA" (usa minúsculas)
- ❌ "java-spring-boot-api-rest-microservices-cloud" (muito longo)

---

## 🔍 FLUXO TÉCNICO DETALHADO

### **1. Detecção**
```java
boolean needsSubjectSuggestion = subject == null || subject.isBlank();
```

### **2. Prompt condicional**

**Se subject vazio:**
```
INSTRUÇÕES: 
1. Classifique esta pergunta em um assunto (máximo 10 palavras, minúsculas, descritivo).
2. Responda a pergunta em formato Markdown bem estruturado.

FORMATO DA RESPOSTA:
ASSUNTO: <seu assunto aqui>

RESPOSTA:
<sua resposta em markdown aqui>
```

**Se subject preenchido:**
```
INSTRUÇÕES: Responda SEMPRE em formato Markdown bem estruturado...
(sem pedido de classificação)
```

### **3. Extração com Regex**
```java
Pattern pattern = Pattern.compile(
    "ASSUNTO:\\s*(.+?)(?=\\n\\s*\\n|\\n\\s*RESPOSTA:)", 
    Pattern.CASE_INSENSITIVE | Pattern.DOTALL
);
Matcher matcher = pattern.matcher(answer);

if (matcher.find()) {
    subject = matcher.group(1).trim();
    // Remove "ASSUNTO:" da resposta antes de retornar
}
```

### **4. Limpeza da resposta**
```java
// Remove linha "ASSUNTO: ..."
answer = answer.replaceFirst("(?i)ASSUNTO:\\s*.+?(?=\\n)", "");

// Remove marcador "RESPOSTA:" se existir
answer = answer.replaceFirst("(?i)^\\s*RESPOSTA:\\s*", "");
```

### **5. Salvamento**
```java
Memory memory = Memory.builder()
    .subject(subject)  // IA sugeriu ou usuário preencheu
    .question(request.question())
    .answer(answer)    // Já limpo, sem "ASSUNTO:"
    .build();
```

---

## 🧪 TESTANDO

### **Teste 1: Subject automático**

```powershell
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"","question":"Como funciona async/await em JavaScript?"}'
```

**Log esperado:**
```
Recebendo pergunta sobre '': Como funciona async/await... [Auto-subject: true]
Memórias encontradas: 0 (contexto isolado)
Chamando IA...
Resposta recebida da IA.
IA sugeriu assunto: 'javascript async await promises'
Memória salva com sucesso com subject 'javascript async await promises'
```

---

### **Teste 2: Subject manual (comportamento antigo)**

```powershell
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"java","question":"O que é herança?"}'
```

**Log esperado:**
```
Recebendo pergunta sobre 'java': O que é herança? [Auto-subject: false]
Memórias encontradas: 3 (contexto isolado)
Chamando IA...
Memória salva com sucesso com subject 'java'
```

---

## 📊 COMPARAÇÃO

| Campo subject | Comportamento |
|---------------|---------------|
| `"java"` | Usa "java", busca contexto de "java" |
| `""` (vazio) | IA sugere, não busca contexto (primeira vez) |
| `null` | IA sugere, não busca contexto (primeira vez) |
| `"  "` (espaços) | IA sugere, não busca contexto (primeira vez) |

---

## 💡 VANTAGENS

### ✅ **UX melhor**
- Usuário não precisa pensar em categorias
- Menos fricção ao fazer perguntas
- Mais natural (como conversa)

### ✅ **Organização automática**
- IA categoriza melhor que usuário médio
- Assuntos consistentes
- Descrições úteis (até 10 palavras)

### ✅ **Zero custo extra**
- Usa mesma chamada de IA
- Nenhuma API extra
- Implementação leve

### ✅ **Flexibilidade**
- Frontend pode deixar subject opcional
- Ou fornecer autocomplete + opção "detectar automaticamente"
- Melhor dos dois mundos

---

## 🎨 FRONTEND - COMO ADAPTAR

### **Opção 1: Subject opcional**

```jsx
<input
  value={subject}
  onChange={e => setSubject(e.target.value)}
  placeholder="Assunto (deixe vazio para detecção automática)"
/>
```

### **Opção 2: Checkbox "auto"**

```jsx
const [autoDetect, setAutoDetect] = useState(false);

<label>
  <input
    type="checkbox"
    checked={autoDetect}
    onChange={e => setAutoDetect(e.target.checked)}
  />
  Detectar assunto automaticamente
</label>

// No submit:
const finalSubject = autoDetect ? "" : subject;
fetch('/chat', { 
  body: JSON.stringify({ subject: finalSubject, question }) 
});
```

### **Opção 3: Botão "Sugerir assunto"**

```jsx
<input value={subject} onChange={e => setSubject(e.target.value)} />
<button onClick={() => setSubject("")}>
  ✨ Detectar automaticamente
</button>
```

---

## ⚠️ OBSERVAÇÕES IMPORTANTES

### **1. Contexto na primeira pergunta**
Quando subject está vazio, **não busca contexto** (pois não sabe o assunto ainda).

Na **segunda pergunta sobre o mesmo assunto**:
- Se usuário enviar subject vazio novamente → IA vai sugerir
- Se usuário enviar o subject que IA sugeriu antes → busca contexto!

**Exemplo:**
```
Pergunta 1: subject="" → IA sugere "react hooks" → salva
Pergunta 2: subject="react hooks" → busca contexto da pergunta 1 ✅
```

### **2. Fallback para "geral"**
Se por algum motivo a IA não retornar no formato esperado, usa "geral":
```java
} else {
    subject = "geral";
    log.warn("Não foi possível extrair assunto, usando 'geral'");
}
```

### **3. Logs detalhados**
O sistema loga tudo para debug:
```
[Auto-subject: true]    ← Detectou que precisa sugerir
IA sugeriu assunto: 'X' ← Subject extraído
Memória salva com subject 'X' ← Confirmação
```

---

## 📋 FORMATO DE RESPOSTA DA IA

**Exemplo completo da resposta da IA (antes da limpeza):**

```markdown
ASSUNTO: react hooks usestate useeffect

RESPOSTA:
## Hooks no React

Hooks são funções especiais que permitem usar estado e outros recursos do React...

### Hooks principais:

1. **useState** - Gerencia estado local
2. **useEffect** - Gerencia efeitos colaterais

### Exemplo:

```javascript
import { useState } from 'react';

function Counter() {
  const [count, setCount] = useState(0);
  
  return (
    <button onClick={() => setCount(count + 1)}>
      Contador: {count}
    </button>
  );
}
```
```

**Depois da limpeza (enviado ao frontend):**

```markdown
## Hooks no React

Hooks são funções especiais que permitem usar estado e outros recursos do React...

### Hooks principais:

1. **useState** - Gerencia estado local
2. **useEffect** - Gerencia efeitos colaterais

### Exemplo:

```javascript
import { useState } from 'react';

function Counter() {
  const [count, setCount] = useState(0);
  
  return (
    <button onClick={() => setCount(count + 1)}>
      Contador: {count}
    </button>
  );
}
```
```

**Frontend recebe** apenas a resposta limpa em Markdown, sem saber que houve classificação! ✨

---

## ✅ RESUMO

**O QUE MUDOU:**
- ✅ Detecta quando subject está vazio
- ✅ Pede para IA classificar (até 10 palavras)
- ✅ Extrai subject da resposta
- ✅ Limpa resposta antes de retornar
- ✅ Salva com subject sugerido pela IA
- ✅ Fallback para "geral" se falhar

**O QUE NÃO MUDOU:**
- ✅ Frontend continua enviando/recebendo igual
- ✅ Endpoints continuam iguais
- ✅ Response continua sendo só o answer
- ✅ Backward compatible 100%

**BENEFÍCIO:**
- 🎯 UX melhor (subject opcional)
- 🤖 Classificação inteligente pela IA
- 📊 Até 10 palavras (descritivo)
- 💰 Zero custo extra

---

## 🚀 PRONTO PARA USAR!

```powershell
# Reiniciar aplicação
.\mvnw.cmd spring-boot:run

# Testar sem subject
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"","question":"Como criar um componente React?"}'

# IA vai sugerir algo como: "react componentes jsx"
```

**Agora o campo subject é OPCIONAL no frontend!** ✨

