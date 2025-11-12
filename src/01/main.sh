#!/bin/bash

# Импортируем модули
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/validators.sh"
source "$SCRIPT_DIR/file_ops.sh"

show_help() {
    echo "Использование: $0 <абсолютный_путь> <количество_папок> <буквы_папок> <количество_файлов> <буквы_файлов> <размер_файла>"
    echo "Пример: $0 /opt/test 4 az 5 az.az 3kb"
}

main() {
    echo "=== Генератор файлов ==="

    # Проверяем параметры
    if ! validate_parameters "$@"; then
        show_help
        exit 1
    fi

    # Проверяем свободное место
    if ! check_free_space; then
        exit 1
    fi

    # Создаем файловую структуру
    create_filesystem "$1" "$2" "$3" "$4" "$5" "$6"
}

main "$@"