import csv

from django.conf import settings
from django.core.management.base import BaseCommand
from django.db import transaction

from backend_app.models import City


class Command(BaseCommand):
    help = "INSERT INTO City table"

    @transaction.atomic
    def handle(self, *args, **options):
        path = settings.BASE_DIR / "data" / "cities.csv"
        created_count = updated_count = 0

        # utf-8-sig: BOM prevention for csv files saved using Excel
        with path.open(encoding="utf-8-sig", newline="") as f:
            for row in csv.DictReader(f):
                _, created = City.objects.update_or_create(
                    name=row["name"].strip(),
                    country=row["country"].strip(),
                    defaults={
                        "latitude": row["latitude"],
                        "longitude": row["longitude"],
                    },
                )
                if created:
                    created_count += 1
                else:
                    updated_count += 1

        self.stdout.write(f"created={created_count}, updated={updated_count}")