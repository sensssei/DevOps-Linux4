## Часть 1. Генератор файлов
- Создаем папки для заданий
- ![Созданеи папок](ScreenShots/Part1/Screen1.png)
- Создаем скрипт для генератора файлов
- nano main.sh
- Создаем функцию для вывода справки по скрипту
- ![Создание справки](ScreenShots/Part1/Screen2.png)
- $0 - специальная переменная, содержит имя самого скрипта

# Создание скрипта validators.sh 
- Создаем фунцию для проверки валидации параметров и проверки свободного места
- ![Создание проверки параметров](ScreenShots/Part1/Screen3.png)
1. [ $# -ne 6 ] - проверяет количество переданных параметров (не равно 6)
2. $# - количество переданных параметров
3. [[ ! "$1" =~ ^/ ]] - регулярное выражение проверяет, начинается ли строка с /
4. =~ - оператор сравнения с регулярным выражением
5. ^/ - регулярное выражение: начало строки + символ /
6. [[ ! "$2" =~ ^[0-9]+$ ]] - проверяет, что строка состоит только из цифр
7. [ "$2" -le 0 ] - проверяет, что число меньше или равно 0
8. -le - less or equal (меньше или равно)
9. ^[a-zA-Z]{1,7}$ - от 1 до 7 английских букв в начале и конце строки
10. ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ - имя (1-7 букв) + точка + расширение (1-3 буквы)
11. ${6%kb} - удаляет суффикс "kb" из строки параметра
12. -gt 100 - greater than (больше чем 100)
13. local - объявляет локальные переменные (видны только внутри функции)
14. df / - показывает информацию о дисковом пространстве для корневой файловой системы
15. awk 'NR==2 {print $4}' - берет 2-ю строку и 4-ю колонку (свободное место в KB)
16. $((free_kb / 1024 / 1024)) - арифметическая операция: конвертация KB в GB

# Создание скрипта generators.sh 
- Генерации имени с сохранением порядка символов
- ![Создание генерации имени с сохранением порядка](ScreenShots/Part1/Screen4.png)
- Создание функции расширения файла
1. date +%d%m%y - текущая дата в формате ДДММГГ
2. ${#chars} - длина строки chars
3. $((RANDOM % char_count)) - случайное число от 0 до (char_count - 1)
4. ${chars:$index:1} - подстрока: из chars начиная с позиции index, длиной 1 символ

# Создание скрипта file_ops.sh
- Функция создания файловой структуры 
- ![Создание файловой структуры](ScreenShots/Part1/Screen6.png)
- ![Продолжение](ScreenShots/Part1/Screen7.png)
1. IFS='.' - устанавливает разделитель полей в "."
2. read -ra file_parts - читает входные данные в массив file_parts
3. <<< "$file_pattern" - here-string, передает строку как входные данные
4. > - перенаправление вывода с перезаписью файла
5. >> - перенаправление вывода с добавлением в конец файла
6. truncate -s "$file_size" - создает файл указанного размера
7. 2>/dev/null - перенаправляет stderr (ошибки) в /dev/null (игнорирует ошибки)

# Скрипт main.sh
- Основная программа 
- ![Основная программа](ScreenShots/Part1/Screen8.png)
1. "$@" - все переданные параметры как отдельные слова
2. main "$@" - вызов функции main со всеми параметрами
- Делаем скрипты исполняемым 
- chmod +x main.sh
- chmod +x file_ops.sh 
- chmod +x generators.sh 
- chmod +x validators.sh
- ![Основная программа](ScreenShots/Part1/Screen9.png)
# Проводим тесты
- Тест без параметров - ./main.sh
- Тест с недостаточным количеством параметров - ./main.sh /tmp/test 2 ab 3
- Тест с неправильным путем (относительный путь) - ./main.sh tmp/test 2 ab 3 cd.ef 10kb
- Тест с неправильными буквами папок (цифры) - ./main.sh /tmp/test 2 ab1 3 cd.ef 10kb
- Тест с неправильным форматом файлов - ./main.sh /tmp/test 2 ab 3 cdef 10kb
- Тест с неправильным размером файла - ./main.sh /tmp/test 2 ab 3 cd.ef 150kb
- ![Тесты](ScreenShots/Part1/Screen10.png)

# Результат
- ./main.sh /tmp/test_complex 3 "xyz" 4 "name.ext" 50kb
- ![Тесты](ScreenShots/Part1/Screen11.png)
- Смотрим лог файл
- nano /tmp/test_complex/creation_log_121125_012501.txt
- ![Лог файл](ScreenShots/Part1/Screen12.png)
- Очистка предыдущих тестов
- rm -rf /tmp/test_complex
 
# Part 2. Засорение файловой системы

# Скрипт validators.sh
- Создаем скрипт 
- Функция проверки валидации и проверки свободного места
- ![Функция проверки валидации и проверки свободного места](ScreenShots/Part2/S1.png)
- Функция для поиска подходящего места
- ![Функция поиска места](ScreenShots/Part2/S2.png)

- Обьяснение
1. ^[a-zA-Z]{1,7}$ - только английские буквы, 1-7 символов
2. ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ - формат "name.ext"
3. ^([0-9]{1,3})Mb$ - число от 1-999 с "Mb" на конце
4. df -h / - показывает использование диска для корневой файловой системы
5. awk 'NR==2' - берет вторую строку (первая - заголовки)
6. gsub("G","",$4) - удаляет "G" из размера
7. find / -type d - ищет все директории в системе
8. 2>/dev/null - скрывает ошибки доступа
9. grep -v -E "(/bin|/sbin|...)" - исключает системные пути
10. head -100 - берет первые 100 результатов
# Скрипт generators.sh
- Функция генерации имени с сохранением порядка
- ![Функция генерации имени](ScreenShots/Part2/S3.png)
- Функция генерации расширения файла
- ![Функция генерации расширения](ScreenShots/Part2/S4.png)
- Генерация имени с порядком символов обьяснение:
- Пример работы:
- Вход: chars="az", min_length=5
1. Шаг 1: Используем все символы → "az"
2. Шаг 2: Добавляем до минимальной длины → "azaaa" (случайные 'a')
3. Шаг 3: Добавляем дополнительные символы → "azaaaaz"
4. Шаг 4: Добавляем дату → "azaaaaz_121125"

# Скрипт file_ops.sh
- Функция создания файлов-папок-лог-файлов
- ![Функция создание файлов](ScreenShots/Part2/S5.png)
- ![Продолжение](ScreenShots/Part2/S6.png)
- Вывод информации
- ![Продолжение](ScreenShots/Part2/S7.png)

- Обьяснение 
- Команда fallocate:

1. -l "$size_bytes" - создает файл указанного размера
2. 2>/dev/null - скрывает ошибки
# Скрипт main.sh
- Создание скрипта mani.sh
- Импортируем необходимые модули выводим информацию
- ![Продолжение](ScreenShots/Part2/S8.png)
  
- Обьяснение скрипта
1. $(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) - определяет путь к директории скрипта
2. source - загружает функции из других файлов
3. date +%s - текущее время в секундах (timestamp)
4. validate_parameters "$@" - проверяет все переданные параметры

- Делаем исполняемыми все файлы 
- chmod +x main.sh validators.sh generators.sh file_ops.sh
- Проверяем свободное место
- df -h /
- ![Свободное место](ScreenShots/Part2/S9.png)
# Тестирование 
- ./main.sh - Неправильное количество параметров
- ./main.sh "az1" az.az 3Mb - Неправильные символы
- ./main.sh az az.az "101Mb" - Неправильный размер
- ![Свободное место](ScreenShots/Part2/S10.png)
- Тест программы 
- ./main.sh abcdefg name.ext 100Mb
- ![Работа](ScreenShots/Part2/S11.png)
- Скрипт остановил работу потому что остался 1 гиг
- ![Работа](ScreenShots/Part2/S12.png)
- Лог файл
- ![Работа](ScreenShots/Part2/S13.png)

## Part 3. Очистка файловой системы
# Скрипт cleaners.sh
- Функция очистка по ло-файлу
- Находим последний лог-файл 
- Показываем статистику 
- Метод 1: Очистка по лог-файлу
- ![Функция очистки по логам](ScreenShots/Part3/S1.png)
- ![Функция очистки по логам](ScreenShots/Part3/S2.png)
- Находим последний лог-файл
- Команды:
1. find ~ -name "clutter_log_*.txt" - ищет лог-файлы в домашней директории
2. sort -r - сортирует в обратном порядке (самые новые первыми)
3. head -1 - берет первый (самый новый) файл
- Разбор строки лога:
- 2025-11-12 02:12:13 | FILE | /home/user1/azazzzaza_121125/azzaz_121125.a | Size: 1Mb
1. awk -F'|' '{print $3}' - берет 3-ю колонку через разделитель |
2. Результат: /home/user1/azazzzaza_121125/azzaz_121125.a
3. awk '{print $1}' - берет первое слово (убирает пробелы)
- Удаляем папки из лога (в обратном порядке)
1. tac - переворачивает порядок строк (с конца в начало), чтобы сначала удалить вложенные папки

- Метод 2: Очистка по дате и времени создания
- ![Функция очистки по дате и времени](ScreenShots/Part3/S3.png)
- ![Продолжение](ScreenShots/Part3/S4.png)
- Ввод времени начала
- Бесконечный цикл пока пользователь не введет корректное время
- Конвертируем в timestamp для проверки
1. date -d "время" +%s - конвертирует время в секунды с 1970 года
- Ищем файлы по дате создания
- Команды:
1. find / -type f -newermt "время1" ! -newermt "время2" - файлы созданные между время1 и время2
2. grep -E "[a-z]_[0-9]{6}\.[a-z]{1,3}$" - фильтрует по шаблону наших файлов
3. head -1000 - ограничивает количество для безопасности


- Метод 3: Очистка по маске имени
- ![Очистка по маске](ScreenShots/Part3/S5.png)
- ![Очистка по маске](ScreenShots/Part3/S6.png)
- Ищет все файлы и папки, содержащие маску в имени
- Примеры масок:
1. az_121125 - файлы/папки с "az" и датой 12.11.25
2. _121125 - все файлы/папки созданные 12.11.25
3. az - все файлы/папки содержащие "az"
  
# Скрипт main.sh
- Принимает один параметр (1, 2 или 3)
- Вызывает соответствующую функцию очистки
- Является "точкой входа" в программу
- ![Очистка по маске](ScreenShots/Part3/S7.png)
- ![Очистка по маске](ScreenShots/Part3/S8.png)

# Проверка
- Делаем имполняемым
- chmod +x main.sh
- chmod +x cleaners.sh
- Варианты использования:
- Используем лог
- ./main.sh 1
- ![Очистка по маске](ScreenShots/Part3/S9.png)
- Используем дату
- ./main.sh 2
- Вводим: 2025-11-12 02:00
- ![Очистка по дате](ScreenShots/Part3/S10.png)
- Используем маску
- ./main.sh 3
- Вводим: az_121125
- ![Очистка по маске](ScreenShots/Part3/S11.png)

## Часть 4. Генератор логов
- Создаем структуру:
- mkdir -p 04
- Создаем скрипт main.sh
- Коды ответов
- ![Коды](ScreenShots/Part4/S1.png)
- Функция генерации лога generate_log()
- ![Коды](ScreenShots/Part4/S2.png)
1. date -d "-${day_offset} days" - вычисляет дату для лога
2. RANDOM % 901 - случайное число от 0 до 900
3. 100 + ... - итого от 100 до 1000 записей

- Создаем массивы данных для генерации
- Прописсываем коды ответа HTTP
- Указываем HTTP методы
- Прописываем User-Агенты
- Включает:
1. Браузеры (Chrome, Firefox, Safari, Edge)
2. Поисковые боты (Googlebot, Bingbot)
3. Утилиты (curl, wget)
- ![Массивы данных для генерации](ScreenShots/Part4/S3.png)

- Генерируем записи с увеличенным временем 
- Прописываем случайные данные 
- Формируем запись в combined формате
- ![Массивы данных для генерации](ScreenShots/Part4/S4.png)
- Генерация временных меток:
-  Логика:
1. log_timestamp - начало дня (00:00:00)
2. (i * 86400 / record_count) - равномерно распределяет записи в течение дня
3. 86400 - количество секунд в дне
- Формирование записи лога
- printf '%s - - [%s] "%s %s HTTP/1.1" %s %s "%s" "%s"\n' \
    "$ip" "$time_local" "$method" "$url" "$response_code" "$body_size" "$referer" "$user_agent" >> "$filename

- Combined формат nginx:
- IP - - [timestamp] "method url protocol" status body_size "referer" "user_agent"

- Генерация корректного IP
- ![Генерация IP](ScreenShots/Part4/S5.png)
-  Каждый октет IP от 0 до 255, исключается конкретный невалидный IP.
-  Делаем скрипт исполняемым - chmod +x main.sh
# Проверка
- ./main.sh
- ![Тест](ScreenShots/Part4/S6.png)
- Пример логов
- ![Тест](ScreenShots/Part4/S7.png)

## Part 5. Мониторинг
- Создадим скрипт для мониторинга - main.sh
- Функция для справки о main.sh
- ![Справка](ScreenShots/Part5/S1.png)
- Проверка на валидацию параметров
- ![Справка](ScreenShots/Part5/S2.png)
- Функция анализа логов
- Сортировка по коду ответа
- ![Сортировка по коду ответа](ScreenShots/Part5/S3.png)
- Что делает:
1. Группирует все записи по HTTP коду ответа
2. Сортирует коды численно (200, 201, 400, 401...)
3. Показывает количество записей для каждого кода
4. Выводит все записи сгруппированные по кодам
- Сортировка по уникальному IP
- ![Сортировка по IP](ScreenShots/Part5/S4.png)
- Все уникальные IP
- Что делает:
1. Извлекает IP адреса из первого поля
2. Фильтрует только валидные IP (формат X.X.X.X)
3. Удаляет дубликаты
4. Сортирует IP численно
5. Показывает общее количество уникальных IP

- Сортировка по ошибкам
- ![Сортировка по ошибкам](ScreenShots/Part5/S5.png)
- Что делает:
1. Находит все запросы с кодами 400-599
2. Выводит полные строки логов с ошибками
3. Подсчитывает общее количество ошибок

- Сортировка по уникальному ip среди ошибок
- ![Сортировка по ip среди ошибок](ScreenShots/Part5/S6.png)
- Что делает:
1. Находит IP адреса, с которых приходили ошибочные запросы
2. Подсчитывает количество ошибок для каждого IP
3. Сортирует IP по количеству ошибок (по убыванию)
4. Показывает топ-5 IP с наибольшим количеством ошибок

- Устанавливаем права- chmod +x main.sh
# Тестирование 
- Тест без параметров - ./main.sh
- Тест с неправильным количеством параметров - ./main.sh 1 2
- Тест с неверным параметром - ./main.sh 5
- ![Тесты проверок](ScreenShots/Part5/S7.png)

- Режим 1: Записи по кодам ответа
- ./main.sh 1 | head -50  - покажет первые 50 логов
- ![Записи по кодам овтета](ScreenShots/Part5/S8.png)

- Режим 2: Уникальные IP
- ![Униакальные ip](ScreenShots/Part5/S9.png)

- Режим 3: Поиск ошибок
- ![Поиск ошибок](ScreenShots/Part5/S11.png)

- Режим 4: Поиск ошибок с уникальными IP
- ![Униакальные ip](ScreenShots/Part5/S10.png)
## Part 6. GoAccess
- Обновляем пакеты и устанавливаем GoAccess
- sudo apt update
- sudo apt install goaccess
- Проверяем установку
- goaccess --version
- ![Установка goAcces](ScreenShots/Part6/S1.png)
- Быстрый анализ в консоли
- goaccess access_*.log --log-format=COMBINED
- ![ goAcces](ScreenShots/Part6/S2.png)
- Создаем папку для отчетов
- mkdir -p 06
- Генерируем HTML отчет
1. goaccess ../04/nginx_logs/access_*.log \
2. -o report.html \
3. --log-format=COMBINED \
4. --real-time-html \
5. --daemonize

- На виртуальной машине
- Запускаем простой HTTP сервер для просмотра отчета
- python3 -m http.server 8080 --bind 127.0.0.1
- На Винде
- ssh -L 8080:localhost:8080 user1@192.168.56.101 - Создаем SSH тунель
- ![ goAcces](ScreenShots/Part6/S4.png)
- Что показывает GoAccess Dashboard:
1. General Statistics (Общая статистика)
2. Time Distribution (Распределение по времени)
3. Visitors (Посетители)
4.  Requests (Запросы)
5.  HTTP Status Codes (Коды ответа)
6.  Referrers (Источники)
7.   User Agents (Браузеры)
8.   
## Part 7. Prometheus и Grafana
- Создаем пользователя для Prometheus
1. sudo useradd --no-create-home --shell /bin/false prometheus
- Создали пользователя prometheus без домашней директории
- Это безопасность - сервис работает под отдельным пользователем
1. sudo mkdir /etc/prometheus /var/lib/prometheus
- /etc/prometheus - для конфигурационных файлов
- /var/lib/prometheus - для базы данных временных рядов
2. sudo chown prometheus:prometheus /etc/prometheus /var/lib/prometheus
- ![ Создаем пользователя](ScreenShots/Part7/S1.png)
- Скачиваем и устанавливаем Prometheus
1. cd /tmp
2. wget https://github.com/prometheus/prometheus/releases/download/v2.47.0/prometheus-2.47.0.linux-amd64.tar.gz
- Скачали официальный релиз Prometheus
3. tar xvf prometheus-2.47.0.linux-amd64.tar.gz
- Распаковали архив
4. cd prometheus-2.47.0.linux-amd64
- Скопировали исполняемый файл в /usr/local/bin/
- ![  Скачиваем Prometheus](ScreenShots/Part7/S2.png)
- ![Устанавливаем](ScreenShots/Part7/S3.png)

- Копируем бинарники
1. sudo cp prometheus /usr/local/bin/
2. sudo cp promtool /usr/local/bin/
3. sudo chown prometheus:prometheus /usr/local/bin/prometheus /usr/local/bin/promtool
- ![Копируем](ScreenShots/Part7/S4.png)

- Копируем конфиги
1. sudo cp -r consoles /etc/prometheus
2. sudo cp -r console_libraries /etc/prometheus
3. sudo cp prometheus.yml /etc/prometheus/
4. sudo chown -R prometheus:prometheus /etc/prometheus
- ![Копируем](ScreenShots/Part7/S5.png)
- Создаем файл конфигурации Prometheus
- sudo nano /etc/prometheus/prometheus.yml
- ![файл конфиг](ScreenShots/Part7/S6.png)
- sudo chown prometheus:prometheus /etc/prometheus/prometheus.yml

- Создаем systemd service
- sudo nano /etc/systemd/system/prometheus.service 
- ![systemd service](ScreenShots/Part7/S7.png)

- Запускаем Prometheus
1. sudo systemctl daemon-reload
- daemon-reload - перечитал конфигурацию systemd
2. sudo systemctl start prometheus
3. sudo systemctl enable prometheus
- enable - включил автозапуск при boot
- ![systemd service](ScreenShots/Part7/S8.png)
- Проверка 
- ![systemd service](ScreenShots/Part7/S9.png)

- Установка Node Exporter
- # Скачиваем и устанавливаем Node Exporter
1. cd /tmp
2. wget https://github.com/prometheus/node_exporter/releases/download/v1.6.1/node_exporter-1.6.1.linux-amd64.tar.gz
3. tar xvf node_exporter-1.6.1.linux-amd64.tar.gz
4. cd node_exporter-1.6.1.linux-amd64
- Копируем бинарник
- sudo cp node_exporter /usr/local/bin/
- sudo chown prometheus:prometheus /usr/local/bin/node_exporter

- Создаем systemd service для Node Exporter
- sudo nano /etc/systemd/system/node_exporter.service
- ![systemd service](ScreenShots/Part7/S10.png)
- Запускаем Node Exporter
- sudo systemctl daemon-reload
- sudo systemctl start node_exporter
- sudo systemctl enable node_exporter


- Устанавливаем Grafana
1. sudo apt-get install -y software-properties-common
2. sudo add-apt-repository "deb https://packages.grafana.com/oss/deb stable main"
3. wget -q -O - https://packages.grafana.com/gpg.key | sudo apt-key add -
4. sudo apt-get update
5. sudo apt-get install grafana

- Запускаем Grafana
1. sudo systemctl daemon-reload
2. sudo systemctl start grafana-server
3. sudo systemctl enable grafana-server
- ![systemd service](ScreenShots/Part7/S11.png)

- Откроем порты в брандмауэре
- sudo ufw allow 3000/tcp
- sudo ufw allow 9090/tcp
- sudo ufw allow 9100/tcp

- Проверяем что все работает 
1. sudo systemctl status prometheus
2. sudo systemctl status node_exporter  
3. sudo systemctl status grafana-server

- Через винду подключаемся к VM
- ssh -L 9090:localhost:9090 -L 3000:localhost:3000 -L 9100:localhost:9100 user1@192.168.56.101

- Теперь можно открывать 
- Grafana: http://localhost:3000
1. Логин: admin 
2. Пароль: admin
- Prometheus: http://localhost:9090
- Node Exporter метрики: http://localhost:9100/metrics

- Настройка Grafana:
- ![Grafana](ScreenShots/Part7/S12.png)
- В Grafana - Configuration  - Data Sources - Add data source - Prometheus
- URL: http://localhost:9090
- Save & Test
- ![Grafana](ScreenShots/Part7/S13.png)

- Импортируйте дашборд
- Create - Import
- В поле Import via grafana.com введим : 1860 - Load
- Выберите Prometheus как Data Source - Import
- ![Grafana](ScreenShots/Part7/S14.png)
- ![Grafana](ScreenShots/Part7/S15.png)

- Установливаем stress
- user1@ws1:~$ sudo apt-get install -y stress
- Запускаем
- stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 30s

- Засоряем систему с помощью скрипта из второй части
- ![Grafana](ScreenShots/Part7/S15.png)
- Смотрим даш борды в Grafana
- ![Grafana](ScreenShots/Part7/S15.png)

## Part 8. Готовый дашборд
# Установка готового дашборда Node Exporter Quickstart
- Create - Import
- Введим ID: 15172 (Node Exporter Quickstart and Dashboard)
- Load
- Выбераем Prometheus как Data Source
- Import
- Запускаем тест stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 30s
- ![Grafana](ScreenShots/Part8/S1.png)
- ![Grafana](ScreenShots/Part8/S2.png)
- ![Grafana](ScreenShots/Part8/S3.png)

# Подготовка к сетевым тестам
- На основной VM (ws1) установим iperf3
- sudo apt-get install -y iperf3
- Запускаем iperf3 сервер на ws1
- iperf3 -s

- На второй VM (ws2) также установим
- Установим iperf3
- sudo apt-get install -y iperf3
- Установим Node Exporter 
- cd /tmp
- wget https://github.com/prometheus/node_exporter/releases/download/v1.6.1/node_exporter-1.6.1.linux-amd64.tar.gz
- tar xvf node_exporter-1.6.1.linux-amd64.tar.gz
- sudo cp node_exporter-1.6.1.linux-amd64/node_exporter /usr/local/bin/
- sudo ./node_exporter


- Настройка Prometheus для сбора с обеих машин
- sudo nano /etc/prometheus/prometheus.yml
- ![Grafana](ScreenShots/Part8/S4.png)
- Теперь запустим сетевой тест
- iperf3 -c 192.168.56.101 -t 60
-  ![Grafana](ScreenShots/Part8/S5.png)
-  ![Grafana](ScreenShots/Part8/S6.png)
-  ![Grafana](ScreenShots/Part8/S6.png)