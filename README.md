# APEX AI Layer

AI assistant for Oracle APEX — generate SQL, document pages, and suggest improvements using Claude API.

---

## Deploy na VPS (100% Docker, sem instalar nada local)

### Pré-requisitos na VPS

- Docker Engine instalado (`curl -fsSL https://get.docker.com | sh`)
- Docker Compose v2 (`apt install docker-compose-plugin`)
- Mínimo 4GB RAM, 20GB disco

### 1. Clonar o repositório na VPS

```bash
# Na sua máquina local — copiar para VPS via SSH
scp -r . usuario@sua-vps:/opt/apex-ai-layer

# Ou clonar direto na VPS
ssh usuario@sua-vps
git clone https://github.com/AleCyriaco/OracleApexAgent.git /opt/apex-ai-layer
cd /opt/apex-ai-layer
```

### 2. Configurar variáveis de ambiente

```bash
cp .env.example .env
nano .env   # Preencha: ORACLE_PWD, APEX_AI_PASSWORD, CLAUDE_API_KEY
```

Variáveis obrigatórias:

| Variável | Descrição |
|---|---|
| `ORACLE_PWD` | Senha do SYS/SYSTEM (defina na primeira execução) |
| `ORACLE_PDB` | PDB name — padrão `FREEPDB1` |
| `APEX_AI_PASSWORD` | Senha do schema APEX_AI |
| `CLAUDE_API_KEY` | Chave da API Anthropic (`sk-ant-...`) |

### 3. Build e start (tudo via Docker)

```bash
# Build da imagem (só na primeira vez)
docker build -t oracle26ai-apex:latest .

# Subir o container
docker compose up -d

# Acompanhar logs (aguarde ~5 min na primeira vez)
docker compose logs -f
```

### 4. Verificar que o banco está pronto

```bash
docker exec -it oracle26ai-apex2 bash -c '$ORACLE_BASE/checkDBStatus.sh'
```

### 5. Instalar os objetos do banco (automático no primeiro boot)

Os scripts `scripts/init/` rodam automaticamente na primeira inicialização.
Para verificar:

```bash
docker exec -it oracle26ai-apex2 sqlplus apex_ai/"${APEX_AI_PASSWORD}"@//localhost:1521/FREEPDB1 \
  -c "SELECT COUNT(*) FROM apex_ai_interactions;"
```

### 6. Importar o app APEX

1. Acesse o APEX Builder: `http://sua-vps:8081/apex`
2. Login como administrador
3. **App Builder > Import**
4. Selecione o arquivo: `apex-ai-layer/apex/f_apex_ai_layer.sql`
5. Siga o wizard de importação

### 7. Configurar API Key no app

1. Acesse o app importado
2. Vá para **Administração** (Página 3)
3. Insira a Claude API Key e clique em **Salvar**
4. Clique em **Testar Conexão** para validar

---

## Estrutura de arquivos gerados

```
OracleApexAgent/
├── Dockerfile                    ← Build da imagem oracle26ai-apex
├── docker-compose.yml            ← Orquestração do container
├── .env.example                  ← Template de variáveis
├── scripts/init/
│   ├── 01_create_schema.sh       ← Cria schema APEX_AI + ACL
│   └── 02_install_apex_ai.sh    ← Instala objetos do banco
└── apex-ai-layer/
    ├── sql/install/
    │   ├── 01_tables.sql
    │   ├── 02_sequences.sql
    │   ├── 03_grants.sql
    │   └── install.sql           ← Master install script
    ├── sql/packages/             ← Packages PL/SQL
    ├── sql/views/
    ├── sql/seed/                 ← Templates de prompt
    ├── apex/
    │   └── f_apex_ai_layer.sql  ← App APEX completo (importar no Builder)
    └── api/
        └── rest_module.sql      ← Endpoints REST via ORDS
```

---

## Reinstalar objetos manualmente

Se precisar reinstalar sem recriar o container:

```bash
docker exec -it oracle26ai-apex2 bash
sqlplus apex_ai/"${APEX_AI_PASSWORD}"@//localhost:1521/FREEPDB1 \
  @/opt/oracle/apex-ai-layer/sql/install/install.sql
```

---

## Comandos úteis

```bash
# Ver status do container
docker compose ps

# Reiniciar
docker compose restart

# Parar
docker compose down

# Ver logs do Oracle
docker compose logs oracle26ai-apex2

# Conectar ao banco
docker exec -it oracle26ai-apex2 sqlplus sys/"${ORACLE_PWD}"@//localhost:1521/FREEPDB1 as sysdba

# Rebuild completo (apaga dados)
docker compose down -v
docker build -t oracle26ai-apex:latest .
docker compose up -d
```

---

## Endpoints REST (após configurar ORDS)

```
POST http://sua-vps:8081/ords/apex-ai/v1/ask
Content-Type: application/json

{
  "use_case": "GEN_IR_SQL",
  "message": "Relatório de pedidos com cliente e total",
  "app_id": 200,
  "page_id": null
}
```

---

## Troubleshooting

**Container não sobe:**
```bash
docker compose logs oracle26ai-apex2 | tail -50
```

**Erro de conexão com Claude API:**
- Verifique `CLAUDE_API_KEY` no `.env` ou na Página 3 do app
- Teste: Administração > Testar Conexão

**Schema APEX_AI não existe:**
```bash
docker exec -it oracle26ai-apex2 bash /scripts/init/01_create_schema.sh
docker exec -it oracle26ai-apex2 bash /scripts/init/02_install_apex_ai.sh
```
