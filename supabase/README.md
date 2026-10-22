# Base de datos compartida

Las aplicaciones web y Flutter se conectarán al mismo proyecto por entorno.

| Entorno | Proyecto | Referencia |
| --- | --- | --- |
| Desarrollo / Preview | Hackathon Development | eurvdvlnpjlyyaymbwrx |
| Producción | Hackathon Production | iwwqkadfhfqhgvwnoqcf |

Todavía no hay tablas ni migraciones del producto. Se definirán al recibir la idea.
Para crear migraciones, instalar la CLI oficial, consultar `supabase --help`, inicializar
la configuración y usar `supabase migration new <nombre>`. Versionar la configuración
y las migraciones; no versionar credenciales ni archivos temporales de vinculación.
Aplicar primero a desarrollo, verificar y después promover exactamente la misma
migración a producción. Los despliegues de Vercel no ejecutan migraciones SQL.

Activar RLS y políticas según propiedad/roles en cada tabla expuesta; no conceder
acceso abierto por defecto. Las claves publishable identifican el proyecto, no
autorizan a saltarse los permisos.
