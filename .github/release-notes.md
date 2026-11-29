## Eureka_CloudSpeed 1.4.1

Herramienta portable y de código abierto para Windows que mide **desde tu equipo** la latencia y la velocidad hacia las regiones de **Microsoft Azure** y **AWS**, vigila el **estado de los servicios** (Azure, Microsoft 365, AWS, Google, GitHub, Cloudflare) y consulta precios, regiones y rangos de IP. Exporta a **Excel con gráficos** y a **Power BI Desktop** (versión gratuita).

### Novedades de esta versión
- **Botón Instalar Power BI** (1.4.1): si falta Power BI Desktop, la aplicación lo detecta al abrir y permite instalarlo desde **Latencia → Exportar**, sin medir ni exportar antes.

### Incluido desde la 1.4.0
- **Interfaz en 8 idiomas**: español, inglés, euskera, catalán, valenciano, gallego, francés y portugués. Se cambia en la cabecera, sin reiniciar; la primera vez se usa el idioma de Windows. *Interface in 8 languages, including English: use the selector in the header.*
- **Power BI Desktop**: si no lo tienes al exportar, la aplicación ofrece descargarlo e instalarlo en segundo plano, con aviso previo del tamaño y los minutos que tardará. Nunca instala nada sin tu confirmación.
- Los informes exportados, el histórico y las guías siguen en español.
- `Crear-CuentasVelocidad.ps1` prepara las suscripciones nuevas de Azure y avisa si una región no admite clientes nuevos.
- Correcciones en **Comandos** y en los scripts de Azure y AWS. Detalle en el [registro de cambios](https://github.com/juanraul86/Eureka_CloudSpeed/blob/main/CHANGELOG.md).

### Descarga
- **`Eureka_CloudSpeed_Portable.exe`**: un solo archivo, sin instalación ni permisos de administrador.
- **Código fuente** (*Source code*): ejecuta `Eureka_CloudSpeed.cmd`.

Si Smart App Control bloquea el .exe porque todavía no está firmado, usa `Eureka_CloudSpeed.cmd` del código fuente.

### Firma de código
Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org) (solicitud en trámite). Los ejecutables se compilan, prueban y firman en GitHub Actions a partir de este repositorio; hasta que se apruebe la solicitud se publican sin firmar. Política completa: [README](https://github.com/juanraul86/Eureka_CloudSpeed#pol%C3%ADtica-de-firma-de-c%C3%B3digo-code-signing-policy).

Documentación: [manual de uso](https://juanraul86.github.io/Eureka_CloudSpeed/Docs/Manual-de-usuario.html), [documentación técnica](https://juanraul86.github.io/Eureka_CloudSpeed/Docs/Documentacion-tecnica.html), [bitácora](https://juanraul86.github.io/Eureka_CloudSpeed/Docs/Bitacora-de-versiones.html) y [revisión de seguridad](https://juanraul86.github.io/Eureka_CloudSpeed/Docs/Revision-seguridad-y-confidencialidad.html).
