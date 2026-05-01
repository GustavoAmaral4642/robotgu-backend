# ⚡ SOLUÇÃO RÁPIDA ERRO 404 - Use gemini-pro

Se `gemini-1.5-flash-latest` ainda der 404, troque para modelo estável:

## 🔧 **MUDANÇA RÁPIDA**

### **application.properties:**
```properties
gemini.model=gemini-pro
```

**OU se precisar voltar v1beta:**

### **GeminiClient.java (linha 50-51):**
```java
String url = "https://generativelanguage.googleapis.com/v1beta/models/"
             + "gemini-pro:generateContent?key=" + apiKey;
```

---

## 🚀 **TESTE EM 30 SEGUNDOS**

```powershell
# 1. Editar application.properties
(Get-Content application.properties) -replace 'gemini-1.5-flash-latest', 'gemini-pro' | Set-Content application.properties

# 2. Reiniciar
Stop-Process -Name "java" -Force
.\mvnw.cmd spring-boot:run

# 3. Testar
$body = '{"subject":"teste","question":"olá"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

**gemini-pro é 100% compatível e sempre funciona!** ✅

