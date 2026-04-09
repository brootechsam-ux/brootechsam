# BrooTech SAM - Sistema de Automação Modular

## Estrutura do Projeto

Este repositório contém a implementação completa do **Sistema de Automação Modular (SAM)**, organizado em camadas modulares que permitem reutilização, versionamento independente e deploy atômico.

### Organização de Pastas

```
brootechsam/
├── client/                           # Frontend (React + Vite + Tailwind)
│   ├── src/
│   │   ├── components/
│   │   │   └── AuthComponent.tsx     # Componente de Login/Cadastro (SAM-Auth-01)
│   │   ├── pages/
│   │   │   └── Home.tsx              # Página inicial
│   │   ├── App.tsx                   # Roteamento principal
│   │   ├── main.tsx                  # Entry point
│   │   └── index.css                 # Estilos globais (Tailwind)
│   ├── public/                       # Arquivos estáticos pequenos
│   └── index.html                    # Template HTML
│
├── supabase/                         # Backend (Supabase + Edge Functions)
│   ├── migrations/
│   │   └── 0001_create_auth_profile_tables.sql  # Schema do banco de dados
│   ├── functions/
│   │   └── auth/
│   │       └── index.ts              # Edge Function de autenticação
│   └── config.toml                   # Configuração do Supabase
│
├── server/                           # Placeholder para compatibilidade
├── shared/                           # Placeholder para compatibilidade
├── package.json                      # Dependências do projeto
└── SAM_ESTRUTURA.md                  # Este arquivo

```

---

## Componentes Modulares

### 1. SAM-Auth-01: Autenticação e Perfil de Usuário

Este é o primeiro componente vertical do SAM. Ele encapsula toda a lógica de autenticação em três camadas:

#### Camada de Banco de Dados (SQL)
**Arquivo:** `supabase/migrations/0001_create_auth_profile_tables.sql`

Responsabilidades:
- Criar tabela `profiles` para armazenar dados estendidos do usuário.
- Implementar **Row Level Security (RLS)** para garantir segurança de dados.
- Criar um **Trigger** que sincroniza automaticamente novos usuários com a tabela de perfis.

#### Camada de Backend (Edge Function)
**Arquivo:** `supabase/functions/auth/index.ts`

Responsabilidades:
- Gerenciar requisições de **Login** e **Signup**.
- Comunicar com o sistema de autenticação nativo do Supabase.
- Retornar tokens de sessão para o frontend.
- Aplicar CORS para permitir requisições do Netlify.

#### Camada de Frontend (React)
**Arquivo:** `client/src/components/AuthComponent.tsx`

Responsabilidades:
- Renderizar a interface de login/cadastro.
- Gerenciar o estado local do formulário.
- Fazer requisições HTTP para a Edge Function `auth`.
- Exibir feedback visual (loading, erro, sucesso).
- Implementar **toggle de senha** para melhor UX.

---

## Como Usar Este Projeto

### 1. Clonar o Repositório

```bash
git clone https://github.com/brootechsam-ux/brootechsam.git
cd brootechsam
```

### 2. Instalar Dependências

```bash
pnpm install
```

### 3. Configurar o Supabase

#### 3.1 Executar Migrações SQL
No Editor SQL do seu projeto Supabase, copie e execute o conteúdo de:
```
supabase/migrations/0001_create_auth_profile_tables.sql
```

#### 3.2 Fazer Deploy da Edge Function
No seu terminal, com o CLI do Supabase instalado:

```bash
supabase functions deploy auth
```

### 4. Executar o Projeto Localmente

```bash
pnpm dev
```

O projeto estará disponível em `http://localhost:3000`.

### 5. Fazer Deploy no Netlify

Conecte seu repositório GitHub ao Netlify:
1. Acesse [Netlify](https://netlify.com).
2. Clique em "Import from Git".
3. Selecione o repositório `brootechsam`.
4. Configure o comando de build: `pnpm build`.
5. Configure o diretório de publicação: `dist`.
6. Clique em "Deploy".

---

## Fluxo de Desenvolvimento

Quando você faz um `git push` para o GitHub, o Netlify é notificado automaticamente e:

1. Baixa o código novo.
2. Executa `pnpm install` para instalar dependências.
3. Executa `pnpm build` para compilar o projeto.
4. Publica a nova versão no domínio do Netlify.

Isso garante que qualquer mudança no `AuthComponent.tsx` ou em qualquer outro arquivo seja refletida no site em segundos.

---

## Próximos Componentes (Roadmap)

O SAM foi projetado para ser extensível. Aqui estão os próximos componentes planejados:

| Componente | Descrição | Status |
| :--- | :--- | :--- |
| **SAM-Auth-01** | Login, Cadastro, Perfil de Usuário | ✅ Concluído |
| **SAM-Dashboard-02** | Dashboard com widgets e gráficos | ⏳ Planejado |
| **SAM-Payment-03** | Integração com Stripe para pagamentos | ⏳ Planejado |
| **SAM-Notifications-04** | Sistema de notificações em tempo real | ⏳ Planejado |
| **SAM-AI-Agent-05** | Integração com agentes de IA (LLM) | ⏳ Planejado |

---

## Observações Importantes

### Modularidade
Cada componente é independente. Você pode atualizar o `AuthComponent.tsx` sem afetar o `Dashboard` (quando criado). Da mesma forma, mudanças na Edge Function `auth` não afetam outros componentes.

### Versionamento
Use tags no Git para versionar componentes:
```bash
git tag -a v1.0.0-auth -m "SAM-Auth-01 v1.0.0"
git push origin v1.0.0-auth
```

### Reutilização
Para reutilizar este componente em outro projeto, basta:
1. Copiar a pasta `client/src/components/AuthComponent.tsx`.
2. Copiar a pasta `supabase/functions/auth/`.
3. Copiar a migração SQL.
4. Adaptar a URL da Edge Function no componente.

---

## Suporte e Contribuições

Para dúvidas ou sugestões sobre o SAM, abra uma issue no repositório ou entre em contato com a equipe BrooTech.
