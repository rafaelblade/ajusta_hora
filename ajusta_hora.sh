#!/usr/bin/env bash

# Criado por Rafael Barbosa(Blade)

#set -x # (Para debugar se preciso)

NTP_SERVER="a.ntp.br"

function ajusta_hora () {
    # É necessário parar o ntpd porque caso a data esteja muito divergente da atual ele não permite mudar.
    service ntp stop > /dev/null 2>&1 && echo "Parando o serviço ntpd" || echo "Não foi possível parar o serviço ntp. Há a chance do script não funcionar"

    ntpdate -4 "$NTP_SERVER" > /dev/null

    local data_ajustada="$(date '+%Y-%m-%d %H:%M:%S')"
    date -s "$data_ajustada" > /dev/null && echo "Data do sistema atualizada" || echo "Erro ao atualizar a data e hora do sistema 'date'"

    # Atualiza o relógio do hardware
    hwclock --set --date="$data_ajustada" && echo "Data do hardware atualizada" || echo "Erro ao atualizar a data e hora do hardware 'hw-clock'"

    service ntp start > /dev/null 2>&1 && echo "Serviço ntpd reiniciado" || echo "Falha ao iniciar o serviço ntpd"

    # Printa a hora e data atualizada
    echo "Data e hora: $data_ajustada"

    exit 0
}

while true; do # Cria um loop para atualizar somente após detectar internet
    if ping -c 1 $NTP_SERVER > /dev/null; then
        ajusta_hora
        break
    else
        sleep 10
    fi
done
