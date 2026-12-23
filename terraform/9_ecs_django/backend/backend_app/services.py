# services.py
from datetime import date, timedelta
import requests
from django.utils import timezone
from django.conf import settings
from django.db.models import F
from .models import TemperatureHistory, CityYearFetch, ApiUsage

def _needs_fetch(fetch, year):
    if fetch is None:
        return True
    # Data more than 90 days old -> No need to fetch
    if fetch.fetched_at.date() > date(year, 12, 31) + timedelta(days=90):
        return False
    # Younger and more than one day has passed since the last fetch -> fetch
    return timezone.now() - fetch.fetched_at > timedelta(days=1)


class ApiBudgetExceeded(Exception):
    """Reached the daily limit of API calls"""


def reserve_api_budget(cost):
    today = timezone.now().date()          # timezone.now(): UTC
    ApiUsage.objects.get_or_create(date=today)
    # Update if the numbe of API calls has not exceeded the daily limit
    updated = ApiUsage.objects.filter(
        date=today,
        calls__lte=settings.OPEN_METEO_DAILY_BUDGET - cost,
    ).update(calls=F("calls") + cost)
    if not updated:
        raise ApiBudgetExceeded()


def ensure_year(city, year):
    fetch = CityYearFetch.objects.filter(city=city, year=year).first()
    if not _needs_fetch(fetch, year):
        return

    try:
        reserve_api_budget(settings.OPEN_METEO_COST_PER_YEAR_REQUEST)
    except ApiBudgetExceeded:
        if fetch is not None:
            return          # Use existing data
        raise               # Raise error if data is not available from DB

    end = min(date(year, 12, 31), date.today())
    res = requests.get(
        "https://archive-api.open-meteo.com/v1/archive",
        params={
            "latitude": city.latitude,
            "longitude": city.longitude,
            "start_date": f"{year}-01-01",
            "end_date": end.isoformat(),
            "daily": "temperature_2m_max,temperature_2m_min,temperature_2m_mean",
            "timezone": "auto",
        },
        timeout=15,
    )
    res.raise_for_status()
    d = res.json()["daily"]

    rows = [
        TemperatureHistory(
            city=city, date=t,
            maximum_temperature=mx, minimum_temperature=mn, mean_temperature=me,
        )
        for t, mx, mn, me in zip(
            d["time"], d["temperature_2m_max"],
            d["temperature_2m_min"], d["temperature_2m_mean"])
    ]
    TemperatureHistory.objects.bulk_create(
        rows,
        update_conflicts=True,
        unique_fields=["city", "date"],
        update_fields=["maximum_temperature", "minimum_temperature", "mean_temperature"],
    )
    CityYearFetch.objects.update_or_create(city=city, year=year, defaults={"fetched_at": timezone.now()})