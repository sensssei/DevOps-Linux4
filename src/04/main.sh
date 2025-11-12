  GNU nano 4.8                                                                                                       main.sh                                                                                                                 
#!/bin/bash

# Генератор логов nginx в combined формате
# Создает 5 лог-файлов за 5 последовательных дней

# Коды ответа HTTP и их значения:
# 200 - OK - Успешный запрос
# 201 - Created - Ресурс создан
# 400 - Bad Request - Неправильный запрос
# 401 - Unauthorized - Требуется аутентификация
# 403 - Forbidden - Доступ запрещен
# 404 - Not Found - Ресурс не найден
# 500 - Internal Server Error - Внутренняя ошибка сервера
# 501 - Not Implemented - Метод не поддерживается
# 502 - Bad Gateway - Ошибка шлюза
# 503 - Service Unavailable - Сервис недоступен

generate_log() {
    local day_offset="$1"
    local filename="$2"

    # Дата для лог-файла (текущая дата минус offset дней)
    local log_date=$(date -d "-${day_offset} days" "+%d/%b/%Y")
    local log_timestamp=$(date -d "-${day_offset} days" "+%s")

    echo "Создание лог-файла: $filename (дата: $log_date)"

    # Случайное количество записей от 100 до 1000
    local record_count=$((100 + RANDOM % 901))

    # Массивы данных для генерации
    local response_codes=("200" "201" "400" "401" "403" "404" "500" "501" "502" "503")
    local http_methods=("GET" "POST" "PUT" "PATCH" "DELETE")
    local user_agents=(
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36"
        "Google Chrome/91.0.4472.124 Safari/537.36"
        "Opera/9.80 (Windows NT 6.1; WOW64) Presto/2.12.388 Version/12.18"
        "Safari/537.36"
        "Mozilla/5.0 (Windows NT 10.0; WOW64; Trident/7.0; rv:11.0) like Gecko"
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36 Edg/91.0.864.59"
        "Googlebot/2.1 (+http://www.google.com/bot.html)"
        "Mozilla/5.0 (compatible; Bingbot/2.0; +http://www.bing.com/bingbot.htm)"
        "curl/7.68.0"
        "Wget/1.20.3"
    )

    local urls=(
        "/"
                "/index.html"
        "/about"
        "/contact"
        "/products"
        "/api/v1/users"
        "/api/v1/products"
        "/images/logo.png"
        "/css/style.css"
        "/js/app.js"
        "/admin"
        "/login"
        "/register"
        "/blog/post-123"
        "/search?q=nginx"
    )

    # Создаем лог-файл
    > "$filename"

    # Генерируем записи с увеличивающимся временем
    for ((i=0; i<record_count; i++)); do
        # Генерируем корректный IP
        local ip=$(generate_ip)

        # Случайные данные
        local response_code=${response_codes[$((RANDOM % ${#response_codes[@]}))]}
        local method=${http_methods[$((RANDOM % ${#http_methods[@]}))]}
        local url=${urls[$((RANDOM % ${#urls[@]}))]}
        local user_agent=${user_agents[$((RANDOM % ${#user_agents[@]}))]}

        # Увеличиваем время для каждой записи (от 0 до 86399 секунд в дне)
        local record_time=$((log_timestamp + (i * 86400 / record_count)))
        local time_local=$(date -d "@$record_time" "+%d/%b/%Y:%H:%M:%S %z")

        # Размер ответа (зависит от кода ответа)
        local body_size=0
        if [[ $response_code =~ ^[23] ]]; then
            body_size=$((100 + RANDOM % 9901))  # 100-10000 байт для успешных ответов
        else
            body_size=$((500 + RANDOM % 1501))  # 500-2000 байт для ошибок
        fi

        # Referer (может быть пустым)
        local referer=""
        if [ $((RANDOM % 3)) -eq 0 ]; then
            local domains=("https://google.com" "https://example.com" "https://github.com" "https://stackoverflow.com")
                        referer="${domains[$((RANDOM % ${#domains[@]}))]}"
        else
            referer="-"
        fi

        # Формируем запись в combined формате
        # combined format: IP - - [timestamp] "method url protocol" status body_size "referer" "user_agent"
        printf '%s - - [%s] "%s %s HTTP/1.1" %s %s "%s" "%s"\n' \
            "$ip" "$time_local" "$method" "$url" "$response_code" "$body_size" "$referer" "$user_agent" >> "$filename"
    done

    echo "Создано записей: $record_count"
}

generate_ip() {
    # Генерируем корректный IP
    local octet1 octet2 octet3 octet4

    while true; do
        octet1=$((RANDOM % 256))
        octet2=$((RANDOM % 256))
        octet3=$((RANDOM % 256))
        octet4=$((RANDOM % 256))

        # Проверяем что это не запрещенный IP
        if [ $octet1 -ne 999 ] || [ $octet2 -ne 111 ] || [ $octet3 -ne 777 ] || [ $octet4 -ne 777 ]; then
            break
        fi
    done

    echo "$octet1.$octet2.$octet3.$octet4"
}

main() {
    echo "=== Генератор логов nginx ==="
    echo "Создание 5 лог-файлов за последние 5 дней..."

    # Создаем директорию для логов
    local log_dir="nginx_logs"
    mkdir -p "$log_dir"

    # Генерируем 5 лог-файлов
    for ((day=0; day<5; day++)); do
        local filename="${log_dir}/access_$(date -d "-${day} days" "+%Y-%m-%d").log"
        generate_log "$day" "$filename"
    done

    echo ""
    echo "=== Лог-файлы созданы ==="
    ls -la "$log_dir/"
    echo ""
    echo "Общее количество записей:"
    wc -l "${log_dir}"/*.log
}

main "$@"