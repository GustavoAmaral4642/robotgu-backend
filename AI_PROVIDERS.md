# 🤖 Configuração de Provedores de IA

Este projeto suporta **múltiplos provedores de IA** sem alterar código. Basta trocar a configuração!

---

## 📋 Provedores disponíveis

| Provedor | Status | Custo | Configuração |
|----------|--------|-------|--------------|
| **Gemini** | ✅ Implementado | 🆓 **GRÁTIS** | `ai.provider=gemini` |
| **OpenAI** | ✅ Implementado | 💰 Pago | `ai.provider=openai` |
| **Claude** | ⏳ Futuro | 💰 Pago | - |

---

## 🚀 Como usar o Gemini (GRÁTIS)

### 1. Obter chave da API

Acesse: **https://aistudio.google.com/apikey**

1. Faça login com sua conta Google
2. Clique em **"Create API key"**
3. Copie a chave gerada (formato: `AIza...`)

### 2. Configurar no projeto

Edite `src/main/resources/application.properties`:

```properties
# Escolha o provedor
ai.provider=gemini

# Cole sua chave aqui
gemini.api.key=AIzaSyC...sua_chave_real_aqui...

# Escolha o modelo
gemini.model=gemini-1.5-flash
```

### 3. Rodar a aplicação

```powershell
.\mvnw.cmd spring-boot:run
```

### 4. Testar

```json
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é uma interface em Java?"
}
```

---

## 🔄 Como usar o OpenAI (PAGO)

### 1. Obter chave da API

Acesse: **https://platform.openai.com/api-keys**

1. Adicione crédito na conta (mínimo $5)
2. Crie uma API key
3. Copie a chave (formato: `sk-proj-...`)

### 2. Configurar no projeto

```properties
# Escolha o provedor
ai.provider=openai

# Cole sua chave aqui
openai.api.key=sk-proj-...sua_chave_real_aqui...
```

### 3. Rodar normalmente

```powershell
.\mvnw.cmd spring-boot:run
```

---

## 📊 Comparação de modelos

### Gemini (Google)

| Modelo | Velocidade | Contexto | Uso recomendado |
|--------|------------|----------|-----------------|
| `gemini-1.5-flash` | ⚡ Rápido | 1M tokens | Chat, respostas curtas |
| `gemini-1.5-pro` | 🐢 Lento | 2M tokens | Análises longas, raciocínio |

### OpenAI

| Modelo | Velocidade | Contexto | Custo |
|--------|------------|----------|-------|
| `gpt-4.1-mini` | ⚡ Rápido | 128k tokens | $0.15/1M tokens |
| `gpt-4o` | 🐢 Lento | 128k tokens | $5.00/1M tokens |

---

## 🔒 Segurança

⚠️ **NUNCA commite suas chaves de API no Git!**

### Opção 1: Usar variáveis de ambiente

```properties
# application.properties
gemini.api.key=${GEMINI_API_KEY}
openai.api.key=${OPENAI_API_KEY}
```

```powershell
# Rodar com variável de ambiente
$env:GEMINI_API_KEY="AIza..."; .\mvnw.cmd spring-boot:run
```

### Opção 2: Arquivo `.env` (gitignored)

Crie `.env` na raiz do projeto:

```env
GEMINI_API_KEY=AIza...
OPENAI_API_KEY=sk-proj-...
```

Adicione no `.gitignore`:

```
.env
application-local.properties
```

---

## 🏗️ Arquitetura

A aplicação usa **Hexagonal Architecture** com portas e adaptadores:

```
domain/
  AIClient.java          ← Interface (porta)

infrastructure/
  gemini/
    GeminiClient.java    ← Adaptador Gemini
  openai/
    OpenAiClient.java    ← Adaptador OpenAI

interfaces/rest/
  ChatController.java    ← Usa AIClient (abstração)
```

**Benefícios:**
- ✅ Troca fácil entre provedores
- ✅ Sem mudança de código
- ✅ Testável (pode mockar AIClient)
- ✅ Extensível (fácil adicionar Claude, etc.)

---

## 🎯 Quotas e limites

### Gemini Free Tier

| Limite | Valor |
|--------|-------|
| Requisições/minuto | 15 |
| Requisições/dia | 1.500 |
| Tokens/requisição | 1M (entrada) + 8k (saída) |

**Suficiente para:**
- ✅ Desenvolvimento local
- ✅ Testes e experimentos
- ✅ Protótipos e demos
- ⚠️ Produção pequena (< 1500 usuários/dia)

### OpenAI Pay-as-you-go

| Modelo | Input | Output |
|--------|-------|--------|
| gpt-4.1-mini | $0.15/1M tokens | $0.60/1M tokens |
| gpt-4o | $5.00/1M tokens | $15.00/1M tokens |

---

## 🛠️ Troubleshooting

### Erro 401 Unauthorized

```
Causa: API key inválida ou expirada
Solução: Gere nova chave e cole no application.properties
```

### Erro 429 Quota exceeded (OpenAI)

```
Causa: Sem crédito na conta OpenAI
Solução: Adicione crédito em https://platform.openai.com/settings/organization/billing
```

### Erro 429 Resource exhausted (Gemini)

```
Causa: Excedeu 15 req/min ou 1500 req/dia
Solução: Aguarde 1 minuto ou use cache para reduzir requisições
```

### Bean creation error

```
Causa: Faltou configurar ai.provider
Solução: Adicione ai.provider=gemini ou ai.provider=openai
```

---

## 🔮 Roadmap

- [x] Suporte OpenAI
- [x] Suporte Gemini
- [ ] Suporte Claude (Anthropic)
- [ ] Cache de respostas
- [ ] Rate limiting
- [ ] Fallback automático (se um falhar, tenta outro)
- [ ] Streaming de respostas
- [ ] Múltiplos modelos simultâneos

---

## 📚 Links úteis

- **Gemini API Docs**: https://ai.google.dev/api/rest
- **OpenAI API Docs**: https://platform.openai.com/docs/api-reference
- **Google AI Studio**: https://aistudio.google.com/
- **OpenAI Pricing**: https://openai.com/api/pricing/

