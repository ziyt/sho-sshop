import sqlite3
from pathlib import Path


root = Path(__file__).resolve().parent.parent
source_path = root / 'task2' / 'db.sqlite3'
backup_path = root / 'module5' / 'user.bak'
if not source_path.is_file():
    raise FileNotFoundError(f'База данных не найдена: {source_path}')
backup_path.parent.mkdir(exist_ok=True)

with sqlite3.connect(source_path) as source, sqlite3.connect(backup_path) as backup:
    source.backup(backup)
    result = backup.execute('PRAGMA integrity_check').fetchone()[0]
    if result != 'ok':
        raise RuntimeError(f'Ошибка проверки копии: {result}')
    if backup.execute('PRAGMA foreign_key_check').fetchall():
        raise RuntimeError('Нарушена ссылочная целостность.')
print(f'Создана копия: {backup_path.name}. Проверка целостности: {result}.')
