"""Crea las gráficas del README a partir de los resultados de las consultas SQL."""
import matplotlib.pyplot as plt
import pandas as pd

AZUL, NARANJA, GRIS, TINTA = "#2a78d6", "#eb6834", "#a3adba", "#1f2937"
plt.rcParams.update({
    "figure.figsize": (9, 5), "savefig.dpi": 160, "font.size": 11, "text.color": TINTA, "axes.labelcolor": TINTA,
    "axes.titlesize": 14, "axes.titleweight": "bold", "axes.titlelocation": "left", "axes.titlepad": 14,
    "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": "#c5ccd5",
    "axes.grid": True, "axes.axisbelow": True, "grid.color": "#e8ebef",
    "xtick.color": "#4b5563", "ytick.color": "#4b5563",
})


def guardar(nombre):
    plt.tight_layout()
    plt.savefig(f"imagenes/{nombre}.png", facecolor="white")
    plt.close()


# 1. Ventas mensuales
d = pd.read_csv("resultados/01_ventas_mensuales.csv", parse_dates=["mes"])
fig, eje = plt.subplots()
eje.plot(d["mes"], d["ventas"] / 1e6, color=AZUL, lw=2.2, marker="o", ms=5)
pico = d.loc[d["ventas"].idxmax()]
eje.annotate(f"Noviembre 2017: R$ {pico['ventas'] / 1e6:.2f} M", (pico["mes"], pico["ventas"] / 1e6),
             xytext=(-10, 6), textcoords="offset points", ha="right")
eje.set(title="Las ventas crecieron en 2017 y se estabilizaron en 2018", ylabel="Ventas (millones de reales)", ylim=(0, 1.15))
guardar("01_ventas_mensuales")

# 2. Calificación según el retraso
d = pd.read_csv("resultados/04_retraso_y_calificacion.csv")
etiquetas = d["entrega"].str[3:].str.replace(" tarde", "\ntarde")
fig, eje = plt.subplots()
barras = eje.bar(etiquetas, d["calificacion_promedio"], color=[AZUL] + [NARANJA] * 4, width=0.6)
eje.bar_label(barras, fmt="%.2f", padding=3, fontweight="bold")
eje.set(title="Un retraso de más de 3 días hunde la calificación", ylabel="Calificación promedio (1 a 5)", ylim=(0, 5))
eje.grid(axis="x", visible=False)
guardar("02_retraso_calificacion")

# 3. Retrasos por estado
d = pd.read_csv("resultados/05_retrasos_por_estado.csv")
fig, eje = plt.subplots()
eje.scatter(d["entregados"], d["pct_tarde"], s=60, color=[NARANJA if e == "RJ" else GRIS for e in d["estado"]])
nombres = {"RJ": "Río de Janeiro", "SP": "São Paulo", "MG": "Minas Gerais", "AL": "Alagoas", "MA": "Maranhão", "BA": "Bahía"}
for _, f in d[d["estado"].isin(nombres)].iterrows():
    arriba = f["estado"] in ("SP", "MG")
    eje.annotate(nombres[f["estado"]], (f["entregados"], f["pct_tarde"]), xytext=(0, 9) if arriba else (9, 0),
                 textcoords="offset points", va="bottom" if arriba else "center", ha="center" if arriba else "left",
                 fontweight="bold" if f["estado"] == "RJ" else "normal")
eje.set_xscale("log")
eje.set_xticks([300, 1000, 3000, 10000, 40000], ["300", "1,000", "3,000", "10,000", "40,000"])
eje.minorticks_off()
eje.set(title="Río de Janeiro combina muchos pedidos y muchos retrasos", xlabel="Pedidos entregados (escala logarítmica)",
        ylabel="% de pedidos que llegan tarde", ylim=(0, 24))
guardar("03_retrasos_estado")

# 4. Concentración de ventas por vendedor
d = pd.read_csv("resultados/07_concentracion_vendedores.csv")
fig, eje = plt.subplots()
barras = eje.bar(d["decil"].astype(str), d["pct_ventas"], color=[AZUL] + [GRIS] * 9, width=0.65)
eje.bar_label(barras, fmt="%.1f%%", padding=3)
eje.set(title="El 10% de los vendedores genera dos tercios de las ventas", xlabel="Grupos de vendedores, de mayor a menor venta (10% cada uno)",
        ylabel="% de las ventas", ylim=(0, 75))
eje.grid(axis="x", visible=False)
guardar("04_concentracion_vendedores")
