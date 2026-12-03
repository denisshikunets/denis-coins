#!/bin/bash

# Проверяем, передан ли файл
if [ -z "$1" ]; then
  echo "Ошибка: перетащите файл в терминал после команды или укажите путь."
  echo "Пример: ./process_img.sh photo.jpg"
  exit 1
fi

INPUT="$1"

# Проверяем, существует ли файл
if [ ! -f "$INPUT" ]; then
  echo "Файл не найден: $INPUT"
  exit 1
fi

# Получаем директорию и имя файла без расширения
DIR=$(dirname "$INPUT")
FILENAME=$(basename "$INPUT")
BASENAME="${FILENAME%.*}"

# Пути для итоговых файлов
LARGE_OUT="${DIR}/${BASENAME}_large.webp"
SMALL_OUT="${DIR}/${BASENAME}_small.webp"
TEMP_SMALL="/tmp/${BASENAME}_temp_small.png"

# 1. Конвертируем оригинал в WebP (_large) с качеством 85%
cwebp -q 85 "$INPUT" -o "$LARGE_OUT" -quiet

# 2. Ресайзим через встроенную утилиту macOS (sips) до 480px по большей стороне
sips -Z 480 "$INPUT" --out "$TEMP_SMALL" > /dev/null

# 3. Конвертируем уменьшенную версию в WebP (_small) и удаляем временный файл
cwebp -q 85 "$TEMP_SMALL" -o "$SMALL_OUT" -quiet
rm "$TEMP_SMALL"

echo "Готово!"
echo "Большой файл: $LARGE_OUT"
echo "Маленький файл: $SMALL_OUT"
