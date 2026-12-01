# Script 05: Analisis sectorial
# Ecuador, 2024

source("scripts/03b_winsorizacion.R")

# Estadisticas por sector economico
tabla_sectorial_reproducida <- base_winsorizada[, .(
  Empresas = .N,
  Endeudamiento_medio = mean(endeudamiento_w),
  Endeudamiento_mediano = median(endeudamiento_w),
  ROA_medio = mean(roa_w),
  ROA_mediano = median(roa_w)
), by = .(RAMA_ACTIVIDAD, DESCRIPCION_RAMA)]

# Ordenar por numero de empresas
setorder(tabla_sectorial_reproducida, -Empresas)

print(tabla_sectorial_reproducida)

# Verificar total de empresas
print(sum(tabla_sectorial_reproducida$Empresas))

# Exportar tabla sectorial
write.csv(tabla_sectorial_reproducida,
  "08_tablas/tabla_sectorial_reproducida.csv",
  row.names = FALSE)
