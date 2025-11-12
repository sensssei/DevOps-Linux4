#!/bin/bash

# Генерирует имя с сохранением порядка символов (минимальная длина 5 + дата)
generate_ordered_name() {
    local chars="$1"
    local min_length="$2"
    local include_date="${3:-true}"

    local base_name=""
    local char_count=${#chars}

    # Гарантируем использование всех символов хотя бы раз
    for ((i=0; i<char_count; i++)); do
        base_name="${base_name}${chars:$i:1}"
    done

    # Добавляем случайные символы из заданного набора до минимальной длины
    while [ ${#base_name} -lt $min_length ]; do
        local index=$((RANDOM % char_count))
        base_name="${base_name}${chars:$index:1}"
    done

    # Добавляем дополнительные символы для разнообразия
    local extra_chars=$((RANDOM % 7))
    for ((i=0; i<extra_chars; i++)); do
        local index=$((RANDOM % char_count))
        base_name="${base_name}${chars:$index:1}"
    done

    if [ "$include_date" = "true" ]; then
        local date_suffix=$(date +%d%m%y)
        echo "${base_name}_${date_suffix}"
    else
        echo "${base_name}"
    fi
}

# Генерирует расширение файла
generate_extension() {
    local chars="$1"
    local max_length="$2"

    local extension=""
    local char_count=${#chars}

    # Для расширения используем только указанные символы без даты
    local length=$((1 + RANDOM % max_length))

    # Используем все символы если возможно
    if [ $length -ge $char_count ]; then
        extension="$chars"
        # Добавляем случайные символы если нужно
        while [ ${#extension} -lt $length ]; do
            local index=$((RANDOM % char_count))
            extension="${extension}${chars:$index:1}"
        done
    else
        # Используем часть символов
        for ((i=0; i<length; i++)); do
            local index=$((RANDOM % char_count))
            extension="${extension}${chars:$index:1}"
        done
    fi

    echo "$extension"
}