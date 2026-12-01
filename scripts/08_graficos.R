# Script 08: Generacion de graficos
# Ecuador, 2024

source("scripts/05_analisis_sectorial.R")
source("scripts/05b_analisis_empresarial.R")
library(ggplot2)

# Carpeta para graficos reproducidos
ruta <- "07_graficos/reproducidos"
dir.create(ruta, recursive = TRUE, showWarnings = FALSE)

# Seleccionar los 18 sectores principales
sectores <- copy(tabla_sectorial_reproducida[Empresas >= 100])

# Grafico 1: Endeudamiento y ROA
g1 <- ggplot(base_winsorizada,
  aes(x = endeudamiento_w, y = roa_w)) +
  geom_point(color = "steelblue", alpha = 0.08, size = 0.6) +
  geom_smooth(method = "lm", formula = y ~ x,
              color = "red", se = FALSE) +
  labs(title = "Endeudamiento y rentabilidad empresarial",
       subtitle = "Ecuador, 2024",
       x = "Endeudamiento (%)", y = "ROA (%)") +
  theme_bw()

# Grafico 2: Endeudamiento sectorial
g2 <- ggplot(sectores,
  aes(x = reorder(RAMA_ACTIVIDAD, Endeudamiento_medio),
      y = Endeudamiento_medio)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "Endeudamiento promedio por sector",
       subtitle = "Ecuador, 2024",
       x = "Sector economico", y = "Endeudamiento (%)") +
  theme_bw()

# Grafico 3: ROA sectorial
g3 <- ggplot(sectores,
  aes(x = reorder(RAMA_ACTIVIDAD, ROA_medio),
      y = ROA_medio)) +
  geom_col(fill = "firebrick") +
  coord_flip() +
  labs(title = "Rentabilidad promedio por sector",
       subtitle = "Ecuador, 2024",
       x = "Sector economico", y = "ROA (%)") +
  theme_bw()

# Grafico 4: ROA promedio por endeudamiento
g4 <- ggplot(tabla_empresarial_rep,
  aes(x = grupo_deuda, y = ROA_promedio,
      fill = grupo_deuda)) +
  geom_col() +
  scale_fill_manual(values = c("steelblue",
    "seagreen3", "orange", "firebrick")) +
  labs(title = "ROA promedio por nivel de endeudamiento",
       subtitle = "Ecuador, 2024",
       x = "Nivel de endeudamiento", y = "ROA promedio (%)") +
  theme_bw() +
  theme(legend.position = "none")

# Grafico 5: ROA mediano por endeudamiento
g5 <- ggplot(tabla_empresarial_rep,
  aes(x = grupo_deuda, y = ROA_mediano,
      fill = grupo_deuda)) +
  geom_col() +
  scale_fill_manual(values = c("steelblue",
    "seagreen3", "orange", "firebrick")) +
  labs(title = "ROA mediano por nivel de endeudamiento",
       subtitle = "Ecuador, 2024",
       x = "Nivel de endeudamiento", y = "ROA mediano (%)") +
  theme_bw() +
  theme(legend.position = "none")

# Etiquetas de los sectores economicos
nombres <- unique(base_indicadores[, c("RAMA_ACTIVIDAD", "DESCRIPCION_RAMA")])
etiquetas <- setNames(nombres$DESCRIPCION_RAMA, nombres$RAMA_ACTIVIDAD)
etiquetas <- setNames(tolower(etiquetas), names(etiquetas))
etiquetas <- setNames(vapply(etiquetas, function(x) paste(strwrap(x, width = 35), collapse = "\n"), character(1)), names(etiquetas))
g2 <- g2 + scale_x_discrete(labels = etiquetas) + theme(axis.text.y = element_text(size = 8))
g3 <- g3 + scale_x_discrete(labels = etiquetas) + theme(axis.text.y = element_text(size = 8))

# Guardar los cinco graficos
ggsave(file.path(ruta, "grafico1_endeudamiento_roa.png"),
       g1, width = 9, height = 6, dpi = 300)
ggsave(file.path(ruta, "grafico2_endeudamiento_sectorial.png"),
       g2, width = 12, height = 10, dpi = 300)
ggsave(file.path(ruta, "grafico3_roa_sectorial.png"),
       g3, width = 12, height = 10, dpi = 300)
ggsave(file.path(ruta, "grafico4_roa_nivel_endeudamiento.png"),
       g4, width = 9, height = 6, dpi = 300)
ggsave(file.path(ruta, "grafico5_roa_mediano_endeudamiento.png"),
       g5, width = 9, height = 6, dpi = 300)

print(list.files(ruta))
