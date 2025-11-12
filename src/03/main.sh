  GNU nano 4.8                                                                                                       main.sh                                                                                                                 
#!/bin/bash

# Импортируем модули
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/cleaners.sh"

show_help() {
    echo "Использование: $0 <метод_очистки>"
    echo ""
    echo "Методы очистки:"
    echo "  1 - По лог-файлу"
    echo "  2 - По дате и времени создания"
    echo "  3 - По маске имени"
    echo ""
    echo "Примеры:"
    echo "  $0 1              # Очистка по лог-файлу"
    echo "  $0 2              # Очистка по дате/времени"
    echo "  $0 3              # Очистка по маске имени"
}

validate_parameters() {
    if [ $# -ne 1 ]; then
        echo "Ошибка: Необходим 1 параметр"
        return 1
    fi

    if [[ ! "$1" =~ ^[123]$ ]]; then
        echo "Ошибка: Параметр должен быть 1, 2 или 3"
        return 1
    fi

    return 0
}

main() {
    echo "=== Очистка файловой системы ==="

    # Проверяем параметры
    if ! validate_parameters "$@"; then
        show_help
        exit 1
    fi

    local method="$1"

    case $method in
        1)
            echo "Метод 1: Очистка по лог-файлу"
            cleanup_by_log
                        ;;
        2)
            echo "Метод 2: Очистка по дате и времени создания"
            cleanup_by_datetime
            ;;
        3)
            echo "Метод 3: Очистка по маске имени"
            cleanup_by_mask
            ;;
    esac

    echo "=== Очистка завершена ==="
}

main "$@"