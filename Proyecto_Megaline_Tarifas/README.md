# Megaline: ¿qué tarifa genera más ingresos?

![Python](https://img.shields.io/badge/Python-1F3A5F?style=flat-square&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-1F3A5F?style=flat-square&logo=pandas&logoColor=white)
![SciPy](https://img.shields.io/badge/SciPy-1F3A5F?style=flat-square&logo=scipy&logoColor=white)
![Matplotlib](https://img.shields.io/badge/Matplotlib-1F3A5F?style=flat-square)
![Jupyter](https://img.shields.io/badge/Jupyter-1F3A5F?style=flat-square&logo=jupyter&logoColor=white)

> **Resultado:** Ultimate aporta **\$72.31** al mes por cliente, un **19% más** que Surf (\$60.71), y su ingreso es mucho más predecible.

## Problema de negocio
Megaline, operador de telecomunicaciones, ofrece dos tarifas de prepago: **Surf** (\$20) y **Ultimate** (\$70). El departamento comercial necesita saber cuál genera más ingresos por cliente para repartir su presupuesto de publicidad.

## Datos
500 clientes y su actividad de 2018: 137,735 llamadas, 104,825 sesiones de internet y 76,051 mensajes.

## Metodología
1. Revisión de calidad: nulos y duplicados.
2. Consumo mensual por cliente, con las reglas de redondeo de la empresa.
3. Cálculo del ingreso: tarifa base más cargos por exceso.
4. Análisis exploratorio y visualización.
5. Pruebas de hipótesis (t de Welch), por mes y por cliente.

## Hallazgos

| | Surf | Ultimate |
|---|---|---|
| Ingreso mensual promedio | \$60.71 | **\$72.31** |
| Ingreso mensual mediano | \$40.36 | \$70.00 |
| Desviación estándar | \$55.39 | **\$11.40** |
| Meses con cargos adicionales | 72.6% | 5.7% |

**Surf depende de los cargos por exceso.** Los cargos por datos son el 63.7% de su ingreso.

![Origen de los ingresos por plan](imagenes/03_origen_ingresos.png)

**El consumo es casi igual en ambos planes**, unos 430 minutos y 17 GB al mes. Lo que cambia es cómo se cobra.

![Consumo promedio por plan](imagenes/01_consumo_promedio.png)

**La diferencia de ingresos es estadísticamente significativa** (p < 0.001). En cambio, no hay evidencia sólida de que los clientes de Nueva York-Nueva Jersey generen un ingreso distinto (p = 0.441 por cliente).

## Recomendaciones
1. **Dirigir la publicidad a Ultimate.**
2. **Probar el cambio a Ultimate** con clientes de Surf que ya pagan más de \$70 al mes.
3. **Evaluar un plan intermedio** de unos 20 GB: el consumo típico supera los 15 GB de Surf y queda lejos de los 30 GB de Ultimate.

## Limitaciones
- Muestra de 500 clientes de un solo año; diez no registraron actividad.
- Se analizan ingresos, no ganancias: no hay datos de costos.

## Cómo ejecutarlo
```bash
git clone https://github.com/abraham232425/Portafolio-Analisis-de-Datos.git
cd Portafolio-Analisis-de-Datos/Proyecto_Megaline_Tarifas
pip install -r requirements.txt
jupyter notebook Proyecto_Megaline_Tarifas.ipynb
```

---
Proyecto desarrollado durante mi formación en TripleTen, con datos proporcionados por el programa.

**Abraham Gómez** · [GitHub](https://github.com/abraham232425) · [LinkedIn](https://www.linkedin.com/in/abraham-gomez-rangel)
