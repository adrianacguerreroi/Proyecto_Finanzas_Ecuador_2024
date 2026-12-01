datos_nl <- model.frame(modelo2_rep)
datos_nl$grupo <- cut(datos_nl$tamano,
 breaks = quantile(datos_nl$tamano, c(0,1/3,2/3,1)),
 include.lowest = TRUE,
 labels = c("Menor","Mediano","Mayor"))

modelo_nl <- lm(roa_w ~ endeudamiento_w +
 I(endeudamiento_w^2) + tamano + sector,
 data = datos_nl)

modelo_grupos <- lm(roa_w ~ (endeudamiento_w +
 I(endeudamiento_w^2))*grupo + tamano + sector,
 data = datos_nl)

guardar_modelo <- function(modelo, archivo) {
 x <- lmtest::coeftest(modelo,
 vcov. = sandwich::vcovHC(modelo,type="HC1"))
 write.csv(as.data.frame(unclass(x)),archivo)
}

guardar_modelo(modelo_nl,
 "08_tablas/modelo_no_lineal.csv")
guardar_modelo(modelo_grupos,
 "08_tablas/modelo_heterogeneidad.csv")

brechas <- aggregate(cbind(roa_w,endeudamiento_w)
 ~ grupo,data=datos_nl,FUN=median)
write.csv(brechas,
 "08_tablas/brechas_rentabilidad.csv",row.names=FALSE)

capture.output({
 print(table(datos_nl$grupo))
 print(exp(quantile(datos_nl$tamano,c(0,1/3,2/3,1))))
 print(kruskal.test(roa_w ~ grupo,data=datos_nl))
 print(pairwise.wilcox.test(datos_nl$roa_w,
 datos_nl$grupo,p.adjust.method="holm",exact=FALSE))
 print(range(datos_nl$endeudamiento_w))
 b <- coef(modelo_nl)
 print(-b[2]/(2*b[3]))
},file="08_tablas/pruebas_no_lineales.txt")
