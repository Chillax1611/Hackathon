# Infraestructura de Hackathon

## Aplicación actual: VIONTRIA

La producción sirve la versión web de `apps/viontria_flutter`, importada del ZIP
VIONTRIA Flutter Etapa 1. `vercel.json` y `scripts/build-flutter-web.sh` controlan
la compilación estática con Flutter 3.41.2. No necesita variables ni servicios de
Supabase. La base Next.js y los recursos externos anteriores se conservan sin
cambios. Su endpoint `/api/health` ya no forma parte del sitio publicado.

Lo siguiente documenta la infraestructura original como referencia histórica.

## Recursos creados

- GitHub privado: https://github.com/Chillax1611/Hackathon
- Vercel: proyecto `leonardo14/hackathon`, conectado al repositorio de GitHub.
- Producción web: https://hackathon-leonardo14.vercel.app
- Supabase Development: https://supabase.com/dashboard/project/eurvdvlnpjlyyaymbwrx
- Supabase Production: https://supabase.com/dashboard/project/iwwqkadfhfqhgvwnoqcf
- Región de las bases y funciones web: este de EE. UU.

## Flujo de trabajo

1. Trabajar en `develop` o en una rama de funcionalidad.
2. Cada push genera un Preview de Vercel que usa Supabase Development.
3. GitHub Actions comprueba lint, tipos y compilación.
4. Revisar el preview y promover el código a `main` mediante un pull request.
5. Vercel despliega `main` con Supabase Production.

Las variables están configuradas por destino. Vercel Development y Preview usan
la referencia `eurvdvlnpjlyyaymbwrx`; Production usa `iwwqkadfhfqhgvwnoqcf`.
Las credenciales no se guardan en este documento ni en Git. La clave publishable
está diseñada para el cliente y exige permisos y RLS adecuados en las futuras tablas.

## Alcance de esta base

Hay una página inicial y `/api/health` para comprobar acceso al servicio Auth de Supabase.
No hay usuarios de prueba, tablas de negocio, autenticación de aplicación, pagos,
dominio propio ni aplicación Flutter. Se implementarán según los requisitos del producto.
No se han cambiado los planes de las cuentas ni configurado servicios de pago.

Los cambios de esquema requieren migraciones independientes y promoción controlada
a producción. La separación de entornos ya existe, pero las reglas de acceso se
definirán junto con el modelo de datos. Las ramas no tienen protección obligatoria.
