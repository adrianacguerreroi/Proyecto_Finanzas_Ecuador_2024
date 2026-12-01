# Script 09: Auditoria metodologica
# Endeudamiento y rentabilidad empresarial
# Ecuador, 2024

source("scripts/07_robustez.R")

# 1. Auditoria de activos y pasivos

auditoria_activos <- data.frame(
  Condicion = c(
    "Activos iguales a cero",
    "Activos negativos",
    "Activos positivos menores a 1 USD",
    "Activos positivos menores a 1000 USD",
    "Pasivos negativos",
    "Pasivos superiores a los activos"),
  Empresas = c(
    sum(balances_originales$CUENTA_1 == 0),
    sum(balances_originales$CUENTA_1 < 0),
    sum(base_depurada$CUENTA_1 < 1),
    sum(base_depurada$CUENTA_1 < 1000),
    sum(balances_originales$CUENTA_2 < 0),
    sum(base_depurada$CUENTA_2 > base_depurada$CUENTA_1)
  )
)

print(auditoria_activos)

write.csv(auditoria_activos,
  "08_tablas/auditoria_activos.csv",
  row.names = FALSE)

# 2. Auditoria de valores extremos
percentiles <- c(0, 0.01, 0.05, 0.50, 0.95, 0.99, 1)
tabla_percentiles <- data.frame(
  Percentil = percentiles * 100,
  Endeudamiento = quantile(base_indicadores$endeudamiento, percentiles),
  ROA = quantile(base_indicadores$roa, percentiles)
)
print(tabla_percentiles)
write.csv(tabla_percentiles, "08_tablas/auditoria_percentiles.csv", row.names = FALSE)

# 3. Auditoria del denominador comun
base_auditoria <- copy(base_winsorizada)
base_auditoria[, rango_activos := cut(
  CUENTA_1,
  breaks = c(0, 1, 1000, 10000, 100000, Inf),
  labels = c("Menos de 1 USD", "1 a menos de 1000",
    "1000 a menos de 10000", "10000 a menos de 100000",
    "100000 USD o mas"),
  right = FALSE
)]
auditoria_denominador <- base_auditoria[, .(
  Empresas = .N,
  Activos_medianos = median(CUENTA_1),
  Endeudamiento_medio = mean(endeudamiento),
  ROA_medio = mean(roa),
  Correlacion_original = cor(endeudamiento, roa),
  Correlacion_winsorizada = cor(endeudamiento_w, roa_w)
), by = rango_activos]
setorder(auditoria_denominador, rango_activos)
print(auditoria_denominador)
write.csv(auditoria_denominador, "08_tablas/auditoria_denominador.csv", row.names = FALSE)

# 4. Modelo alternativo sin denominador comun
modelo_niveles <- lm(
  CUENTA_707 ~ CUENTA_2 + CUENTA_1 + sector,
  data = muestra2
)
robusto_niveles <- coeftest(modelo_niveles,
  vcov. = vcovHC(modelo_niveles, type = "HC1"))
print(robusto_niveles)
write.csv(robusto_niveles, "08_tablas/modelo_niveles.csv")

# 5. Sensibilidad de la winsorizacion
tabla_sensibilidad_winsor <- do.call(rbind,
  lapply(c(0.005, 0.01, 0.025, 0.05), function(p) {
    datos <- copy(muestra2)
    datos[, deuda_alt := winsorizar(endeudamiento,
      quantile(endeudamiento, c(p, 1-p)))]
    datos[, roa_alt := winsorizar(roa,
      quantile(roa, c(p, 1-p)))]
    modelo_alt <- lm(
      roa_alt ~ deuda_alt + tamano + sector,
      data = datos)
    data.frame(
      Percentil_inferior = p * 100,
      Percentil_superior = (1-p) * 100,
      t(extraer_resultados(modelo_alt, "deuda_alt"))
    )
  })
)
print(tabla_sensibilidad_winsor)
write.csv(tabla_sensibilidad_winsor,
  "08_tablas/sensibilidad_winsorizacion.csv", row.names = FALSE)

# 6. Heterocedasticidad y prueba de Wald
prueba_bp <- bptest(modelo2_rep)
print(prueba_bp)
modelo_sin_sector <- lm(
  roa_w ~ endeudamiento_w + tamano,
  data = muestra2)
