import AuthComponent from "@/components/AuthComponent";

/**
 * Página inicial do SAM (Sistema de Automação Modular)
 * Componente de Login/Cadastro integrado
 */
export default function Home() {
  return (
    <div className="min-h-screen flex flex-col">
      <AuthComponent />
    </div>
  );
}
