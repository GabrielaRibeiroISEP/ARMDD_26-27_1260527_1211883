from pathlib import Path
from decimal import Decimal, ROUND_HALF_UP
from urllib.request import urlopen
from io import BytesIO

import pandas as pd


# =====================================================
# 1. CONFIGURAÇÃO
# =====================================================

START_DATE = "2025-01-01"
END_DATE = "2025-12-31"

OUTPUT_FILE = (
    Path(__file__).resolve().parent
    / "ExchangeRates.csv"
)

PRECISION = Decimal("0.00000001")
ONE = Decimal("1.00000000")


# =====================================================
# 2. OBTER TAXAS DE CÂMBIO DO BCE
# =====================================================

# Inclui dias anteriores ao início do período
# para tratar feriados e fins de semana.

download_start = (
    pd.Timestamp(START_DATE)
    - pd.Timedelta(days=30)
).strftime("%Y-%m-%d")

url = (
    "https://data-api.ecb.europa.eu/service/data/"
    "EXR/D.GBP.EUR.SP00.A"
    f"?startPeriod={download_start}"
    f"&endPeriod={END_DATE}"
    "&format=csvdata"
)

with urlopen(url, timeout=60) as response:
    raw_data = pd.read_csv(
        BytesIO(response.read()),
        dtype={"OBS_VALUE": str}
    )

rates = raw_data[
    ["TIME_PERIOD", "OBS_VALUE"]
].copy()

rates.columns = [
    "conversion_date",
    "eur_gbp_rate"
]

rates["conversion_date"] = pd.to_datetime(
    rates["conversion_date"]
)

rates = rates.dropna()

rates = rates.sort_values(
    "conversion_date"
)


# =====================================================
# 3. CRIAR CALENDÁRIO DIÁRIO
# =====================================================

calendar = pd.DataFrame({
    "conversion_date": pd.date_range(
        start=START_DATE,
        end=END_DATE,
        freq="D"
    )
})


# =====================================================
# 4. TRATAR DIAS SEM TAXA PUBLICADA
# =====================================================

daily_rates = pd.merge_asof(
    calendar,
    rates,
    on="conversion_date",
    direction="backward"
)

if daily_rates["eur_gbp_rate"].isna().any():
    raise ValueError(
        "Existem datas sem taxa de câmbio disponível."
    )


# =====================================================
# 5. GERAR COMBINAÇÕES DE MOEDAS
# =====================================================

records = []

for row in daily_rates.itertuples(index=False):

    conversion_date = (
        row.conversion_date.strftime("%Y-%m-%d")
    )

    raw_rate = Decimal(row.eur_gbp_rate)

    if raw_rate <= 0:
        raise ValueError("Taxa de câmbio inválida.")

    eur_gbp = raw_rate.quantize(
        PRECISION,
        rounding=ROUND_HALF_UP
    )

    gbp_eur = (Decimal("1") / raw_rate).quantize(
        PRECISION,
        rounding=ROUND_HALF_UP
    )

    combinations = [
        ("EUR", "EUR", ONE, ONE),
        ("EUR", "GBP", eur_gbp, gbp_eur),
        ("GBP", "EUR", gbp_eur, eur_gbp),
        ("GBP", "GBP", ONE, ONE)
    ]

    for source, destination, direct, inverse in combinations:

        records.append({
            "conversion_date": conversion_date,
            "source_currency": source,
            "destination_currency": destination,
            "source_destination_rate": format(direct, ".8f"),
            "destination_source_rate": format(inverse, ".8f")
        })


# =====================================================
# 6. CONSTRUIR DATAFRAME FINAL
# =====================================================

exchange_rates = pd.DataFrame(records)

exchange_rates = exchange_rates.sort_values([
    "conversion_date",
    "source_currency",
    "destination_currency"
])


# =====================================================
# 7. EXPORTAR FICHEIRO CSV
# =====================================================

exchange_rates.to_csv(
    OUTPUT_FILE,
    sep=";",
    index=False,
    encoding="utf-8"
)


# =====================================================
# 8. APRESENTAR RESULTADOS
# =====================================================

print("Ficheiro criado com sucesso!")
print(f"Localização: {OUTPUT_FILE}")
print(f"Total de registos: {len(exchange_rates)}")

print("\nPrimeiros registos:")
print(exchange_rates.head(12).to_string(index=False))