# Script 02: Limpieza de datos financieros
# Ecuador, 2024

source("scripts/01_importacion.R")

# 1. Seleccionar registros con activos positivos
base_limpia <- balances_originales[
  !is.na(CUENTA_1) & CUENTA_1 > 0
]

# 2. Verificar la ecuacion contable
base_limpia[, diferencia_contable :=
  round(CUENTA_2 + CUENTA_3 - CUENTA_1, 2)]

# 3. Reconstruir el criterio contable anterior
base_depurada <- base_limpia[
  abs(diferencia_contable) <= 0.01
]

# 4. Registrar las exclusiones
registro_exclusiones <- data.frame(
  Etapa = c("Base inicial",
            "Activos positivos",
            "Validacion contable"),
  Observaciones = c(nrow(balances_originales),
                    nrow(base_limpia),
                    nrow(base_depurada))
)

registro_exclusiones$Exclusiones <- c(
  0, -diff(registro_exclusiones$Observaciones)
)

print(registro_exclusiones)

# Guardar registro de limpieza
write.csv(registro_exclusiones,
          "08_tablas/registro_exclusiones.csv",
          row.names = FALSE)
