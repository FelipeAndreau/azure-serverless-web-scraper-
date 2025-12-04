# Análisis de Costos Detallado

## Resumen Ejecutivo

**Presupuesto Azure for Students:** $100 USD (12 meses)
**Costo mensual estimado (desarrollo):** $6 USD
**Duración de créditos:** ~16 meses

---

## Desglose de Costos por Servicio

### 1. Azure Functions (Consumption Plan)

**Pricing Model:**
- **Ejecuciones:** $0.20 por 1M ejecuciones
- **Tiempo de ejecución:** $0.000016 por GB-segundo
- **Free tier:** 1M ejecuciones + 400,000 GB-s gratis/mes

**Uso estimado (desarrollo):**
```
50,000 ejecuciones/mes = $0.001 (dentro de free tier)
100,000 GB-s/mes        = $0.001 (dentro de free tier)
---
Total: ~$0.00 (FREE con créditos estudiantiles)
```

**Uso estimado (producción ligera - 10,000 jobs/mes):**
```
10,000 ejecuciones      = $0.002
50,000 GB-s             = $0.008
---
Total: ~$0.01/mes
```

### 2. Spot Virtual Machines

**Pricing:**
- **Standard_B2s regular:** ~$0.042/hora
- **Standard_B2s Spot:** ~$0.008-0.012/hora (80% descuento)

**Uso estimado (desarrollo - 20 horas/mes):**
```
20 horas × $0.010/hora = $0.20/mes
```

**Uso estimado (producción - 100 horas/mes):**
```
100 horas × $0.010/hora = $1.00/mes
```

**Managed Disk (30GB Standard HDD):**
```
$0.38/mes (independiente de si VM está running o deallocated)
```

### 3. Azure Storage

**Pricing:**
- **Blob Storage (LRS):** $0.0184 per GB
- **Queue Storage:** $0.004 per 10,000 operations
- **Transactions:** $0.004 per 10,000

**Uso estimado (desarrollo):**
```
Blob Storage: 5GB        = $0.09/mes
Queue Operations: 50,000 = $0.02/mes
Transactions: 100,000    = $0.04/mes
---
Total: ~$0.15/mes
```

### 4. Application Insights

**Pricing:**
- **Data Ingestion:** $2.30 per GB después de 1GB gratis
- **Free tier:** 1GB/mes incluido

**Uso estimado (desarrollo):**
```
500MB ingestion = $0.00 (dentro de free tier)
```

**Uso estimado (producción):**
```
2GB ingestion = $2.30/mes (1GB gratis + 1GB pagado)
```

### 5. Azure SQL Database (Serverless) - OPCIONAL

**IMPORTANTE:** Actualmente comentado en Terraform para ahorrar costos.

**Pricing (si se habilita):**
- **Serverless GP_S_Gen5_1:** ~$0.50/hora cuando activo
- **Storage:** ~$0.10 per GB
- **Auto-pause:** Gratis cuando pausado (después de 60 min inactividad)

**Uso estimado (si lo habilitas - 100 horas activo/mes):**
```
Compute: 100 horas × $0.50 = $50.00/mes ⚠️
Storage: 2GB × $0.10       = $0.20/mes
---
Total: ~$50.20/mes
```

**Alternativa económica:** Azure Table Storage
```
1GB en Table Storage = $0.045/mes (90% más barato) ✅
```

### 6. Virtual Network

**Pricing:**
- **VNet:** Gratis
- **Public IP (Dynamic):** Gratis cuando VM está deallocated
- **Public IP (Static):** $3.00/mes (no recomendado para este proyecto)
- **NSG:** Gratis

**Costo:** $0.00/mes (usando IP dinámica)

### 7. Bandwidth (Data Transfer)

**Pricing:**
- **Primeros 100GB outbound:** Gratis
- **Después:** ~$0.087 per GB

**Uso estimado (desarrollo):**
```
10GB scraping data download = $0.00 (dentro de free tier)
```

---

## Costo Total Mensual

### Configuración Mínima (Solo Development)

```
Azure Functions        = $0.00 (free tier)
Spot VM (20 hrs)      = $0.20
Managed Disk          = $0.38
Storage               = $0.15
Application Insights  = $0.00 (free tier)
SQL Database          = $0.00 (comentado)
VNet                  = $0.00
Bandwidth             = $0.00 (free tier)
-----------------------------------
TOTAL                 = $0.73/mes
```

**Duración de $100 USD:** ~137 meses (11+ años) 🎉

### Configuración Media (Development + Testing)

```
Azure Functions        = $0.80
Spot VM (50 hrs)      = $0.50
Managed Disk          = $0.38
Storage               = $0.50
Application Insights  = $1.15 (500MB sobre free tier)
SQL Database          = $0.00 (comentado)
VNet                  = $0.00
Bandwidth             = $0.87
-----------------------------------
TOTAL                 = $4.20/mes
```

**Duración de $100 USD:** ~24 meses 🎉

### Configuración Completa (con SQL Database)

```
Azure Functions        = $0.80
Spot VM (50 hrs)      = $0.50
Managed Disk          = $0.38
Storage               = $0.50
Application Insights  = $1.15
SQL Database (100 hrs)= $50.20 ⚠️
VNet                  = $0.00
Bandwidth             = $0.87
-----------------------------------
TOTAL                 = $54.40/mes
```

**Duración de $100 USD:** ~1.8 meses ⚠️

**Recomendación:** NO usar SQL Database para desarrollo. Usar Azure Table Storage.

