# Arquitectura del Sistema

## Visión General

Este proyecto implementa una arquitectura serverless híbrida que combina Azure Functions para tareas ligeras y VMs Spot para procesamiento pesado.

## Componentes Principales

### 1. Azure Functions (Serverless)

**Función:** Procesamiento de scraping ligero (< 10 minutos)

**Componentes:**
- `QuickScraper`: HTTP-triggered function para scraping simple
- `ScrapingOrchestrator`: Durable Function que decide el routing
- `VMOrchestrator`: Queue-triggered function que gestiona VMs
- `DataProcessor`: Blob-triggered function para procesamiento de datos

**Ventajas:**
- ✅ Pay-per-execution ($0.000016/ejecución)
- ✅ Escala automáticamente
- ✅ Sin gestión de infraestructura
- ✅ 1M ejecuciones gratis/mes

**Limitaciones:**
- ⏱️ Timeout de 10 minutos (Consumption Plan)
- 💾 Límite de memoria

### 2. Spot Virtual Machines

**Función:** Procesamiento de scraping pesado (> 10 minutos)

**Specs:**
- **Tamaño:** Standard_B2s (2 vCPU, 4GB RAM)
- **OS:** Ubuntu 22.04 LTS
- **Pricing:** ~$0.008/hora (80% ahorro vs VM regular)

**Ventajas:**
- ✅ 80% más económico que VMs regulares
- ✅ Capacidad de procesamiento completa
- ✅ Sin límites de timeout
- ✅ Soporte para navegadores headless (Selenium/Playwright)

**Gestión:**
- Auto-start cuando hay jobs en queue
- Auto-shutdown después de completar trabajo
- Checkpointing para recuperación de evictions

### 3. Azure Storage

**Storage Account** proporciona:
- **Queues:** `heavy-scraping-jobs` para coordinación
- **Blobs:** `scraped-data` para resultados crudos
- **Tables:** (Opcional) Metadata económica

**Costo:** ~$0.10-0.50/mes para desarrollo

### 4. Application Insights

**Función:** Monitoreo y observabilidad

**Features:**
- Real-time logging
- Performance metrics
- Error tracking
- Custom dashboards
- Cost analysis

**Free tier:** 1GB/mes incluido

## Flujo de Decisión

```python
def decide_execution_path(job_params):
    estimated_time = calculate_estimated_time(job_params)

    if estimated_time < 600:  # < 10 minutos
        return execute_in_function(job_params)
    else:
        return queue_for_vm(job_params)
```

### Factores de decisión:
1. **Número de páginas:** Más páginas = más tiempo
2. **JavaScript rendering:** Requiere browser headless (más lento)
3. **Complejidad de parsing:** Datos estructurados vs no estructurados
4. **Rate limits:** Delays necesarios entre requests

## Patrones de Arquitectura Implementados

### 1. Circuit Breaker
- Retry automático con exponential backoff
- Fallback a VM si Function falla repetidamente

### 2. Queue-Based Load Leveling
- Jobs pesados van a queue
- VM procesa a su ritmo
- No sobrecarga de sistema

### 3. Event-Driven
- Blob uploads trigger processing
- Queue messages trigger VM start
- Completamente reactivo

### 4. Auto-Scaling
- Functions escalan automáticamente
- VMs se crean on-demand
- Costos proporcionales a carga

## Seguridad

### Autenticación
- **Function Keys:** Protegen endpoints HTTP
- **Managed Identity:** VMs y Functions acceden a Storage sin credenciales
- **NSG Rules:** Solo puerto 22 (SSH) abierto en VMs

### Secrets Management
- Connection strings en Application Settings
- No hardcoded en código
- Rotación manual recomendada

### Network Security
- VMs en subnet privada
- Outbound internet permitido (para scraping)
- Inbound solo SSH desde IP específica (recomendado)

## Optimizaciones de Costo

### Implementadas:
1. ✅ Consumption Plan para Functions (pay-per-execution)
2. ✅ Spot VMs en lugar de regulares (80% ahorro)
3. ✅ VM auto-deallocate cuando no se usa
4. ✅ SQL Database serverless con auto-pause (comentado, solo si necesario)
5. ✅ Application Insights con sampling

### Recomendadas para producción:
1. Azure Table Storage para metadata (90% más barato que SQL)
2. Blob Storage lifecycle policies (delete old data)
3. Reserved instances si carga predecible
4. CDN para resultados frecuentemente accedidos

## Escalabilidad

### Escenarios de Carga

**Baja (< 100 jobs/día):**
- Solo Functions
- $0.20/mes

**Media (100-1000 jobs/día):**
- Mix Functions + VM ocasional
- $1-2/mes

**Alta (> 1000 jobs/día):**
- VMs más frecuentes
- Considerar Premium Plan para Functions
- $5-10/mes

## Monitoreo y Alertas

### Métricas Clave:
- **Execution Count:** Jobs por día
- **Success Rate:** % de jobs exitosos
- **Avg Duration:** Tiempo promedio por path
- **Cost per Job:** Costo promedio

### Alertas Configuradas:
- Error rate > 10%
- Function duration > 30s
- VM provisioning failure
- Daily cost threshold exceeded

## Futuras Mejoras

### Corto Plazo:
- [ ] Implementar checkpointing en VM scraper
- [ ] Dead letter queue para jobs fallidos
- [ ] Rate limiting por dominio

### Mediano Plazo:
- [ ] Multi-region deployment
- [ ] Autenticación con Azure AD
- [ ] API Gateway con throttling

### Largo Plazo:
- [ ] Machine learning para estimar duración de jobs
- [ ] Kubernetes para cargas muy grandes
- [ ] Data warehouse para analytics
