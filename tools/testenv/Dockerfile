FROM ubuntu:26.04
# ca.crt: the certificate of your proxy, or an empty file (testenv.sh build writes it)
COPY ca.crt /tmp/ca.crt
ARG P
RUN sed -i 's|http://|https://|g' /etc/apt/sources.list.d/*.sources && printf 'Acquire::https::Proxy "%s";\nAcquire::https::CAInfo "/tmp/ca.crt";\nAPT::Install-Recommends "false";\n' "$P" > /etc/apt/apt.conf.d/99p && rm -f /etc/apt/apt.conf.d/docker-*
# the image leaves the translations out: --lang needs them
RUN sed -i '/usr\/share\/locale/d' /etc/dpkg/dpkg.cfg.d/*
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ca-certificates xz-utils dbus-x11 xvfb xdotool imagemagick x11-utils sudo git curl fontconfig libxcb-cursor0 wmctrl locales
RUN locale-gen fr_FR.UTF-8 de_DE.UTF-8 es_ES.UTF-8 it_IT.UTF-8 pt_BR.UTF-8
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y -qq plasma-desktop plasma-workspace kwin-x11 breeze qt6-style-kvantum kwin-style-aurorae dolphin konsole kate gwenview kcalc ark okular systemsettings plasma-systemmonitor plasma-discover kdialog polkit-kde-agent-1 qdbus-qt6 qml6-module-org-kde-kirigami kde-config-gtk-style breeze-gtk-theme gnome-calculator gnome-text-editor gtk-3-examples libadwaita-1-examples libnotify-bin plasma-nm plasma-pa bluedevil powerdevil kde-spectacle mesa-utils libgl1-mesa-dri papirus-icon-theme fonts-inter fonts-jetbrains-mono kinfocenter kscreen ksshaskpass kwalletmanager print-manager plasma-widgets-addons pavucontrol-qt filelight elisa || true
RUN dpkg -l | grep -cE 'plasma|dolphin|kvantum'
# GTK apps: the portal tells libadwaita about the dark mode
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xdg-desktop-portal xdg-desktop-portal-kde xdg-desktop-portal-gtk flatpak gtk-4-examples procps || true
# --hardware: simulated Wi-Fi, Bluetooth, battery, sound and phone (hardware.py)
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-dbusmock python3-dbus python3-gi kdeconnect wireplumber pulseaudio-utils || true
RUN printf '<!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN" "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd"><busconfig><policy context="default"><allow own="*"/><allow send_destination="*" eavesdrop="true"/><allow eavesdrop="true"/></policy></busconfig>' > /etc/dbus-1/system.d/zz-testenv.conf
