#!/bin/bash
# Дом: то же, что net.sh, но интерфейс enp0s8
bash "$(dirname "$0")/net.sh" "$1" "${2:-enp0s8}"
