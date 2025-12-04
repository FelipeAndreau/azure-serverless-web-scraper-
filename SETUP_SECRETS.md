# 🔐 Setup de Secretos y Configuración

Este documento explica cómo configurar los archivos con credenciales para ejecutar el proyecto localmente.

## ⚠️ IMPORTANTE - Archivos Sensibles

Los siguientes archivos contienen credenciales y **NUNCA** deben subirse a GitHub:

- ✅ `functions/local.settings.json` (protegido por .gitignore)
- ✅ `terraform/terraform.tfstate` (protegido por .gitignore)
- ✅ `terraform-outputs.json` (protegido por .gitignore)
- ✅ `storage-connection.txt` (protegido por .gitignore)
- ✅ `.claude/` (protegido por .gitignore)

## 📝 Configuración Inicial

### 1. Azure Functions - local.settings.json

Copia el archivo de ejemplo y completa con tus credenciales:

```bash
cd functions
cp local.settings.json.example local.settings.json
```

Luego edita `local.settings.json` y reemplaza:

- `YOUR_STORAGE_ACCOUNT` → Tu nombre de Storage Account
- `YOUR_STORAGE_KEY` → Tu Storage Account Key (obtener con `az storage account keys list`)
- `your-subscription-id-here` → Tu Azure Subscription ID

**Obtener valores:**

```bash
# Get Subscription ID
az account show --query id -o tsv

# Get Storage Connection String (después de terraform apply)
cd ../terraform
terraform output -raw storage_connection_string
```

### 2. Terraform Variables (Opcional)

Si quieres personalizar variables de Terraform:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edita terraform.tfvars con tus valores
```

### 3. Verificar que los secretos NO están en Git

Antes de hacer commit, verifica:

```bash
# Estos comandos NO deben mostrar archivos sensibles
git status
git diff --cached

# Verificar .gitignore
cat .gitignore
```

## 🚨 Si Accidentalmente Commiteas un Secreto

Si subiste credenciales por error:

### Opción 1: Commit aún no pusheado

```bash
# Eliminar el archivo del staging
git reset HEAD <archivo>

# Eliminar el archivo del último commit
git reset --soft HEAD~1
```

### Opción 2: Ya hiciste push

```bash
# ROTAR INMEDIATAMENTE las credenciales en Azure Portal
# Luego limpiar el historial de Git
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch <archivo>" \
  --prune-empty --tag-name-filter cat -- --all

# Force push (CUIDADO - reescribe historia)
git push origin --force --all
```

### Opción 3: Usar BFG Repo-Cleaner (Recomendado)

```bash
# Instalar BFG
# https://rtyley.github.io/bfg-repo-cleaner/

# Eliminar archivo del historial
bfg --delete-files local.settings.json

# Limpiar
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Force push
git push --force
```

## 🔑 Dónde Obtener Credenciales

### Azure Subscription ID

```bash
az account show --query id -o tsv
```

### Storage Account Connection String

```bash
# Opción 1: Terraform output
cd terraform
terraform output -raw storage_connection_string

# Opción 2: Azure CLI
az storage account show-connection-string \
  --name <storage-account-name> \
  --resource-group scraper-rg \
  --query connectionString -o tsv
```

### Application Insights Key

```bash
cd terraform
terraform output -raw application_insights_key
```

## 📋 Checklist Pre-Commit

Antes de cada `git push`, verifica:

- [ ] `git status` no muestra archivos `.json` con credenciales
- [ ] `git status` no muestra archivos `*.tfstate`
- [ ] `git status` no muestra `storage-connection.txt`
- [ ] Todos los archivos sensibles están en `.gitignore`
- [ ] Los archivos `.example` están actualizados

## 🛡️ Mejores Prácticas

1. **Nunca hardcodees credenciales** en código
2. **Usa variables de entorno** cuando sea posible
3. **Rota credenciales** si sospechas que fueron expuestas
4. **Usa Azure Key Vault** para producción
5. **Habilita Azure AD** en lugar de access keys cuando sea posible

## 🔄 Rotar Credenciales Comprometidas

Si expusiste credenciales:

### Storage Account Key

```bash
az storage account keys renew \
  --account-name <storage-account> \
  --resource-group scraper-rg \
  --key primary
```

### Regenerar Function App Keys

1. Portal Azure → Function App → "App keys"
2. Click "Regenerate" en las keys comprometidas

### Application Insights Key

Las Instrumentation Keys son solo de lectura y menos críticas, pero puedes:

1. Portal Azure → Application Insights → "Properties"
2. Crear nuevo componente si es necesario

---

**Recuerda:** Es mejor prevenir que lamentar. Siempre verifica antes de hacer `git push`!
