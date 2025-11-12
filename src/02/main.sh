  GNU nano 4.8                                                                                                       main.sh                                                                                                                 
#!/bin/bash

# Импортируем модули
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/validators.sh"
source "$SCRIPT_DIR/generators.sh"
source "$SCRIPT_DIR/file_ops.sh"

show_help() {
    echo "Использование: $0 <буквы_папок> <буквы_файлов> <размер_файла>"
    echo "Пример: $0 az az.az 3Mb"
    echo ""
    echo "Параметры:"
    echo "  <буквы_папок>  - буквы для названий папок (не более 7)"
    echo "  <буквы_файлов> - буквы для имени и расширения файла (формат: name.ext)"
    echo "  <размер_файла> - размер файла в мегабайтах (не более 100)"
}

main() {
    echo "=== Засорение файловой системы ==="

    # Записываем время начала
    local start_time=$(date +%s)
    echo "Время начала: $(date -d @$start_time '+%Y-%m-%d %H:%M:%S')"

    # Проверяем параметры
    if ! validate_parameters "$@"; then
        show_help
        exit 1
    fi

    # Создаем файловую структуру
    create_filesystem "$1" "$2" "$3" "$start_time"

    echo "=== Операция завершена ==="
}

main "$@"