from django.shortcuts import render
import requests
from datetime import date, timedelta
from .forms import CompareYearForm
from .models import TemperatureHistory
from .services import ensure_year, ApiBudgetExceeded
from django.db.models import Avg
from django.db.models.functions import ExtractMonth

METRICS = [
    ("avg_mean", "Mean Temperature"),
    ("avg_max", "Maximum Temperature"),
    ("avg_min", "Minimum Temperature"),
]

METRIC_ORDER = ["mean", "max", "min"]


def monthly_stats(city, year):
    qs = (
        TemperatureHistory.objects
        .filter(city=city, date__gte=date(year, 1, 1), date__lt=date(year + 1, 1, 1))
        .annotate(month=ExtractMonth("date"))
        .values("month")
        .annotate(
            avg_max=Avg("maximum_temperature"),
            avg_min=Avg("minimum_temperature"),
            avg_mean=Avg("mean_temperature"),
        )
    )
    by_month = {r["month"]: r for r in qs}
    # {"avg_max": [1月〜12月の値], ...}。データがない月は None
    return {
        key: [by_month[m][key] if m in by_month else None for m in range(1, 13)]
        for key, _ in METRICS
    }


def build_monthly_tables(city, year1, year2):
    s1 = monthly_stats(city, year1)
    s2 = monthly_stats(city, year2)

    def r(values):
        return [round(v, 1) if v is not None else None for v in values]

    tables = []
    for key, title in METRICS:
        a, b = s1[key], s2[key]
        # 差分は丸める前の値で計算し、最後にまとめて丸める
        diff = [(y - x) if x is not None and y is not None else None for x, y in zip(a, b)]
        tables.append({"title": title, "y1": r(a), "y2": r(b), "diff": r(diff)})
    return tables


def build_comparison(city, year1, year2):
    # Create keys corresponding to 366 days in 2000
    keys = [(date(2000, 1, 1) + timedelta(days=i)).strftime("%m-%d") for i in range(366)]

    def series(year):
        qs = TemperatureHistory.objects.filter(
            city=city, date__gte=date(year, 1, 1), date__lt=date(year + 1, 1, 1)
        ).values_list("date", "mean_temperature", "maximum_temperature", "minimum_temperature")
        by_day = {d.strftime("%m-%d"): (me, mx, mn) for d, me, mx, mn in qs}
        empty = (None, None, None)
        return [by_day.get(k, empty) for k in keys]

    s1, s2 = series(year1), series(year2)

    metrics = {
        name: {"y1": [v[i] for v in s1], "y2": [v[i] for v in s2]}
        for i, name in enumerate(METRIC_ORDER)
    }

    rows = [(k, *a, *b) for k, a, b in zip(keys, s1, s2)]
    return {"days": keys, "metrics": metrics}, rows


def compare_view(request):
    # request.GET が空なら None → 「未入力の状態のフォーム」になり、エラーは出ない
    form = CompareYearForm(request.GET or None)
    context = {"form": form}

    if form.is_valid():
        city = form.cleaned_data["city"]
        year1 = form.cleaned_data["year1"]
        year2 = form.cleaned_data["year2"]
        try:
            ensure_year(city, year1)
            ensure_year(city, year2)
        except ApiBudgetExceeded:
            form.add_error(None, "The daily limit for fetching new data has been reached. Already stored data is still available. Please try again tomorrow (UTC).")
        except requests.RequestException:
            form.add_error(None, "The temperature history data is not available now. Please retry later.")
        else:
            chart_data, rows = build_comparison(city, year1, year2)
            context.update(
                chart_data=chart_data, rows=rows,
                months=list(range(1, 13)),
                monthly_tables=build_monthly_tables(city, year1, year2),
                city=city, year1=year1, year2=year2,
            )

    return render(request, "backend_app/compare_year.html", context)