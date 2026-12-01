# Script 07: Pruebas de robustez
# Ecuador, 2024

source("scripts/06_modelos_econometricos.R")

# Modelo con indicadores originales
modelo_original_rep <- lm(
  roa ~ endeudamiento + tamano + sector,
  data = muestra2)

# Modelo con activos mayores o iguales a 1000 USD
muestra_sensibilidad <- copy(muestra2[CUENTA_1 >= 1000])
muestra_sensibilidad[, sector := droplevels(sector)]

modelo_sensibilidad_rep <- lm(
  roa ~ endeudamiento + tamano + sector,
  data = muestra_sensibilidad)

# Funcion para extraer resultados robustos
extraer_resultados <- function(modelo, variable) {
  matriz <- vcovHC(modelo, type = "HC1")
  resultado <- coeftest(modelo, vcov. = matriz)
  beta <- resultado[variable, 1]
  ee <- resultado[variable, 2]
  critico <- qt(0.975, df.residual(modelo))
  c(Coeficiente = beta,
    Error_estandar = ee,
    Valor_p = resultado[variable, 4],
    IC95_inferior = beta - critico * ee,
    IC95_superior = beta + critico * ee,
    Observaciones = nobs(modelo),
    R2 = summary(modelo)$r.squared)
}

# Construir tabla de robustez
tabla_robustez_rep <- data.frame(
  Modelo = c("Winsorizado",
             "Original",
             "Activos >= 1000 USD"),
  rbind(
    extraer_resultados(modelo2_rep, "endeudamiento_w"),
    extraer_resultados(modelo_original_rep, "endeudamiento"),
    extraer_resultados(modelo_sensibilidad_rep, "endeudamiento")
  )
)

print(tabla_robustez_rep)

# Exportar resultados
write.csv(tabla_robustez_rep,
  "08_tablas/tabla_robustez_reproducida.csv",
  row.names = FALSE)
