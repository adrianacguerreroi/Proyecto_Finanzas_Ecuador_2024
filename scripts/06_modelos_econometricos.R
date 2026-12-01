# Script 06: Modelos econometricos
# Ecuador, 2024

source("scripts/03b_winsorizacion.R")

library(lmtest)
library(sandwich)

# Reconstruir las muestras originales
muestra1 <- copy(base_winsorizada)
muestra2 <- copy(muestra1[sector != "U"])
muestra2[, sector := droplevels(sector)]

# Modelo 1: Regresion simple
modelo1_rep <- lm(
  roa_w ~ endeudamiento_w,
  data = muestra1)

# Modelo 2: Regresion con controles
modelo2_rep <- lm(
  roa_w ~ endeudamiento_w + tamano + sector,
  data = muestra2)

# Errores estandar robustos HC1
robusto1_rep <- coeftest(modelo1_rep,
  vcov. = vcovHC(modelo1_rep, type = "HC1"))

robusto2_rep <- coeftest(modelo2_rep,
  vcov. = vcovHC(modelo2_rep, type = "HC1"))

# Resultados econometricos
print(robusto1_rep)
print(robusto2_rep)

# Numero de observaciones
print(nobs(modelo1_rep))
print(nobs(modelo2_rep))

# Coeficientes de determinacion
print(summary(modelo1_rep)$r.squared)
print(summary(modelo2_rep)$r.squared)

# Exportar resultados
write.csv(robusto1_rep,
  "08_tablas/modelo1_reproducido.csv")

write.csv(robusto2_rep,
  "08_tablas/modelo2_reproducido.csv")

# Generar tabla ANOVA convencional
tabla_anova_rep <- anova(modelo2_rep)
print(tabla_anova_rep)
write.csv(tabla_anova_rep, "08_tablas/tabla_anova_reproducida.csv")

# Resumen de los modelos econometricos
resumen_modelos <- data.frame(
  Modelo = c("Modelo 1", "Modelo 2"),
  R2 = c(summary(modelo1_rep)$r.squared,
         summary(modelo2_rep)$r.squared),
  Observaciones = c(nobs(modelo1_rep), nobs(modelo2_rep)))
write.csv(resumen_modelos, "08_tablas/resumen_modelos.csv", row.names = FALSE)
