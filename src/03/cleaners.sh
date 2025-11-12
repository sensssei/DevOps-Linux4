  GNU nano 4.8                                                                                                     cleaners.sh                                                                                                               
#!/bin/bash

# Метод 1: Очистка по лог-файлу
cleanup_by_log() {
    # Находим последний лог-файл
    local log_file=$(find ~ -name "clutter_log_*.txt" -type f 2>/dev/null | sort -r | head -1)

    if [ -z "$log_file" ]; then
        echo "Лог-файлы не найдены в домашней директории"
        echo "Поиск по всей системе..."
        log_file=$(find / -name "clutter_log_*.txt" -type f 2>/dev/null | grep -v "/proc\|/sys\|/dev" | sort -r | head -1)
    fi

    if [ -z "$log_file" ] || [ ! -f "$log_file" ]; then
        echo "Ошибка: Лог-файл не найден"
        return 1
    fi

    echo "Используется лог-файл: $log_file"

    # Показываем статистику
    local dir_count=$(grep "| DIR  |" "$log_file" | wc -l)
    local file_count=$(grep "| FILE |" "$log_file" | wc -l)

    echo "Найдено в логе: $dir_count папок, $file_count файлов"

    read -p "Вы уверены, что хотите удалить эти файлы? (y/n): " confirm
    if [ "$confirm" != "y" ]; then
        echo "Очистка отменена"
        return 0
    fi

    echo "Начало удаления..."

    # Удаляем файлы из лога
    local deleted_files=0
    grep "| FILE |" "$log_file" | while read line; do
        local file_path=$(echo "$line" | awk -F'|' '{print $3}' | awk '{print $1}')
        if [ -f "$file_path" ]; then
            if rm -f "$file_path"; then
                ((deleted_files++))
            else
                echo "Ошибка удаления: $file_path"
            fi
        fi
    done

    # Удаляем папки из лога (в обратном порядке)
    local deleted_dirs=0
      GNU nano 4.8                                                                                                     cleaners.sh                                                                                                               
    grep "| DIR  |" "$log_file" | tac | while read line; do
        local dir_path=$(echo "$line" | awk -F'|' '{print $3}' | awk '{print $1}')
        if [ -d "$dir_path" ]; then
            if rm -rf "$dir_path"; then
                ((deleted_dirs++))
            else
                echo "Ошибка удаления: $dir_path"
            fi
        fi
    done

    echo "Удалено: $deleted_files файлов, $deleted_dirs папок"
}

# Метод 2: Очистка по дате и времени создания
cleanup_by_datetime() {
    echo "=== Очистка по дате и времени создания ==="

    # Ввод времени начала
    while true; do
        read -p "Введите время начала (формат: ГГГГ-ММ-ДД ЧЧ:ММ): " start_time
        if date -d "$start_time" >/dev/null 2>&1; then
            break
        else
            echo "Ошибка: Неверный формат времени. Пример: 2025-11-12 02:12"
        fi
    done

    # Ввод времени окончания
    while true; do
        read -p "Введите время окончания (формат: ГГГГ-ММ-ДД ЧЧ:ММ): " end_time
        if date -d "$end_time" >/dev/null 2>&1; then
            break
        else
            echo "Ошибка: Неверный формат времени. Пример: 2025-11-12 02:15"
        fi
    done

    # Проверяем что начало раньше окончания
    local start_ts=$(date -d "$start_time" +%s)
    local end_ts=$(date -d "$end_time" +%s)

    if [ $start_ts -ge $end_ts ]; then
        echo "Ошибка: Время начала должно быть раньше времени окончания"
        return 1
    fi

    echo "Поиск файлов созданных с $start_time по $end_time..."

    # Ищем файлы по дате создания
    local files_to_delete=$(find / -type f -newermt "$start_time" ! -newermt "$end_time" 2>/dev/null | \
    grep -E "[a-z]_[0-9]{6}\.[a-z]{1,3}$" | head -1000)

    local dirs_to_delete=$(find / -type d -newermt "$start_time" ! -newermt "$end_time" 2>/dev/null | \
    grep -E "[a-z]_[0-9]{6}$" | head -1000)

    echo "Найдено файлов: $(echo "$files_to_delete" | wc -l)"
    echo "Найдено папок: $(echo "$dirs_to_delete" | wc -l)"

    if [ -z "$files_to_delete" ] && [ -z "$dirs_to_delete" ]; then
        echo "Файлы для удаления не найдены"
        return 0
    fi

    # Показываем первые несколько найденных файлов
    if [ -n "$files_to_delete" ]; then
        echo "Первые 5 файлов для удаления:"
        echo "$files_to_delete" | head -5
    fi
    if [ -n "$dirs_to_delete" ]; then
        echo "Первые 5 папок для удаления:"
        echo "$dirs_to_delete" | head -5
    fi

    read -p "Вы уверены, что хотите удалить эти файлы? (y/n): " confirm
    if [ "$confirm" != "y" ]; then
        echo "Очистка отменена"
        return 0
    fi

    # Удаляем файлы
    local deleted_files=0
    if [ -n "$files_to_delete" ]; then
        echo "$files_to_delete" | while read file; do
            if [ -f "$file" ]; then
                if rm -f "$file"; then
                    ((deleted_files++))
                else
                    echo "Ошибка удаления: $file"
                fi
            fi
        done
            fi

    # Удаляем папки
    local deleted_dirs=0
    if [ -n "$dirs_to_delete" ]; then
        echo "$dirs_to_delete" | tac | while read dir; do
            if [ -d "$dir" ]; then
                if rm -rf "$dir"; then
                    ((deleted_dirs++))
                else
                    echo "Ошибка удаления: $dir"
                fi
            fi
        done
    fi

    echo "Удалено: $deleted_files файлов, $deleted_dirs папок"
}

