library(ggplot2)
dir.create("07_graficos/reproducidos", recursive=TRUE, showWarnings=FALSE)

g_brechas <- ggplot(brechas, aes(grupo, roa_w, fill=grupo)) +
 geom_col(width=0.6) +
 geom_text(aes(label=sprintf("%.2f %%",roa_w)),vjust=-0.5,size=5) +
 scale_fill_manual(values=c("#94A3B8","#3B82F6","#163B65")) +
 scale_y_continuous(expand=expansion(mult=c(0,0.15))) +
 labs(x="Tamaño empresarial relativo",y="ROA mediano (%)",
 title="Brechas de rentabilidad empresarial") +
 theme_minimal(base_size=13) + theme(legend.position="none")

ggsave("07_graficos/reproducidos/brechas_rentabilidad.png",
 g_brechas,width=8,height=5,dpi=300)

grupos <- levels(datos_nl$grupo)
curvas <- do.call(rbind,lapply(grupos,function(g){
 d <- subset(datos_nl,grupo==g)
 nuevo <- data.frame(
 endeudamiento_w=seq(0,quantile(d$endeudamiento_w,0.95),length.out=150),
 grupo=factor(g,levels=grupos),
 tamano=median(d$tamano),
 sector=names(which.max(table(datos_nl$sector))))
 nuevo$roa_estimado <- predict(modelo_grupos,newdata=nuevo)
 nuevo
}))

g_curvas <- ggplot(curvas,aes(endeudamiento_w,roa_estimado,color=grupo)) +
 geom_line(linewidth=1.2) +
 geom_hline(yintercept=0,linetype="dashed") +
 scale_color_manual(values=c("#64748B","#2563EB","#163B65")) +
 labs(title="Endeudamiento y rentabilidad por tamaño",
 x="Endeudamiento (%)",y="ROA estimado (%)",color="Tamaño relativo") +
 theme_minimal(base_size=13)

ggsave("07_graficos/reproducidos/curvas_no_lineales.png",
 g_curvas,width=9,height=6,dpi=300)
