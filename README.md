# VIONTRIA · Hackathon

## Aplicación publicada

La aplicación principal es **VIONTRIA Flutter**, importada íntegramente desde
`VIONTRIA_Flutter_Etapa1 (2).zip` en `apps/viontria_flutter/`.
Vercel publica su versión web en https://hackathon-leonardo14.vercel.app.
Incluye Inicio, Pastillero, Progreso, Historial médico, Asistente Vi, Red de apoyo
y Medicamentos. Usa datos ficticios y estado en memoria; no requiere Supabase.

### Ejecutar y verificar

Con Flutter **3.41.2** instalado:

```powershell
cd apps/viontria_flutter
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run -d chrome
flutter build web --release --no-web-resources-cdn
```

El README dentro de esa carpeta conserva toda la documentación original del ZIP.
Se corrigió una expresión constante inválida del gráfico semanal, se actualizaron
APIs de voz y del interruptor y se permitió que las tarjetas del pastillero
crezcan con su contenido para evitar desbordamientos.
Las carpetas Android incluidas son las originales; la validación de esta entrega
se centra en la versión web.

### Despliegue web

`vercel.json` selecciona un sitio estático y publica
`apps/viontria_flutter/build/web`. `scripts/build-flutter-web.sh` obtiene el SDK
fijado si hace falta, instala las dependencias con el lockfile y compila la web.
Los recursos del motor se sirven desde el propio despliegue.
GitHub Actions analiza, prueba y compila Flutter en cada cambio a main/develop y PR.
La conexión existente GitHub–Vercel despliega main a producción.

## Infraestructura anterior

La base Next.js y los archivos de infraestructura anteriores se conservan como
referencia. No forman parte de la aplicación Flutter publicada. Las instrucciones
siguientes describen esa base anterior, incluido su endpoint `/api/health`.

Base de infraestructura con Next.js App Router, TypeScript, Supabase y Vercel.
El producto y sus tablas aún no están definidos.

## Desarrollo local

Requiere Node.js 22 y npm.

1. `npm ci`
2. Copiar `.env.example` a `.env.local` y configurar el proyecto **Development**.
3. `npm run dev`
4. Abrir http://localhost:3000 y http://localhost:3000/api/health.

`/api/health` devuelve 200 solo si el servicio Auth de Supabase responde con la clave
configurada. Devuelve 503 si falta configuración o falla la conexión. No verifica
tablas del producto ni un flujo de autenticación, que todavía no existen. La
conectividad de PostgreSQL se comprobó por separado con `select 1` en ambos proyectos.

## Entornos y despliegue

| Uso | Rama / destino | Supabase |
| --- | --- | --- |
| Local | Cualquier rama | Hackathon Development |
| Preview de Vercel | develop y otras ramas | Hackathon Development |
| Producción de Vercel | main | Hackathon Production |

Configurar `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` y
`APP_ENV` por destino en Vercel. Los cambios de variables necesitan un nuevo deploy.
Los previews comparten la base de desarrollo, no tienen una base por rama.

CI ejecuta lint, TypeScript y build sin credenciales. El despliegue automático
depende de la conexión GitHub–Vercel y los checks no bloquean merges sin configurar
protección de ramas. No hay migraciones automáticas: ver `supabase/README.md`.

## Preparación para Flutter y autenticación

Flutter usará `supabase_flutter` con la URL y clave publishable del mismo entorno;
compartirá usuarios, tablas, permisos y almacenamiento con la web.
`src/lib/supabase/client.ts` contiene la fábrica del cliente web.

La autenticación aún no está implementada. Al definirla, agregar cliente SSR de
cookies, renovación de sesión con Proxy, validación de identidad en servidor y
URLs de retorno para web y enlaces profundos de móvil. La lógica privilegiada
compartida irá en APIs o Edge Functions con validación del usuario.

Nunca usar claves secret o service_role en web o móvil. No guardar credenciales en
Git; `.env.local` y `.vercel` están ignorados. La plantilla contiene solo ejemplos.

## Verificación

`npm run lint`, `npm run typecheck` y `npm run build`.

En la instalación inicial, `npm audit --omit=dev` no detectó vulnerabilidades.
La auditoría completa detectó una vulnerabilidad de agotamiento de pila en `braces`
que afecta la cadena de herramientas de ESLint (cinco paquetes señalados). npm
no ofrece una corrección compatible; revisar al actualizar `eslint-config-next`.

Después de desplegar, consultar `/api/health` en producción y en un preview para
comprobar que cada destino llega a su Supabase correspondiente.
