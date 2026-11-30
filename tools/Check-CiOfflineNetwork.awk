# Settings flags alone can disagree with an emulator's actual active network.
/^airplaneMode=/ { airplane_count++; airplane_ok = ($0 == "airplaneMode=1") }
/^Wifi is / { wifi_count++; wifi_ok = ($0 == "Wifi is disabled") }
/^Active default network:/ { network_count++; network_ok = ($0 == "Active default network: none") }
END {
    if (airplane_count != 1 || !airplane_ok || wifi_count != 1 || !wifi_ok ||
        network_count != 1 || !network_ok) exit 1
}
