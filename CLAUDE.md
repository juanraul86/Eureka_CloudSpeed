# Eureka_CloudSpeed · guía para Claude

Eureka_CloudSpeed es una herramienta portable para Windows: latencia y velocidad desde el equipo a regiones de Azure y AWS, estado de la nube, precios de VM y de modelos de IA, rangos de IP y exportación a Excel y Power BI. Forma parte de la familia Eureka (Eureka_Utils, Eureka_CyberKit y Eureka_CloudSpeed), que comparte estilo, idiomas y forma de publicar.

Responde y escribe siempre en español claro. Los textos para el usuario final se traducen a los 8 idiomas.

## Estructura
- `Eureka_CloudSpeed.ps1` y `Eureka_CloudSpeed.cmd`: punto de entrada. `UI/`: XAML (WPF). `Modules/*.psm1`: lógica, funciones con el prefijo `Cs` (por ejemplo `Get-CsVersion`).
- `Catalog/`: `Catalog/regions.json` (al menos 80 regiones), `azure-regions.json`, `aws-locations.json`, `region-latency.json`, `status-sources.json`, `vm-specs.json` y `azure-environments.json`.
- `Lang/*.tsv`: textos de la interfaz, columnas `es|en|fr|pt|eu|ca|ca-valencia|gl`.
- `Build/`: compilación del `.exe` (lanzador en C#) y firma. `Tests/Run-Tests.ps1`: pruebas.
- Versión: $script:Version en `Modules/Core.psm1`.

## Reglas del código
- Windows PowerShell 5.1, sin dependencias externas. Nada que solo funcione en PowerShell 7.
- `.ps1` y `.psm1` en **UTF-8 con BOM** (si no, las tildes se rompen en 5.1). Las pruebas lo comprueban.
- Programas de Windows siempre con su ruta completa de System32 (`$env:SystemRoot\System32\...`).
- Toda acción que modifica el equipo pide confirmación antes y dice qué va a hacer.
- Lo largo va en segundo plano (runspace) para no congelar la ventana.
- Los textos nuevos de la interfaz se añaden a `Lang/` en los 8 idiomas, con los mismos huecos `{0}`, `{1}`.
- Solo https, sin código dinámico (`Invoke-Expression`) y sin secretos en el repositorio.
- Las pruebas no usan credenciales ni crean recursos en la nube. Los scripts de `Herramientas/` sí crean recursos (cuentas de almacenamiento, buckets): nunca se ejecutan sin que Juanra lo pida, y la política IAM mínima está en `Herramientas/aws-iam-politica-minima.json`.
- Las credenciales se guardan cifradas con DPAPI; nada de secretos en el código, en los registros ni en los exportes.
- Los informes de Excel, HTML, CSV y Power BI siguen en español porque las medidas DAX dependen de esos nombres: no los traduzcas.
- Los CSV exportados se protegen contra inyección de fórmulas.

## Pruebas
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -STA -File Tests\Run-Tests.ps1
```
Solo funcionan en Windows (WPF, DPAPI, C#). En un contenedor Linux no se pueden ejecutar: dilo así («sin ejecutar las pruebas») y deja que las ejecute GitHub Actions en el PR o Juanra en su PC. Toda corrección añade la prueba que habría detectado el fallo.

## Errores y versiones
- Cada error corregido se documenta en `Docs/Bitacora-de-versiones.html` (skill `registro-de-errores`).
- Novedades en `CHANGELOG.md`. Al subir de versión, actualiza `Modules/Core.psm1` (`$script:Version`), `README.md`, `CHANGELOG.md`, `index.html`, `en/index.html` y las páginas de `Docs/` (skill `publicar-version`).
- Subir la etiqueta `v<versión>` dispara `.github/workflows/release.yml` (pruebas, compilación, firma y release con `.github/release-notes.md`). Cada compilación deja `Dist/MANIFIESTO-v<versión>.txt` con las huellas SHA-256.

## Agentes y skills de este repositorio
- Agentes (`.claude/agents/`): `revisor-eureka` (QA independiente, solo lee), `depurador-eureka` (fallos por causa raíz), `traductor-eureka` (`Lang/*.tsv`), `catalogo-eureka` (entradas de `Catalog/`).
- Skills (`.claude/skills/`): `evidencia-y-revision`, `reglas-powershell-eureka`, `registro-de-errores`, `publicar-version`.
- MCP (`.mcp.json`): `microsoft-learn` (documentación oficial de Windows, PowerShell, Azure y .NET), `aws-documentation` (documentación oficial de AWS; necesita `uv`). Consúltalo antes de dar por buena una API, un cmdlet o un parámetro que pueda haber cambiado.

## Forma de trabajar
- Nada se da por hecho sin evidencia (skill `evidencia-y-revision`).
- Quien implementa no revisa su propio trabajo: la revisión la hace `revisor-eureka` en un contexto nuevo, lanzada por quien coordina.
- Commits y PR en español, con lo que cambia y cómo se ha probado.
