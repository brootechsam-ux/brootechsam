-- SAM-Auth-01: Componente de Autenticação
-- Camada de Banco de Dados (SQL - Supabase)
-- Migração: Criação de tabelas de perfis e configuração de RLS

-- 1. Tabela de Perfis (public.profiles)
-- Esta tabela armazena informações adicionais do usuário, vinculadas à tabela auth.users do Supabase.
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    username TEXT UNIQUE,
    full_name TEXT,
    avatar_url TEXT,
    website TEXT,
    CONSTRAINT username_length CHECK (LENGTH(username) >= 3)
);

-- 2. Habilitar Row Level Security (RLS) para a tabela de perfis
-- RLS é crucial para garantir que os usuários só possam acessar seus próprios perfis.
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 3. Políticas de RLS para a tabela de perfis
-- Permite que usuários autenticados vejam todos os perfis (se necessário, pode ser restrito).
CREATE POLICY IF NOT EXISTS "Public profiles are viewable by everyone." ON public.profiles FOR SELECT USING (TRUE);

-- Permite que usuários autenticados insiram seus próprios perfis.
CREATE POLICY IF NOT EXISTS "Users can insert their own profile." ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- Permite que usuários autenticados atualizem seus próprios perfis.
CREATE POLICY IF NOT EXISTS "Users can update own profile." ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- 4. Função para criar um perfil automaticamente após o registro de um novo usuário
-- Esta função é chamada por um trigger.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url)
  VALUES (NEW.id, NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'avatar_url');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. Trigger para chamar a função handle_new_user
-- Este trigger é disparado após a inserção de um novo usuário na tabela auth.users.
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
