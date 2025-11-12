  GNU nano 4.8                                                                                                       main.sh                                                                                                                 
#!/bin/bash

# Анализатор логов nginx с использованием awk
# Анализирует логи созданные в Части 4

show_help() {
    echo "Использование: $0 <режим>"
    echo ""
    echo "Режимы анализа:"
    echo "  1 - Все записи, отсортированные по коду ответа"
    echo "  2 - Все уникальные IP, встречающиеся в записях" 
    echo "  3 - Все запросы с ошибками (код ответа 4xx или 5xx)"
    echo "  4 - Все уникальные IP среди ошибочных запросов"
    echo ""
    echo "Пример: $0 1"
}

validate_parameters() {
    if [ $# -ne 1 ]; then
        echo "Ошибка: Необходим 1 параметр"
        return 1
    fi

    if [[ ! "$1" =~ ^[1234]$ ]]; then
        echo "Ошибка: Параметр должен быть 1, 2, 3 или 4"
        return 1
    fi

    return 0
}

analyze_logs() {
    local mode="$1"
    local log_dir="../04/nginx_logs"
    if [ ! -d "$log_dir" ]; then
        echo "Ошибка: Директория с логами не найдена: $log_dir"
        echo "Сначала выполните Часть 4 для генерации логов"
        exit 1
    fi

    local log_files=("$log_dir"/*.log)

    if [ ${#log_files[@]} -eq 0 ]; then
        echo "Ошибка: Лог-файлы не найдены в директории $log_dir"
        exit 1
    fi

    echo "Анализируем файлы: ${log_files[*]}"
    echo ""

    case $mode in
        1)
            echo "=== Все записи, отсортированные по коду ответа ==="
            awk '
            function get_response_code(line) {
                # Надежный способ найти код ответа HTTP
                # В combined формате код ответа идет после кавычек метода/URL
                # Формат: "METHOD URL HTTP/1.1" CODE SIZE
                if (match(line, /"[A-Z]+ [^"]* HTTP\/[0-9.]+" ([0-9]{3})/)) {
                    code = substr(line, RSTART + RLENGTH - 3, 3)
                    if (code ~ /^[0-9]{3}$/) {
                        return code + 0  # Конвертируем в число
                    }
                }
                return 0
            }
            {
                response_code = get_response_code($0)
                # Группируем записи по коду ответа
                grouped[response_code] = grouped[response_code] $0 "\n"
                count[response_code]++
            }
            END {
                # Сортируем коды ответа численно
                n = asorti(grouped, sorted_codes, "@ind_num_asc")
                for (i = 1; i <= n; i++) {
                    code = sorted_codes[i]
                    printf "=== Код ответа: %s (%d записей) ===\n", code, count[code]
                    print grouped[code]
                }
            }' "${log_files[@]}"
            ;;

        2)
            echo "=== Все уникальные IP ==="
            awk '
            {
                # Первое поле - IP адрес
                ip = $1
                                # Проверяем что это валидный IP (исключаем другие поля)
                if (ip ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) {
                    unique_ips[ip] = 1
                }
            }
            END {
                # Выводим уникальные IP, отсортированные численно
                n = asorti(unique_ips, sorted_ips, "@val_num_asc")
                for (i = 1; i <= n; i++) {
                    print sorted_ips[i]
                }
                printf "Всего уникальных IP: %d\n", n
            }' "${log_files[@]}"
            ;;

        3)
            echo "=== Запросы с ошибками (4xx и 5xx) ==="
            awk '
            function get_response_code(line) {
                # Надежный способ найти код ответа HTTP
                if (match(line, /"[A-Z]+ [^"]* HTTP\/[0-9.]+" ([0-9]{3})/)) {
                    code = substr(line, RSTART + RLENGTH - 3, 3)
                    if (code ~ /^[0-9]{3}$/) {
                        return code + 0
                    }
                }
                return 0
            }
            {
                response_code = get_response_code($0)
                # Проверяем что код начинается с 4 или 5
                if (response_code >= 400 && response_code < 600) {
                    print $0
                    error_count++
                }
            }
            END {
                if (error_count > 0) {
                    printf "Всего ошибочных запросов: %d\n", error_count
                } else {
                    print "Ошибочные запросы не найдены"
                }
            }' "${log_files[@]}"
            ;;
        4)
            echo "=== Уникальные IP среди ошибочных запросов ==="
            awk '
            function get_response_code(line) {
                # Надежный способ найти код ответа HTTP
                if (match(line, /"[A-Z]+ [^"]* HTTP\/[0-9.]+" ([0-9]{3})/)) {
                    code = substr(line, RSTART + RLENGTH - 3, 3)
                    if (code ~ /^[0-9]{3}$/) {
                        return code + 0
                    }
                }
                return 0
            }
            {
                ip = $1
                response_code = get_response_code($0)

                # Если код ошибки (4xx или 5xx), сохраняем IP
                if (response_code >= 400 && response_code < 600) {
                    error_ips[ip]++
                    total_errors++
                }
            }
            END {
                if (length(error_ips) > 0) {
                    # Сортируем IP по количеству ошибок (по убыванию)
                    printf "%-15s %s\n", "IP", "Ошибок"
                    printf "%-15s %s\n", "---------------", "-------"

                    # Создаем массив для сортировки
                    i = 0
                    for (ip in error_ips) {
                        ips_sorted[i] = error_ips[ip] " " ip
                        i++
                    }

                    # Сортируем вручную (пузырьковая сортировка)
                    n = i
                    for (i = 0; i < n-1; i++) {
                        for (j = 0; j < n-i-1; j++) {
                            split(ips_sorted[j], a, " ")
                            split(ips_sorted[j+1], b, " ")
                            if (a[1] < b[1]) {
                                temp = ips_sorted[j]
                                ips_sorted[j] = ips_sorted[j+1]
                                                                ips_sorted[j+1] = temp
                            }
                        }
                    }

                    # Выводим топ-5
                    print ""
                    print "Топ IP с наибольшим количеством ошибок:"
                    for (i = 0; i < (n < 5 ? n : 5); i++) {
                        split(ips_sorted[i], parts, " ")
                        printf "%s ошибок: %s\n", parts[1], parts[2]
                    }

                    printf "\nВсего уникальных IP с ошибками: %d\n", length(error_ips)
                    printf "Всего ошибочных запросов: %d\n", total_errors
                } else {
                    print "IP с ошибочными запросами не найдены"
                }
            }' "${log_files[@]}"
            ;;
    esac
}

main() {
    echo "=== Анализатор логов nginx ==="

    # Проверяем параметры
    if ! validate_parameters "$@"; then
        show_help
        exit 1
    fi

    local mode="$1"

    # Выполняем анализ
    analyze_logs "$mode"

    echo "=== Анализ завершен ==="
}

main "$@"