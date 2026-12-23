from django.db import models

# Create your models here.
class City(models.Model):
    name = models.CharField(max_length=100)
    country = models.CharField(max_length=100, blank=True)
    latitude = models.FloatField()
    longitude = models.FloatField()

    def __str__(self):
        return f"{self.name}, {self.country}"

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["name", "country"], name="uniq_city_name_country")
        ]

class TemperatureHistory(models.Model):
    city = models.ForeignKey(City, on_delete=models.CASCADE, related_name="temperatures")
    date = models.DateField()
    maximum_temperature = models.FloatField(null=True)
    minimum_temperature = models.FloatField(null=True)
    mean_temperature = models.FloatField(null=True)

    def __str__(self):
            return f"{self.city}, {self.date}"

    class Meta:
            constraints = [
                models.UniqueConstraint(fields=["city", "date"], name="uniq_city_date")
            ]

class CityYearFetch(models.Model):
    city = models.ForeignKey(City, on_delete=models.CASCADE)
    year = models.PositiveSmallIntegerField()
    fetched_at = models.DateTimeField(auto_now=True)

    class Meta:
         constraints = [
              models.UniqueConstraint(fields=["city", "year"], name="uniq_city_year"),
         ]


class ApiUsage(models.Model):
    date = models.DateField(unique=True)          # UTC date
    calls = models.PositiveIntegerField(default=0)  # Total estimated costs that API calls have incurred

    def __str__(self):
        return f"{self.date}: {self.calls}"