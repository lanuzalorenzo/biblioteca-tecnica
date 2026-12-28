<img src="assets/iconos/biblioteca-tecnica.svg" width="64" alt="Biblioteca técnica">

# Biblioteca técnica

Biblioteca personal de apuntes de informática: módulos de sistemas, redes, datos, desarrollo, seguridad, empleo y Azure, con notas de Git, Angular, ASP.NET, .NET MAUI, contenedores y testing que voy completando, convertidos en un sitio navegable con búsqueda, filtros por materia, migas y un árbol de módulos. El contenido lo escribo yo; el visor lo convierte a HTML estático sin red, sin CDN y sin telemetría.

**Sitio:** <https://lanuzalorenzo.github.io/biblioteca-tecnica/>.

## Contenido

- **12 módulos y 58 apuntes** de sistemas, redes, datos, desarrollo, seguridad y empleo.
- **Seguridad:** 6 módulos y 69 apuntes.
- **Azure:** 13 módulos y 16 notas.
- **Git:** 1 módulo y 9 notas.
- **Angular:** 1 módulo y 12 notas.
- **ASP.NET Core MVC:** 1 módulo y 41 notas.
- **Contenedores:** 1 módulo y 14 notas.
- **Testing .NET:** 1 módulo y 14 notas.
- **.NET MAUI:** 1 módulo y 5 notas.

En total, 37 módulos y 238 apuntes. Cada módulo es una carpeta de `contenido/` con su `README.md` y sus notas.

Solo entra material propio y publicable. Quedan fuera los enunciados y las prácticas de los cursos, el seguimiento de entregas y los datos de acceso a las plataformas del centro. No se reproduce material de terceros: ni portadas, ni logotipos, ni avisos legales, ni datos del profesorado.

## Uso

```bash
python3 scripts/visor.py build          # genera dist/
python3 scripts/visor.py serve          # sirve en http://127.0.0.1:8001/
python3 scripts/visor.py serve --vigilar --abrir
```

- Solo usa la biblioteca estándar de Python 3.11 o posterior.
- `serve --vigilar` reconstruye al detectar cambios en cualquier `.md`, en la plantilla, en los estilos, en el guion o en la configuración.
- `build` termina con error si un enlace interno no resuelve.

## Estructura

| Ruta | Para qué |
|---|---|
| `contenido/` | Un módulo por carpeta con su README, sus notas y sus recursos; es la fuente de verdad |
| `config/fuentes.toml` | Fuente única, presentación y categorías |
| `scripts/visor.py` | Build, servidor, vigilancia y composición del contenido |
| `scripts/verificar.py` | Verificación de módulos, búsqueda, enlaces y `dist/` |
| `sitio/estilo.css` | Estilos propios del visor sobre la capa de identidad: reparto, lateral, documento, índice y portada |
| `sitio/app.js` | Progreso, búsqueda, filtros y navegación |
| `identidad.version` | Versión `X.Y.Z` del paquete de identidad de `core` que se descarga |
| `sitio/iconos/` | Iconos de categorías y módulos |
| `dist/` | Salida generada; ignorada por Git |

`dist/index.html` es la portada del contenido. Cada módulo vive en `dist/<modulo>/` y comparte el lateral, la búsqueda, los filtros y los recursos de `dist/_sitio/`. La cabecera, el pie y la plantilla se toman de la capa de identidad de [`core`](https://github.com/lanuzalorenzo/core/tree/main/identidad), descargada en `_identidad/` con la versión de `identidad.version`; `scripts/visor.py` compone el reparto propio (lateral, documento e índice), y el visor añade `estilo.css` y `app.js` desde `dist/_sitio/`.

## Publicación

El sitio se publica con GitHub Pages desde el workflow `.github/workflows/sitio.yml`, que llama al workflow reutilizable de `core`: descarga la capa de identidad, ejecuta el build en CI y sube el artefacto de `dist/` cuando el repositorio es público. Es estático y no tiene autenticación ni contenido privado. GitHub Pages fija las cabeceras HTTP de respuesta, incluida `Server`; por eso no se presenta el ocultado de cabeceras como un control propio.

## Verificación

```bash
python3 scripts/verificar.py
```

Comprueba que no bajen de 34 módulos y 238 apuntes —hoy 12/58 de la base, 6/69 de Seguridad, 13/16 de Azure, 1/9 de Git, 1/12 de Angular, 1/41 de ASP.NET, 1/5 de .NET MAUI, 1/14 de contenedores y 1/14 de testing—, que la búsqueda encuentra un apunte, que `dist/` se regenera igual, que los enlaces internos resuelven y que `dist/` no se versiona. El CI añade Gitleaks sobre el historial completo y la comprobación de enlaces relativos del repositorio y del HTML generado. Antes de construir, `bash scripts/identidad.sh` descarga `_identidad/` y comprueba sus huellas; en CI lo hace la acción compartida.

## Línea base

Todo cambio entra por rama y pull request, con `main` protegida y los checks obligatorios. La línea base: permisos mínimos en cada workflow, Gitleaks sobre el historial completo y Dependabot para GitHub Actions, con auto-merge de parche y minor cuando los checks pasen.

## Licencia

MIT. Copyright (c) 2026 Lorenzo Lanuza Arellano. El texto está en [`LICENSE`](LICENSE).
