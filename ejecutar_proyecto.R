# Script maestro del proyecto
# Endeudamiento y rentabilidad empresarial
# Ecuador, 2024

source("scripts/04_analisis_descriptivo.R")
source("scripts/08_graficos.R")
source("scripts/09_auditoria_metodologica.R")

capture.output(sessionInfo(),
  file = "08_tablas/entorno_R.txt")

message("Proceso de reproduccion finalizado")

source("scripts/10_analisis_no_lineal.R")

 source("scripts/11_graficos_no_lineales.R") 
