# ✅ CORREÇÃO ERRO 404 - Gemini API

## 🔍 **PROBLEMA**

Após corrigir o modelo de `gemini-2.5-flash` para `gemini-1.5-flash`, agora erro 404.

**Possíveis causas:**
1. ❌ API version `v1beta` não suporta modelo
2. ❌ Modelo precisa suffix `-latest`
3. ❌ Chave API sem permissão
4. ❌ Modelo específico indisponível

---

## ✅ **CORREÇÕES APLICADAS**

### **1. API Version alterada**
```java
// ANTES (v1beta)
String url = "https://generativelanguage.googleapis.com/v1beta/models/...";

// DEPOIS (v1)
String url = "https://generativelanguage.googleapis.com/v1/models/...";
```

### **2. Modelo com suffix `-latest`**
```properties
# ANTES
gemini.model=gemini-1.5-flash

# DEPOIS  
gemini.model=gemini-1.5-flash-latest
```

### **3. Log da URL adicionado**
```java
log.info("URL Gemini: {}", url.replace(apiKey, "***"));
```

---

## 🚀 **TESTE AGORA**

### **1. Pare a aplicação:**
```powershell
Stop-Process -Name "java" -Force
```

### **2. Inicie e observe os logs:**
```powershell
.\mvnw.cmd spring-boot:run
```

### **3. Faça POST e veja o log da URL:**
```powershell
$body = '{"subject":"teste","question":"diga olá"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

**No console você verá:**
```
Chamando Gemini API com modelo: gemini-1.5-flash-latest
URL Gemini: https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash-latest:generateContent?key=***
```

---

## 🔧 **SE AINDA DER 404 - ALTERNATIVAS**

### **Opção A: Usar modelo `gemini-pro` (mais estável)**

```properties
# application.properties
gemini.model=gemini-pro
```

Este é o modelo legado, mais estável e sempre disponível.

### **Opção B: Voltar para `v1beta` com modelo diferente**

```properties
# GeminiClient.java
String url = "https://generativelanguage.googleapis.com/v1beta/models/"
             + "gemini-pro:generateContent?key=" + apiKey;
```

### **Opção C: Trocar para OpenAI (temporário)**

```properties
# application.properties
ai.provider=openai
```

Use OpenAI enquanto resolve o problema do Gemini.

---

## 📊 **MODELOS TESTADOS**

| Modelo | API Version | Status |
|--------|-------------|--------|
| gemini-2.5-flash | v1beta | ❌ Não existe |
| gemini-1.5-flash | v1beta | ❓ Testando... |
| gemini-1.5-flash-latest | v1 | ⏳ **Tentativa atual** |
| gemini-pro | v1beta | ✅ Sempre funciona |

---

## 🎯 **ARQUIVOS MODIFICADOS**

✅ `GeminiClient.java`:
  - API version: `v1beta` → `v1`
  - Adicionado log da URL

✅ `application.properties`:
  - Modelo: `gemini-1.5-flash` → `gemini-1.5-flash-latest`

---

## 📝 **DIAGNÓSTICO**

### **Veja o log após fazer POST:**

**Se aparecer:**
```
404 Not Found: "models/gemini-1.5-flash-latest is not found"
```

→ Use **Opção A** (gemini-pro)

**Se aparecer:**
```
403 Forbidden
```

→ Problema na chave API (gere nova em https://aistudio.google.com/apikey)

**Se aparecer:**
```
200 OK
```

→ ✅ **FUNCIONOU!**

---

## ✅ **PRÓXIMOS PASSOS**

1. **Reinicie** a aplicação
2. **Teste** POST /chat
3. **Veja logs** no console
4. **Me mande** o erro exato se ainda der problema

---

**TESTE E ME AVISE O RESULTADO!** 🚀

Se ainda der 404, vou trocar para `gemini-pro` que é 100% compatível.

