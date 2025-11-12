  GNU nano 4.8                                                                                                    validators.sh                                                                                                              
#!/bin/bash

validate_parameters() {
    # Проверка количества параметров
    if [ $# -ne 3 ]; then
        echo "Ошибка: Необходимо 3 параметра"
        return 1
    fi

    # Параметр 1: Буквы для папок (только английские буквы, не более 7)
    if [[ ! "$1" =~ ^[a-zA-Z]{1,7}$ ]]; then
        echo "Ошибка: Параметр 1 должен содержать только английские буквы (1-7 символов)"
        return 1
    fi

    # Параметр 2: Буквы для файлов (формат: name.ext)
    if [[ ! "$2" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo "Ошибка: Параметр 2 должен быть в формате 'name.ext' (name: 1-7 букв, ext: 1-3 буквы)"
        return 1
    fi

    # Параметр 3: Размер файла (число с Mb в конце)
    if [[ ! "$3" =~ ^([0-9]{1,3})Mb$ ]] || [ "${3%Mb}" -gt 100 ]; then
        echo "Ошибка: Параметр 3 должен быть в формате 'NMb' где N <= 100"
        return 1
    fi

    return 0
}

check_free_space() {
    # Используем df -h / как указано в задании
    local free_space_gb=$(df -h / | awk 'NR==2 {gsub("G","",$4); print $4}')
    local free_space_mb=$(df / | awk 'NR==2 {print $4}')  # в KB

    # Конвертируем в MB для проверки
    local free_space_mb=$((free_space_mb / 1024))

    if [ $free_space_mb -lt 1024 ]; then  # 1024 MB = 1 GB
        echo "Остановка: в файловой системе осталось менее 1 ГБ свободного места"
        echo "Текущее свободное место: ${free_space_gb}GB"
        return 1
    fi
    return 0
}

# Функция для поиска подходящих путей (исключая пути с bin и sbin)
find_suitable_paths() {
    # Ищем директории, исключая системные и пути с bin/sbin
        find / -type d 2>/dev/null | \
    grep -v -E "(/bin|/sbin|/dev|/proc|/sys|/run|/boot|/snap|/lost\+found)" | \
    head -100
}