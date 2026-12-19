---
name: registro-de-errores
description: "Usar al corregir un error de Eureka_CloudSpeed: documentarlo con su número E-NNN en Docs/Bitacora-de-versiones.html y en CHANGELOG.md con el formato del proyecto."
---

# Registro de errores

Cada error corregido se documenta en `Docs/Bitacora-de-versiones.html` con el siguiente número libre (`E-001`, `E-002`…; búscalo con `grep -o 'E-[0-9]\{3\}' Docs/Bitacora-de-versiones.html | sort | tail -1`).

En Eureka_CloudSpeed el registro vive en la bitácora HTML: añade la entrada como sección nueva respetando el HTML y el estilo de `Docs/estilo.css`. Si conviene, crea `REGISTRO-DE-ERRORES.md` en la raíz con la misma plantilla y enlázalo desde `CHANGELOG.md`.

## Plantilla
```markdown
## E-NNN · <lo que ve el usuario, con el mensaje exacto entre comillas latinas>

| | |
|---|---|
| Gravedad | **Crítica / Alta / Media / Baja**: <efecto en una frase> |
| Versiones afectadas | <x.y.z y anteriores> |
| Corregido en | <x.y.z> |
| Detectado | <dd/mm/aaaa>, <dónde> |

### Qué pasaba
<lo que veía el usuario, paso a paso>

### Por qué
<la causa real, hasta la línea de código (archivo y función)>

### Cómo se ha solucionado
<el cambio>

### Cómo se evita que vuelva a pasar
<prueba automática añadida y salvaguardas>

### Qué hacer si te ha pasado
<pasos para el usuario>
```

## Además
- En `CHANGELOG.md`, bajo la versión, una línea en «Correcciones»: `**[E-NNN]** <resumen>` (con «Crítico, introducido en la x.y.z» si aplica).
- Si el error lo introdujo otra corrección, enlázala.
- Escribe para el usuario final: claro, sin jerga innecesaria y en español.
