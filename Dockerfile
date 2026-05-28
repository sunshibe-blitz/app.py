# Используем официальный образ Python
FROM python:3.11-slim

# Устанавливаем рабочую директорию внутри контейнера
WORKDIR /app

# Копируем файл с зависимостями и устанавливаем их
# Эта команда скопирует requirements.txt из корня вашего проекта
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Копируем весь остальной код приложения
COPY . .

# Команда для запуска приложения (замените app:app на ваш файл и объект)
CMD ["gunicorn", "--bind", "0.0.0.0:${PORT:-8000}", "main:app"]
