# Script 03: Indicadores financieros
# Ecuador, 2024

source("scripts/02_limpieza.R")

base_indicadores <- copy(base_depurada)

# Endeudamiento empresarial
base_indicadores[, endeudamiento := CUENTA_2 / CUENTA_1 * 100]

# Rentabilidad sobre activos
base_indicadores[, roa := CUENTA_707 / CUENTA_1 * 100]

# Tamano empresarial
base_indicadores[, tamano := log(CUENTA_1)]

# Sector economico
base_indicadores[, sector := factor(RAMA_ACTIVIDAD)]

# Verificacion
print(dim(base_indicadores))
print(summary(base_indicadores$endeudamiento))
print(summary(base_indicadores$roa))
print(sum(!is.finite(base_indicadores$endeudamiento)))
print(sum(!is.finite(base_indicadores$roa)))
