export const dynamic = "force-dynamic";

export default function Home() {
  const environment = process.env.APP_ENV ?? "development";
  return (
    <main>
      <span className="eyebrow">HACKATHON / BASE DEL PROYECTO</span>
      <h1>Todo empieza<br />con una buena base.</h1>
      <p>El espacio de trabajo está preparado para construir la web y conectar una futura aplicación móvil con el mismo backend.</p>
      <div className="stack"><span>Next.js</span><span>TypeScript</span><span>Supabase</span><span>Vercel</span></div>
      <footer><span>Entorno: <strong>{environment}</strong></span><a href="/api/health">Comprobar conexión ↗</a></footer>
    </main>
  );
}
