# Script 01: Importacion de datos financieros
# Ecuador, 2024
# Autores: Jose Ordonez, Lisbeth Jimenez y Adriana Guerrero

library(data.table)

ruta_balances <- "01_datos_financieros/balances_2024_1.txt"
ruta_catalogo <- "01_datos_financieros/catalogo_2024_1.txt"

columnas <- c("AÑO", "EXPEDIENTE", "RUC", "NOMBRE",
              "RAMA_ACTIVIDAD", "DESCRIPCION_RAMA", "CIIU",
              "CUENTA_1", "CUENTA_2", "CUENTA_3", "CUENTA_707")

# Importar balances financieros
balances_originales <- fread(
  ruta_balances,
  sep = "\t",
  dec = ",",
  encoding = "Latin-1",
  quote = "",
  header = TRUE,
  select = columnas,
  colClasses = list(character = c("RUC", "EXPEDIENTE"))
)

# Importar catalogo contable
catalogo_original <- fread(
  ruta_catalogo,
  sep = "\t",
  encoding = "Latin-1",
  quote = "",
  header = FALSE,
  colClasses = "character",
  col.names = c("codigo", "descripcion")
)

# Verificar dimensiones y periodo
print(dim(balances_originales))
print(dim(catalogo_original))
print(table(balances_originales$AÑO))

# Validar cuentas contables
print(catalogo_original[codigo %in% c("1", "2", "3", "707")])
