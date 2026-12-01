# Endeudamiento y rentabilidad empresarial en Ecuador: evidencia empírica para el año 2024

## Autores
José Ordóñez, Lisbeth Jiménez y Adriana Guerrero.

## Institución
Universidad Nacional de Loja - Carrera de Economía.

## Descripción
Esta investigación analiza la relación entre el endeudamiento y la rentabilidad de las empresas ecuatorianas durante 2024.

## Fuente de información
Superintendencia de Compañías, Valores y Seguros del Ecuador.

## Metodología
Análisis descriptivo, sectorial y econométrico mediante R y RStudio.

## Herramientas
R, RStudio, Quarto y GitHub.

## Estado
Investigación académica en desarrollo.

## Reproducibilidad de la investigación

### Fuente de información

Superintendencia de Compañías, Valores y Seguros del Ecuador (SCVS).
Estados financieros correspondientes al ejercicio fiscal 2024.

Página oficial de consulta: https://appscvsgen.supercias.gob.ec/consultaCompanias/societario/estadosFinancierosPorRamo.jsf

Enlace directo de descarga:
https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2024.zip

Archivo original: estadosFinancieros_2024.zip.

Tamaño del archivo original: 32.908.604 bytes.
https://appscvsmovil.supercias.gob.ec/PortalInformacion/sector_societario.html

Archivos originales requeridos:

- balances_2024_1.txt
- catalogo_2024_1.txt

Fecha de descarga estimada: 6 de noviembre de 2026, según los metadatos del archivo original en Windows. Fecha de creación local: 14:48:55. Última modificación: 14:49:11. La URL original fue recuperada mediante Zone.Identifier.
Fecha exacta de descarga y ruta específica: pendientes de confirmación.

Los archivos originales deben colocarse en la carpeta 01_datos_financieros.
La base financiera no se distribuye mediante este repositorio.

### Entorno de trabajo

- R 4.5.0
- Quarto 1.10.18
- Dependencias registradas en renv.lock

### Instrucciones de reproducción

Abrir el proyecto RStudio desde su archivo .Rproj.

Restaurar las dependencias:

```r
install.packages("renv")
renv::restore()
```

Ejecutar el script maestro:

```r
source("ejecutar_proyecto.R")
```

Generar el artículo:

```r
system("quarto render 10_articulo/articulo_finanzas.qmd --to html")
```

### Estructura de los scripts

| Script | Función |
|---|---|
| 01_importacion.R | Importación de balances y catálogo |
| 02_limpieza.R | Depuración y registro de exclusiones |
| 03_indicadores.R | Construcción de indicadores financieros |
| 03b_winsorizacion.R | Tratamiento de valores extremos |
| 04_analisis_descriptivo.R | Estadísticas descriptivas |
| 05_analisis_sectorial.R | Diagnóstico sectorial |
| 05b_analisis_empresarial.R | Diagnóstico empresarial |
| 06_modelos_econometricos.R | Estimaciones MCO y errores robustos |
| 07_robustez.R | Pruebas de robustez |
| 08_graficos.R | Reproducción de gráficos |
| 09_auditoria_metodologica.R | Auditoría y pruebas de sensibilidad |

### Selección de la muestra

- Base original: 148.090 registros.
- Exclusión por activos iguales a cero: 3.052.
- Exclusión por diferencias contables: 4.
- Muestra depurada: 145.034 empresas.
- Exclusión del sector U en el modelo principal: 1.
- Muestra econométrica principal: 145.033 empresas.

Los resultados generados se almacenan en 08_tablas y 07_graficos/reproducidos.

Las estimaciones representan asociaciones estadísticas y no efectos causales.


### Verificacion de reproducibilidad

 El 1 de diciembre de 2026 se ejecuto satisfactoriamente el script maestro mediante Rscript, sin restaurar el espacio de trabajo previo.
 La ejecucion reprodujo los indicadores, tablas, graficos, modelos econometricos y pruebas de sensibilidad.
