from pathlib import Path
from openpyxl import load_workbook
import csv

folder = Path(__file__).resolve().parent
book = load_workbook(folder / 'result.xlsx', data_only=True)
(folder / 'csv').mkdir(exist_ok=True)
for sheet in book:
    with (folder / 'csv' / f'{sheet.title}.csv').open('w', encoding='utf-8-sig', newline='') as file:
        csv.writer(file).writerows(sheet.values)
