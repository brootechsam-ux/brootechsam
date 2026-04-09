import { serve } from "https://deno.land/std@0.178.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.42.0";

// Configurações de CORS para permitir que seu front-end (Netlify) acesse a função
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
};

serve(async (req) => {
  // Responde a requisições de preflight do navegador
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Inicializa o cliente Supabase com as variáveis de ambiente da própria Edge Function
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? ""
    );

    // Extrai os dados enviados pelo seu componente de Login (AuthComponent.tsx)
    const { type, email, password, full_name } = await req.json();

    if (!email || !password) {
      throw new Error("E-mail e senha são obrigatórios.");
    }

    let result;

    if (type === "signup") {
      // Lógica de Cadastro: Envia o full_name nos metadados para o seu Trigger de Banco
      result = await supabaseClient.auth.signUp({
        email,
        password,
        options: {
          data: { full_name }, 
        },
      });
    } else if (type === "login") {
      // Lógica de Login simples
      result = await supabaseClient.auth.signInWithPassword({
        email,
        password,
      });
    } else {
      throw new Error("Tipo de autenticação inválido. Use 'login' ou 'signup'.");
    }

    const { data, error } = result;

    if (error) throw error;

    // Retorna o usuário e a sessão para o front-end
    return new Response(JSON.stringify(data), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 200,
    });

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 400,
    });
  }
});
