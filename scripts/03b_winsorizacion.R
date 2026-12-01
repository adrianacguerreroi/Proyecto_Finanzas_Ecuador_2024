# Script 03b: Tratamiento de valores extremos
# Ecuador, 2024

source("scripts/03_indicadores.R")

# Conservar los indicadores originales
base_winsorizada <- copy(base_indicadores)

# Calcular percentiles 1 y 99
limites_deuda <- quantile(
  base_winsorizada$endeudamiento, c(0.01, 0.99))

limites_roa <- quantile(
  base_winsorizada$roa, c(0.01, 0.99))

# Funcion de winsorizacion
winsorizar <- function(x, limites) {
  pmin(pmax(x, limites[1]), limites[2])
}

# Aplicar winsorizacion
base_winsorizada[, endeudamiento_w :=
  winsorizar(endeudamiento, limites_deuda)]

base_winsorizada[, roa_w :=
  winsorizar(roa, limites_roa)]

# Registrar observaciones modificadas
auditoria_winsor <- data.frame(
  Variable = c("Endeudamiento", "ROA"),
  Percentil_1 = c(limites_deuda[1], limites_roa[1]),
  Percentil_99 = c(limites_deuda[2], limites_roa[2]),
  Modificadas = c(
    sum(base_winsorizada$endeudamiento !=
        base_winsorizada$endeudamiento_w),
    sum(base_winsorizada$roa !=
        base_winsorizada$roa_w))
)

print(auditoria_winsor)
print(dim(base_winsorizada))

write.csv(auditoria_winsor,
  "08_tablas/auditoria_winsorizacion.csv",
  row.names = FALSE)