prueba_sector <- waldtest(
  modelo_sin_sector, modelo2_rep,
  vcov = function(x) vcovHC(x, type = "HC1"),
  test = "F")
print(prueba_sector)
capture.output(prueba_bp, prueba_sector,
  file = "08_tablas/pruebas_econometricas.txt")

# 7. Observaciones influyentes
distancia_cook <- cooks.distance(modelo2_rep)
umbral_cook <- 4 / nobs(modelo2_rep)
auditoria_cook <- data.frame(
  Observaciones = nobs(modelo2_rep),
  Umbral = umbral_cook,
  Distancia_maxima = max(distancia_cook),
  Influyentes = sum(distancia_cook > umbral_cook),
  Porcentaje = mean(distancia_cook > umbral_cook)*100)
print(auditoria_cook)
write.csv(auditoria_cook,
  "08_tablas/auditoria_cook.csv", row.names = FALSE)
muestra_sin_influyentes <- copy(
  muestra2[distancia_cook <= umbral_cook])
muestra_sin_influyentes[, sector := droplevels(sector)]
modelo_sin_influyentes <- lm(
  roa_w ~ endeudamiento_w + tamano + sector,
  data = muestra_sin_influyentes)
tabla_sensibilidad_cook <- rbind(
  Original = extraer_resultados(modelo2_rep, "endeudamiento_w"),
  Sin_influyentes = extraer_resultados(
    modelo_sin_influyentes, "endeudamiento_w"))
print(tabla_sensibilidad_cook)
write.csv(tabla_sensibilidad_cook,
  "08_tablas/sensibilidad_cook.csv")


# 8. Sensibilidad de las exclusiones
modelo_con_U <- lm(
  roa_w ~ endeudamiento_w + tamano + sector,
  data = base_winsorizada)

muestra_sector_valido <- copy(
  muestra2[!is.na(RAMA_ACTIVIDAD) &
    trimws(RAMA_ACTIVIDAD) != ""])
muestra_sector_valido[, sector := droplevels(sector)]
modelo_sector_valido <- lm(
  roa_w ~ endeudamiento_w + tamano + sector,
  data = muestra_sector_valido)

base_tolerancia <- copy(
  base_limpia[abs(diferencia_contable) <= 1])
base_tolerancia[, `:=`(
  endeudamiento = CUENTA_2 / CUENTA_1 * 100,
  roa = CUENTA_707 / CUENTA_1 * 100,
  tamano = log(CUENTA_1),
  sector = factor(RAMA_ACTIVIDAD))]
base_tolerancia[, endeudamiento_w :=
  winsorizar(endeudamiento, limites_deuda)]
base_tolerancia[, roa_w :=
  winsorizar(roa, limites_roa)]
base_tolerancia <- base_tolerancia[RAMA_ACTIVIDAD != "U"]
base_tolerancia[, sector := droplevels(sector)]
modelo_tolerancia <- lm(
  roa_w ~ endeudamiento_w + tamano + sector,
  data = base_tolerancia)

tabla_sensibilidad_exclusiones <- rbind(
  Principal = extraer_resultados(modelo2_rep, "endeudamiento_w"),
  Con_sector_U = extraer_resultados(modelo_con_U, "endeudamiento_w"),
  Sin_sector_vacio = extraer_resultados(modelo_sector_valido, "endeudamiento_w"),
  Tolerancia_1_USD = extraer_resultados(modelo_tolerancia, "endeudamiento_w"))
print(tabla_sensibilidad_exclusiones)
write.csv(tabla_sensibilidad_exclusiones,
  "08_tablas/sensibilidad_exclusiones.csv")

# 9. Verificacion del sector U
indices_hat <- which(hatvalues(modelo_con_U) > 0.999999)
auditoria_sector_U <- base_winsorizada[indices_hat, .(
  EXPEDIENTE, RAMA_ACTIVIDAD, CUENTA_1)]
auditoria_sector_U[, Apalancamiento :=
  unname(hatvalues(modelo_con_U)[indices_hat])]
print(auditoria_sector_U)
print(max(hatvalues(modelo2_rep)))
write.csv(auditoria_sector_U,
  "08_tablas/auditoria_sector_U.csv", row.names = FALSE)
