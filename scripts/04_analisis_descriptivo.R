# Script 04: Analisis descriptivo
# Ecuador, 2024

source("scripts/03b_winsorizacion.R")

# Funcion de estadisticas descriptivas
estadisticas <- function(x) {
  c(Observaciones = length(x),
    Media = mean(x),
    Mediana = median(x),
    Desviacion = sd(x),
    Minimo = min(x),
    Maximo = max(x))
}

# Construir tabla descriptiva
tabla_descriptiva <- data.frame(
  Variable = c("Endeudamiento", "ROA"),
  rbind(
    estadisticas(base_winsorizada$endeudamiento_w),
    estadisticas(base_winsorizada$roa_w)
  )
)

print(tabla_descriptiva)

# Exportar resultados reproducidos
write.csv(tabla_descriptiva,
  "08_tablas/tabla_descriptiva_reproducida.csv",
  row.names = FALSE)
