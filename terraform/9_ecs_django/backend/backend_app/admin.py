from django.contrib import admin
from .models import City, TemperatureHistory

# Register your models here.
admin.site.register(City)
admin.site.register(TemperatureHistory)