# Метод 3: Очистка по маске имени
cleanup_by_mask() {
    echo "=== Очистка по маске имени ==="

    echo "Примеры масок:"
    echo "  az_121125     - папки и файлы созданные 12.11.25 с символами az"
    echo "  abc_121125    - папки и файлы созданные 12.11.25 с символами abc"
    echo "  _121125       - все папки и файлы созданные 12.11.25"
    echo "  az            - все папки и файлы содержащие 'az' в имени"

    read -p "Введите маску имени: " mask

    if [ -z "$mask" ]; then
        echo "Ошибка: Маска не может быть пустой"
        return 1
    fi

    # Ищем файлы и папки по маске
    echo "Поиск файлов и папок по маске: *${mask}*"

    local files_to_delete=$(find / -name "*${mask}*" -type f 2>/dev/null | head -1000)
    local dirs_to_delete=$(find / -name "*${mask}*" -type d 2>/dev/null | head -1000)

    echo "Найдено файлов: $(echo "$files_to_delete" | wc -l)"
    echo "Найдено папок: $(echo "$dirs_to_delete" | wc -l)"

    if [ -z "$files_to_delete" ] && [ -z "$dirs_to_delete" ]; then
        echo "Файлы для удаления не найдены"
        return 0
    fi

    # Показываем первые несколько найденных файлов
    echo "Первые 5 найденных файлов:"
    echo "$files_to_delete" | head -5
    echo "Первые 5 найденных папок:"
    echo "$dirs_to_delete" | head -5

    read -p "Вы уверены, что хотите удалить эти файлы? (y/n): " confirm
    if [ "$confirm" != "y" ]; then
        echo "Очистка отменена"
        return 0
    fi

    # Удаляем файлы
    local deleted_files=0
    if [ -n "$files_to_delete" ]; then
        echo "$files_to_delete" | while read file; do
            if [ -f "$file" ]; then
                if rm -f "$file"; then
                    ((deleted_files++))
                else
                    echo "Ошибка удаления: $file"
                fi
            fi
        done
    fi

    # Удаляем папки
    local deleted_dirs=0
    if [ -n "$dirs_to_delete" ]; then
        echo "$dirs_to_delete" | tac | while read dir; do
            if [ -d "$dir" ]; then
                if rm -rf "$dir"; then
                    ((deleted_dirs++))
                else
                    echo "Ошибка удаления: $dir"
                fi
            fi
        done
    fi

    echo "Удалено: $deleted_files файлов, $deleted_dirs папок"
}

# Функция для поиска лог-файлов
find_log_files() {
    find / -name "clutter_log_*.txt" -type f 2>/dev/null | \
    grep -v -E "(/proc|/sys|/dev|/run)" | \
    sort -r
}

# Функция проверки прав
check_root_privileges() {
    if [ "$EUID" -ne 0 ]; then
        echo "Внимание: Скрипт запущен без прав root. Некоторые файлы могут быть недоступны для удаления."
        return 1
    fi
    return 0
}