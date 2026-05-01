# ⚡ 503 AINDA? EXECUTE ISSO AGORA!

## 🔍 **DIAGNÓSTICO EM 30 SEGUNDOS**

```powershell
.\diagnostico-gemini.ps1
```

**Vai testar:**
✅ Chave API válida?  
✅ Gemini responde?  
✅ Quota ok?

---

## 📊 **RESULTADOS POSSÍVEIS**

### **Cenário A: TODOS os testes passaram ✅**
→ Problema no código Spring  
→ Reinicie app e veja logs

### **Cenário B: Teste 2 ou 3 FALHOU ❌**
→ Problema na API Gemini  
→ Quota excedida ou chave inválida  
→ Aguarde 1 min ou gere nova chave

---

## 🚀 **APÓS DIAGNÓSTICO**

```powershell
# 1. Pare app antiga
Stop-Process -Name "java" -Force

# 2. Inicie nova (timeout agora é 60s)
.\mvnw.cmd spring-boot:run

# 3. Teste (em OUTRA janela)
$body = '{"subject":"teste","question":"oi"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json" -TimeoutSec 90
```

---

## 📋 **ME MOSTRE**

Cole resultado do diagnóstico aqui!

---

**EXECUTE `.\diagnostico-gemini.ps1` AGORA!** 🎯

