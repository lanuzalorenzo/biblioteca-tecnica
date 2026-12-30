# Guía para agentes: biblioteca-tecnica

Biblioteca técnica: el contenido versionado en `contenido/` y el visor que lo convierte en un sitio estático. El repositorio es público desde el 2026-11-25; es dueño del contenido publicable y no lee fuentes externas.

## Propósito y límites

- `contenido/` es la fuente de verdad. El visor genera `dist/` y no se versiona.
- Solo entra material propio y publicable: teoría y notas reescritas. Quedan fuera los enunciados y prácticas de los cursos, el seguimiento de entregas, los datos de acceso a plataformas del centro y cualquier dato personal o de terceros.
- No se reproduce material de terceros: ni portada, ni logotipo, ni aviso legal, ni datos del profesorado, ni el nombre de la plataforma que imparte el curso.
- El destino es un sitio público y estático: solo se publica material adaptado.
- No usa red, CDN ni telemetría en el build ni en el sitio.

## Estructura

```
contenido/<modulo>/     README, notas y recursos del módulo
config/fuentes.toml     fuente única, presentación y categorías
scripts/visor.py        build, servidor, vigilancia y composición
scripts/verificar.py    verificación de módulos, búsqueda, enlaces y dist/
sitio/                  estilos propios, iconos y guion
_identidad/             capa de identidad descargada; no se retoca ni se versiona
dist/                   salida generada; no se versiona
```

La fuente es `contenido/`; no hay rutas del equipo ni etiquetas externas.

El esqueleto de página —documento, cabecera, pie y navegación— sale de la capa de identidad de [`core`](https://github.com/lanuzalorenzo/core/tree/main/identidad), descargada en `_identidad/` con la versión de `identidad.version`; el visor solo aporta el cuerpo, los metadatos, la nav y los scripts. `sitio/` no lleva plantilla propia ni enlaces de nav.

El diseño de interfaz parte de esa identidad de marca: toda pantalla nueva o cambio de layout se especifica por escrito antes de programar y se revisa sobre captura o medición real a 320, 375, 768, 1024 y 1440 px. La lectura del CSS no aprueba un layout; sin medición el cambio queda **Parcial**.

El rediseño con la capa de identidad 2.3.0 está **Validado en local** el 28 de diciembre de 2026: el visor consume sus tokens y componentes `ui-*`, pasa `python3 scripts/verificar.py` y se midió en Chromium a 320, 375, 768, 1024 y 1440 px en portada, módulo y apunte (15 comprobaciones sin desbordamiento ni textos menores de 11 px), más el buscador abierto a 320 y 1440 px.

## Contenido

- Cada módulo vive en `contenido/<modulo>/` con su `README.md` y sus notas. Hoy hay módulos de sistemas, redes, datos, desarrollo, seguridad, empleo y Azure, con Git, Angular, ASP.NET, .NET MAUI, contenedores y testing; las prácticas y el material de curso sin adaptar quedan fuera.
- Los módulos no declaran estado de artefacto; el README dice el alcance y lo pendiente. El estado del trabajo vive fuera del repositorio.
- No hay fuentes por curso: la única fuente es `contenido/` y la categoría la pone el visor en las tarjetas y en el lateral.
- El material de curso que aún no está adaptado se queda fuera; entra módulo a módulo cuando esté cerrado.
- Los prefijos numéricos de los módulos son internos: no se muestran en la navegación ni en las tarjetas.
- El `README.md` de cada módulo es la introducción al tema y se publica como `index.html`.
- Si un enlace apunta a material que no se publica, se desenvuelve en la copia: se conserva el texto y se retira el enlace. Un enlace roto no se publica.

## Comandos

```bash
python3 scripts/visor.py build
python3 scripts/visor.py serve [--puerto 8001] [--vigilar] [--abrir]
python3 scripts/verificar.py
bash scripts/identidad.sh          # descarga _identidad/ y comprueba sus huellas
```

## Verificación

Antes de dar un lote por cerrado:

```bash
bash scripts/identidad.sh
python3 scripts/verificar.py
```

`identidad.sh` descarga la capa fijada en `identidad.version` y comprueba sus huellas; sin ella no hay `shell.py` para construir. `verificar.py` exige un mínimo de 34 módulos y 238 apuntes, que la búsqueda encuentre un apunte, que `dist/` sea reproducible, que los enlaces internos resuelvan y que `dist/` no esté versionado. El mínimo es del total: añadir módulos no obliga a tocar la configuración, y el desglose por grupo no lo comprueba el script. El CI añade Gitleaks sobre el historial completo, `check-links` sobre el repositorio —sin `sitio/`, que no tiene HTML publicado— y sobre `dist/`, y `check-docs` sobre la cabecera y los estados de la documentación. Si falla un conteo, no cambies el número: revisa el contenido.

## Publicación

- **Sin rutas locales ni repos privados:** no se añaden rutas locales del equipo (prefijos de directorio personal o `~`) ni menciones o enlaces a repositorios privados en archivos nuevos, modificados o commits nuevos; en documentos, scripts y evidencias se usan rutas relativas al clon o variables. El historial completo se revisa antes de abrir o publicar un cambio y la exposición histórica se documenta sin reescribir para ocultar errores.
- El sitio se sirve con GitHub Pages desde `.github/workflows/sitio.yml`, que llama al workflow reutilizable `sitio-estatico.yml` de `core`: build en CI, comprobación de la documentación con `check-docs` y artefacto de `dist/`.
- GitHub Pages fija las cabeceras de respuesta, incluida `Server`; no se presenta como control propio.
- Todo cambio entra por rama y pull request, con `main` protegida y los checks obligatorios.
- La línea base: permisos mínimos en cada workflow, Gitleaks sobre el historial completo, Dependabot para GitHub Actions con auto-merge de parche y minor cuando los checks pasen, y política de eventos para `pull_request_target` si un workflow lo usa.
- Antes de commitear, un lote de más de un archivo o que toque reglas, CI, seguridad o publicación pasa por revisión independiente.
- La versión de la capa se fija en `identidad.version` y sube con un cambio explícito; `_identidad/` no se versiona y sus huellas se comprueban en cada build.

## Licencia

MIT, copyright 2026 Lorenzo Lanuza Arellano. El titular se mantiene igual en `LICENSE`, `README.md` y este archivo.

## Scopes de commit

Formato: `type(scope): imperative summary in English`. Tipos: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`. Scopes: `visor`, `config`, `content`, `site`, `ci`, `deps`, `repo`. Asunto imperativo, conciso y en inglés. El título de la PR y el commit de squash siguen el mismo formato; Dependabot se normaliza a `chore(deps): bump ...`.
