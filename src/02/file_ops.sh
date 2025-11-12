#!/bin/bash

create_filesystem() {
    local dir_chars="$1"
    local file_pattern="$2"
    local file_size="$3"
    local start_time="$4"

    # Импортируем функции
    source "$(dirname "$0")/generators.sh"
    source "$(dirname "$0")/validators.sh"

    # Разделяем шаблон файла
    IFS='.' read -ra file_parts <<< "$file_pattern"
    local file_name_chars="${file_parts[0]}"
    local file_ext_chars="${file_parts[1]}"

    # Создаем лог-файл в домашней директории
    local log_file="$HOME/clutter_log_$(date +%d%m%y_%H%M%S).txt"
    echo "=== Начало засорения файловой системы ===" > "$log_file"
    echo "Время начала: $(date -d @$start_time '+%Y-%m-%d %H:%M:%S')" >> "$log_file"
    echo "Параметры: папки=$dir_chars, файлы=$file_pattern, размер=$file_size" >> "$log_file"
    echo "Свободное место в начале: $(df -h / | awk 'NR==2 {print $4}')" >> "$log_file"

    echo "Лог файл: $log_file"

    # Ищем подходящие пути
    echo "Поиск подходящих путей в файловой системе (исключая bin/sbin)..."
    local suitable_paths=($(find_suitable_paths))
    local created_dirs=0

    echo "Найдено путей: ${#suitable_paths[@]}"

    # Создаем папки и файлы в разных местах
    for path in "${suitable_paths[@]}"; do
        # Проверяем свободное место
        if ! check_free_space; then
            echo "Остановка: недостаточно свободного места"
            break
        fi

        # Пропускаем системные и проблемные пути
        if [[ "$path" =~ ^/(dev|proc|sys|run|boot|snap) ]] || [ ! -w "$path" ]; then
            continue
        fi

        # Генерируем имя папки (мин. 5 символов + дата)
        local dir_name=$(generate_ordered_name "$dir_chars" 5 "true")
        local full_dir_path="${path}/${dir_name}"

        # Создаем папку
        if mkdir -p "$full_dir_path" 2>/dev/null; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') | DIR  | $full_dir_path" >> "$log_file"
            ((created_dirs++))

            # Случайное количество файлов (разное для каждой папки)
            local random_file_count=$((1 + RANDOM % 20))

            # Создаем файлы в папке
            for ((j=1; j<=random_file_count; j++)); do
                if ! check_free_space; then
                    echo "Остановка: недостаточно свободного места"
                    break 2
                fi

                # Генерируем имя файла (мин. 5 символов + дата)
                local filename=$(generate_ordered_name "$file_name_chars" 5 "true")
                # Генерируем расширение БЕЗ даты
                local extension=$(generate_extension "$file_ext_chars" 3)
                local full_file_path="${full_dir_path}/${filename}.${extension}"

                # Конвертируем размер в байты (Mb -> bytes)
                local size_bytes=$((${file_size%Mb} * 1024 * 1024))

                # Создаем файл указанного размера используя fallocate
                if fallocate -l "$size_bytes" "$full_file_path" 2>/dev/null; then
                    echo "$(date '+%Y-%m-%d %H:%M:%S') | FILE | $full_file_path | Size: $file_size" >> "$log_file"
                    echo "  Создан файл: $full_file_path"
                else
                    echo "  Ошибка при создании файла: $full_file_path" >> "$log_file"
                fi
            done

            echo "Создана папка: $full_dir_path (файлов: $random_file_count)"
        fi

        # Ограничиваем количество папок до 100
        if [ $created_dirs -ge 100 ]; then
            echo "Достигнуто максимальное количество папок (100)"
            break
                    fi
    done

    # Записываем время окончания
    local end_time=$(date +%s)
    local total_time=$((end_time - start_time))

    # Выводим информацию о времени выполнения
    echo ""
    echo "=== РЕЗУЛЬТАТЫ ==="
    echo "Время начала: $(date -d @$start_time '+%Y-%m-%d %H:%M:%S')"
    echo "Время окончания: $(date -d @$end_time '+%Y-%m-%d %H:%M:%S')"
    echo "Общее время выполнения: ${total_time} секунд"
    echo "Создано папок: $created_dirs"
    echo "Свободное место в конце: $(df -h / | awk 'NR==2 {print $4}')"

    # Дополняем лог-файл
    echo "" >> "$log_file"
    echo "=== Завершение засорения файловой системы ===" >> "$log_file"
    echo "Время окончания: $(date -d @$end_time '+%Y-%m-%d %H:%M:%S')" >> "$log_file"
    echo "Общее время выполнения: ${total_time} секунд" >> "$log_file"
    echo "Создано папок: $created_dirs" >> "$log_file"
    echo "Свободное место в конце: $(df -h / | awk 'NR==2 {print $4}')" >> "$log_file"

    echo ""
    echo "Лог сохранен в: $log_file"
}