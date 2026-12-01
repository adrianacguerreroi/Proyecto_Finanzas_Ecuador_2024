# Analisis por grupos de endeudamiento

source("scripts/03b_winsorizacion.R")

base_grupos <- copy(base_winsorizada)

base_grupos[, grupo_deuda := fifelse(
  endeudamiento == 0, "1. Sin deuda",
  fifelse(endeudamiento <= 50,
  "2. Hasta 50%",
  fifelse(endeudamiento <= 100,
  "3. Entre 50% y 100%",
  "4. Mas de 100%")))]

tabla_empresarial_rep <- base_grupos[, .(
  Empresas = .N,
  Endeudamiento_promedio = mean(endeudamiento_w),
  ROA_promedio = mean(roa_w),
  ROA_mediano = median(roa_w)
), by = grupo_deuda]

setorder(tabla_empresarial_rep, grupo_deuda)

print(tabla_empresarial_rep)
print(sum(tabla_empresarial_rep$Empresas))

write.csv(tabla_empresarial_rep,
  "08_tablas/tabla_empresarial_reproducida.csv",
  row.names = FALSE)
