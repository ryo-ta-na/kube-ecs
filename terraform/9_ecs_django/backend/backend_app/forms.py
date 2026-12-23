from datetime import date
from django import forms
from .models import City

class CompareYearForm(forms.Form):
    city = forms.ModelChoiceField(queryset=City.objects.order_by("name"), label="City")
    year1 = forms.TypedChoiceField(coerce=int, choices=[], label="year 1")
    year2 = forms.TypedChoiceField(coerce=int, choices=[], label="year 2")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        years = [(y, str(y)) for y in range(date.today().year, 1939, -1)]
        self.fields["year1"].choices = years
        self.fields["year2"].choices = years