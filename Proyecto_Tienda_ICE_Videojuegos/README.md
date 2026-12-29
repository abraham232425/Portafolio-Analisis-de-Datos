# Tienda ICE: ¿qué videojuegos conviene promocionar?

![Python](https://img.shields.io/badge/Python-1F3A5F?style=flat-square&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-1F3A5F?style=flat-square&logo=pandas&logoColor=white)
![SciPy](https://img.shields.io/badge/SciPy-1F3A5F?style=flat-square&logo=scipy&logoColor=white)
![Matplotlib](https://img.shields.io/badge/Matplotlib-1F3A5F?style=flat-square)
![Jupyter](https://img.shields.io/badge/Jupyter-1F3A5F?style=flat-square&logo=jupyter&logoColor=white)

> **Resultado:** PS4 vendió **73% más** que la segunda plataforma, y un shooter típico vende **cuatro veces** lo que uno de acción. Japón necesita su propia campaña.

## Problema de negocio
ICE, tienda online de videojuegos, planea su campaña publicitaria de 2017 y necesita saber en qué plataformas, géneros y regiones invertir.

## Datos
16,715 registros de videojuegos de 1980 a 2016, con ventas por región, reseñas y clasificación ESRB. El análisis principal usa los **2,233 juegos de 2013 a 2016**.

## Metodología
1. Limpieza: tipos de datos, valores `tbd` y nulos, con cada decisión justificada.
2. Evolución de la industria y elección del periodo relevante.
3. Análisis de plataformas, géneros, reseñas y regiones.
4. Pruebas de hipótesis (t de Welch).

## Hallazgos

**PS4 y Xbox One reemplazaron a la generación anterior.** PS4 suma 314 millones de copias en el periodo.

![Tendencia de ventas por plataforma](imagenes/03_tendencia_plataformas.png)

**El género que más vende en total no es el que más vende por juego.** Acción lidera por cantidad de títulos (766); shooter, por ventas de cada uno.

![Mediana de ventas por género](imagenes/06_generos.png)

**La crítica se relaciona con las ventas; los usuarios, casi no.** En PS4 la correlación es de 0.41 y -0.03.

![Reseñas y ventas en PS4](imagenes/05_resenas_ventas.png)

**Japón es otro mercado.** La 3DS reúne el 48% de sus ventas y los juegos de rol el 36%.

![Plataformas por región](imagenes/07_plataformas_region.png)

## Recomendaciones
1. **Concentrar el presupuesto en PS4**, con Xbox One como complemento en Norteamérica.
2. **Dar prioridad a los shooters** y a los juegos con buena crítica.
3. **Crear una campaña propia para Japón**, centrada en 3DS y juegos de rol.

## Limitaciones
- Las ventas se agrupan por año de lanzamiento, no por año de venta.
- Los datos de 2016 podrían estar incompletos.
- Más de la mitad de los juegos no tiene reseñas.

## Cómo ejecutarlo
```bash
git clone https://github.com/abraham232425/Portafolio-Analisis-de-Datos.git
cd Portafolio-Analisis-de-Datos/Proyecto_Tienda_ICE_Videojuegos
pip install -r requirements.txt
jupyter notebook Proyecto_Tienda_ICE_Videojuegos.ipynb
```

---
Proyecto desarrollado durante mi formación en TripleTen, con datos proporcionados por el programa.

**Abraham Gómez** · [GitHub](https://github.com/abraham232425) · [LinkedIn](https://www.linkedin.com/in/abraham-gomez-rangel)
