#!/bin/bash

validate_parameters() {
    if [ $# -ne 6 ]; then
        echo "Ошибка: Необходимо 6 параметров"
        return 1
    fi

    if [[ ! "$1" =~ ^/ ]]; then
        echo "Ошибка: Параметр 1 должен быть абсолютным путем"
        return 1
    fi

    if [[ ! "$2" =~ ^[0-9]+$ ]] || [ "$2" -le 0 ]; then
        echo "Ошибка: Параметр 2 должен быть положительным целым числом"
        return 1
    fi

    if [[ ! "$3" =~ ^[a-zA-Z]{1,7}$ ]]; then
        echo "Ошибка: Параметр 3 должен содержать только английские буквы (1-7 символов)"
        return 1
    fi

    if [[ ! "$4" =~ ^[0-9]+$ ]] || [ "$4" -le 0 ]; then
        echo "Ошибка: Параметр 4 должен быть положительным целым числом"
        return 1
    fi

    if [[ ! "$5" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo "Ошибка: Параметр 5 должен быть в формате 'name.ext'"
        return 1
    fi

    if [[ ! "$6" =~ ^([0-9]{1,3})kb$ ]] || [ "${6%kb}" -gt 100 ]; then
        echo "Ошибка: Параметр 6 должен быть в формате 'Nkb' где N <= 100"
        return 1
    fi

    return 0
}

check_free_space() {
    local free_kb=$(df / | awk 'NR==2 {print $4}')
    local free_gb=$((free_kb / 1024 / 1024))

    if [ $free_gb -le 1 ]; then
        echo "Ошибка: В файловой системе осталось менее 1 ГБ свободного места"
        return 1
    fi
    return 0
}