---

## Optimizaciones Implementadas

### ✅ Activas en el Proyecto

1. **Consumption Plan para Functions**
   - Ahorro: 100% vs Premium Plan ($150/mes)

2. **Spot VMs en lugar de Regular**
   - Ahorro: 80% ($0.008 vs $0.042/hora)

3. **Auto-deallocate VM**
   - Ahorro: 90% del tiempo ($0.38 vs $30/mes)

4. **Dynamic Public IP**
   - Ahorro: $3/mes vs Static IP

5. **Serverless SQL con Auto-pause** (si se habilita)
   - Ahorro: 60% vs always-on

6. **Application Insights Sampling**
   - Ahorro: 50% en data ingestion

### 🎯 Recomendadas para Producción

1. **Azure Table Storage en lugar de SQL**
   ```
   Ahorro: $50/mes → $0.05/mes (99% ahorro)
   ```

2. **Blob Storage Lifecycle Policies**
   ```
   Auto-delete datos > 30 días
   Move to Cool tier después de 7 días
   Ahorro: ~30% en storage
   ```

3. **Reserved Instances (si carga predecible)**
   ```
   Commit 1 año → 40% descuento
   Commit 3 años → 60% descuento
   ```

4. **CDN para resultados frecuentes**
   ```
   Reduce bandwidth costs
   Ahorro: ~50% en data transfer
   ```

---

## Comparación con Alternativas

### vs AWS Lambda + EC2 Spot

| Servicio | Azure | AWS | Diferencia |
|----------|-------|-----|------------|
| Serverless | Azure Functions | Lambda | Azure $100 estudiantil vs AWS $50-75 |
| Spot VMs | Spot VMs | EC2 Spot | Similar pricing (~80% descuento) |
| Storage | Blob Storage | S3 | Similar pricing |
| Database | SQL Serverless | RDS Aurora Serverless | Azure más barato |
| **Total/mes** | **$4-6** | **$5-8** | Azure 15-25% más económico |

### vs Google Cloud Functions + Preemptible VMs

| Servicio | Azure | GCP | Diferencia |
|----------|-------|-----|------------|
| Serverless | Azure Functions | Cloud Functions | Similar pricing |
| Spot VMs | Spot VMs | Preemptible VMs | GCP ligeramente más barato |
| Storage | Blob Storage | Cloud Storage | Similar pricing |
| **Total/mes** | **$4-6** | **$4-7** | Similar |

**Ventaja de Azure:** $100 créditos estudiantiles vs $50 GCP

---

## Escenarios de Uso y Costo

### Escenario 1: Portfolio/Demo (10 jobs/mes)

```
Ejecuciones: Todas en Functions
Costo: ~$0.50/mes
Duración de $100: 200 meses (16+ años)
```

### Escenario 2: Testing Activo (100 jobs/mes)

```
80% Functions, 20% VM
Costo: ~$2.50/mes
Duración de $100: 40 meses
```

### Escenario 3: Uso Regular (1000 jobs/mes)

```
50% Functions, 50% VM
Costo: ~$8/mes
Duración de $100: 12 meses
```

### Escenario 4: Producción Ligera (10,000 jobs/mes)

```
30% Functions, 70% VM
Costo: ~$25/mes
Duración de $100: 4 meses
```

---

## Monitoreo de Costos

### Herramientas Incluidas

1. **Azure Cost Management**
   - Portal: https://portal.azure.com → Cost Management
   - Ver gastos en tiempo real
   - Forecasts automáticos

2. **Alertas de Presupuesto**
   ```bash
   # Crear alerta cuando gastos > $10/mes
   az consumption budget create \
     --budget-name student-budget \
     --amount 10 \
     --time-grain Monthly \
     --start-date 2024-01-01
   ```

3. **Terraform Cost Estimation**
   ```bash
   # Ver costos estimados antes de apply
   terraform plan -out=plan.tfplan
   terraform show -json plan.tfplan | jq '.configuration.root_module.resources[] | select(.type == "azurerm_linux_virtual_machine") | .values'
   ```

### Alertas Recomendadas

```
🟢 < $5/mes: Óptimo para desarrollo
🟡 $5-10/mes: Normal para testing activo
🟠 $10-20/mes: Revisar uso, posible VM sin deallocate
🔴 > $20/mes: ⚠️ ALERTA - Verificar recursos activos
```

---

## Checklist de Ahorro Diario

### ✅ Al terminar sesión de trabajo:

- [ ] Deallocate Spot VM: `az vm deallocate --name scraper-spot-vm --resource-group scraper-rg`
- [ ] Verificar no hay jobs colgados en queue
- [ ] Revisar Application Insights solo cuando necesario

### ✅ Semanal:

- [ ] Revisar Cost Analysis en portal
- [ ] Limpiar blobs antiguos en Storage
- [ ] Verificar que SQL Database sigue pausada (si está habilitada)

### ✅ Mensual:

- [ ] Verificar créditos restantes
- [ ] Optimizar queries de Application Insights
- [ ] Revisar necesidad de recursos

---

## Conclusión

**Para uso como proyecto de portfolio:**
- Costo esperado: **$2-6/mes**
- Créditos durarán: **16+ meses**
- ROI para empleabilidad: **Invaluable** 🚀

**Recomendación:**
- Mantener SQL Database comentada
- Usar Table Storage para metadata
- Deallocate VM cuando no se usa
- Monitorear costos semanalmente

Con estas prácticas, tus $100 USD te durarán todo el período de estudio y más.
