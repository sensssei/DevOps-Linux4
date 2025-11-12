#!/bin/bash

create_filesystem() {
    local base_path="$1"
    local dir_count="$2"
    local dir_chars="$3"
    local file_count="$4"
    local file_pattern="$5"
    local file_size="$6"

    # Импортируем функции
    source "$(dirname "$0")/generators.sh"

    # Разделяем шаблон файла
    IFS='.' read -ra file_parts <<< "$file_pattern"
    local file_name_chars="${file_parts[0]}"
    local file_ext_chars="${file_parts[1]}"

    # Создаем корневую директорию
    mkdir -p "$base_path"

    # Создаем лог-файл
    local log_file="${base_path}/creation_log_$(date +%d%m%y_%H%M%S).txt"
    echo "=== Начало создания файловой структуры $(date) ===" > "$log_file"

    # Создаем папки
    for ((i=1; i<=dir_count; i++)); do
        source "$(dirname "$0")/validators.sh"
        if ! check_free_space; then
            echo "Остановка: недостаточно свободного места"
            break
        fi

        # Генерируем имя папки С датой
        local dir_name=$(generate_ordered_name "$dir_chars" 4 "true")
        local full_dir_path="${base_path}/${dir_name}"

        if mkdir -p "$full_dir_path"; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') | DIR  | $full_dir_path" >> "$log_file"
            echo "Создана папка: $full_dir_path"

            # Создаем файлы
            for ((j=1; j<=file_count; j++)); do
                if ! check_free_space; then
                    echo "Остановка: недостаточно свободного места"
                    break 2
                fi

                # Генерируем имя файла С датой
                local filename=$(generate_ordered_name "$file_name_chars" 4 "true")
                # Генерируем расширение
                local extension=$(generate_extension "$file_ext_chars" 3)
                local full_file_path="${full_dir_path}/${filename}.${extension}"

                # Создаем файл указанного размера используя fallocate
                local size_bytes=$((${file_size%kb} * 1024))
                if fallocate -l "$size_bytes" "$full_file_path" 2>/dev/null; then
                    echo "$(date '+%Y-%m-%d %H:%M:%S') | FILE | $full_file_path | Size: $file_size" >> "$log_file"
                    echo "  Создан файл: $full_file_path ($file_size)"
                else
                    echo "  Ошибка при создании файла: $full_file_path"

                fi
            done
        fi
    done

    echo "=== Завершение создания файловой структуры $(date) ===" >> "$log_file"
    echo "Лог сохранен в: $log_file"
}