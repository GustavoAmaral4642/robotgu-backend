# 🚀 Guia Rápido - Obter Chave Gemini (2 minutos)

## 1️⃣ Acesse o Google AI Studio
👉 **https://aistudio.google.com/apikey**

## 2️⃣ Faça login
- Use sua conta Google pessoal (Gmail)

## 3️⃣ Criar API Key
1. Clique em **"Create API key"**
2. Escolha **"Create API key in new project"** (ou escolha um projeto existente)
3. Copie a chave gerada (formato: `AIza...`)

## 4️⃣ Cole no projeto
Edite: `src/main/resources/application.properties`

```properties
ai.provider=gemini
gemini.api.key=AIzaSyC_COLE_SUA_CHAVE_AQUI_
gemini.model=gemini-2.5-flash
```

## 5️⃣ Rode a aplicação
```powershell
.\mvnw.cmd spring-boot:run
```

## 6️⃣ Teste no Postman (ou use o script)
```powershell
# Opção 1: Script de teste automático
.\test-gemini.ps1

# Opção 2: Postman/curl
```

```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

---

## ⚡ É grátis?

✅ **SIM!** Gemini é 100% gratuito com limites generosos:
- **15 requisições/minuto**
- **1.500 requisições/dia**
- Suficiente para desenvolvimento e testes

---

## 🆕 Modelos disponíveis em 2026

| Modelo | Velocidade | Contexto | Uso |
|--------|------------|----------|-----|
| `gemini-2.5-flash` | ⚡ Rápido | 1M tokens | Chat rápido (RECOMENDADO) |
| `gemini-2.5-pro` | 🐢 Lento | 2M tokens | Análise profunda |
| `gemini-2.0-flash` | ⚡ Rápido | 1M tokens | Versão anterior |

---

## 🔄 Como trocar para OpenAI depois?

Basta mudar uma linha no `application.properties`:

```properties
ai.provider=openai
openai.api.key=sk-proj-SUA_CHAVE_OPENAI
```

O código continua o mesmo! 🎯

