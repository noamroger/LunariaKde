#!/usr/bin/env python3
"""Simulated hardware for the test session (testenv.sh start NAME --hardware).

System bus, with python-dbusmock: Wi-Fi networks (NetworkManager), Bluetooth
devices (BlueZ) and a battery (UPower). Session bus: screen brightness, power
profiles and a phone (KDE Connect), which powerdevil and kdeconnectd cannot
offer without real hardware. Every call that changes something is written to
/tmp/hardware.log, so a test can check that a button reached the service.
"""
import subprocess
import sys
import time

import dbus
import dbus.mainloop.glib
import dbus.service
from gi.repository import GLib

LOG = open("/tmp/hardware.log", "a", buffering=1)
MOCK = "org.freedesktop.DBus.Mock"
PROPS = "org.freedesktop.DBus.Properties"


def log(*words):
    print(*words, file=LOG)


def mock(template, name):
    subprocess.Popen([sys.executable, "-m", "dbusmock", "--system", "--template", template],
                     stdout=open(f"/tmp/mock-{template}.log", "w"), stderr=subprocess.STDOUT)
    bus = dbus.SystemBus()
    for _ in range(50):
        if bus.name_has_owner(name):
            return bus
        time.sleep(0.1)
    raise SystemExit(f"{name} did not start")


# ---------------------------------------------------------------- system bus
def wifi():
    name, path = "org.freedesktop.NetworkManager", "/org/freedesktop/NetworkManager"
    nm = dbus.Interface(mock("networkmanager", name).get_object(name, path), MOCK)
    dev = nm.AddWiFiDevice("wifi0", "wlan0", 100)
    wpa2 = 0x100   # PSK
    points = [("home", "Maison", 82, wpa2), ("cafe", "Cafe du coin", 57, 0),
              ("neighbour", "Livebox-4F20", 41, wpa2), ("phone", "Pixel 10 Pro", 66, wpa2),
              ("far", "FreeWifi_secure", 18, wpa2)]
    paths = {}
    for i, (ap, ssid, strength, security) in enumerate(points):
        paths[ap] = nm.AddAccessPoint(dev, ap, ssid, f"00:23:F8:7E:12:B{i}", 2, 5180, 54000,
                                      dbus.Byte(strength), security)
    paths["office"] = nm.AddAccessPoint(dev, "office", "Bureau", "00:23:F8:7E:12:C0", 2, 5180, 54000,
                                        dbus.Byte(74), 0x200)   # 802.1X, company network
    known = nm.AddWiFiConnection(dev, "home", "Maison", "wpa-psk")
    nm.AddWiFiConnection(dev, "phone", "Pixel 10 Pro", "wpa-psk")
    # KDE also wants the cipher, which AddWiFiConnection refuses
    for ap in ("home", "neighbour", "phone", "far"):
        dbus.Interface(dbus.SystemBus().get_object(name, paths[ap]), MOCK).UpdateProperties(
            name + ".AccessPoint", {"RsnFlags": dbus.UInt32(0x188), "Flags": dbus.UInt32(1)})
    dbus.Interface(dbus.SystemBus().get_object(name, paths["office"]), MOCK).UpdateProperties(
        name + ".AccessPoint", {"RsnFlags": dbus.UInt32(0x288), "Flags": dbus.UInt32(1)})
    active = nm.AddActiveConnection([dev], known, paths["home"], "home", 2)
    nm.SetDeviceActive(dev, active)
    device = dbus.Interface(dbus.SystemBus().get_object(name, dev), MOCK)
    device.AddMethod(name + ".Device", "Disconnect", "", "", f"""
manager = objects["{path}"]
for active in list(manager.props["{name}"]["ActiveConnections"]):
    manager.RemoveActiveConnection("{dev}", active)
""")
    device.AddProperties(
        name + ".Device.Wireless", {"ActiveAccessPoint": dbus.ObjectPath(paths["home"], variant_level=1)})
    nm.AddProperties(name, {"PrimaryConnection": dbus.ObjectPath(active, variant_level=1),
                            "PrimaryConnectionType": "802-11-wireless"})
    nm.SetGlobalConnectionState(70)
    nm.SetConnectivity(4)


def bluetooth():
    bus = mock("bluez5", "org.bluez")
    bluez = dbus.Interface(bus.get_object("org.bluez", "/"), "org.bluez.Mock")
    # KDE ignores BlueZ without this interface in the object list
    dbus.Interface(bus.get_object("org.bluez", "/org/bluez"), MOCK).AddProperties(
        "org.bluez.ProfileManager1", {"Mock": True})
    bluez.AddAdapter("hci0", "lunaria-pc")
    devices = [("11:22:33:44:55:66", "WH-1000XM5", "audio-headset", 0x240418, True),
               ("11:22:33:44:55:77", "MX Master 3S", "input-mouse", 0x002580, False)]
    for address, alias, icon, kind, connected in devices:
        path = bluez.AddDevice("hci0", address, alias)
        bluez.PairDevice("hci0", address)
        obj = bus.get_object("org.bluez", path)
        dbus.Interface(obj, MOCK).UpdateProperties("org.bluez.Device1", {
            "Icon": icon, "Class": dbus.UInt32(kind)})
        if connected:
            bluez.ConnectDevice("hci0", address)
        else:
            bluez.DisconnectDevice("hci0", address)


def battery():
    name, path = "org.freedesktop.UPower", "/org/freedesktop/UPower"
    upower = dbus.Interface(mock("upower", name).get_object(name, path), MOCK)
    upower.SetDeviceProperties(upower.AddAC("mock_AC", "AC"), {"Online": False})
    mock("upower_power_profiles_daemon", "org.freedesktop.UPower.PowerProfiles")
    upower.UpdateProperties(name, {"OnBattery": True})
    upower.AddDischargingBattery("mock_BAT", "Battery", 78.0, 3 * 3600 + 600)


# ---------------------------------------------------------------- session bus
class Properties(dbus.service.Object):
    """An object whose properties are in self.props: {interface: {name: value}}."""
    props = {}

    @dbus.service.method(PROPS, in_signature="ss", out_signature="v")
    def Get(self, iface, name):
        return self.props[iface][name]

    @dbus.service.method(PROPS, in_signature="s", out_signature="a{sv}")
    def GetAll(self, iface):
        return self.props.get(iface, {})

    @dbus.service.signal(PROPS, signature="sa{sv}as")
    def PropertiesChanged(self, iface, changed, invalidated):
        pass


BRIGHTNESS = "org.kde.ScreenBrightness"


class Display(Properties):
    def __init__(self, bus, name, label, internal, value, root):
        self.name, self.root = name, root
        self.props = {BRIGHTNESS + ".Display": {
            "Label": label, "IsInternal": internal, "MaxBrightness": dbus.Int32(10000),
            "Brightness": dbus.Int32(value)}}
        super().__init__(bus, f"/org/kde/ScreenBrightness/{name}")

    def store(self, value, sender, context):
        self.props[BRIGHTNESS + ".Display"]["Brightness"] = dbus.Int32(value)
        log("brightness", self.name, value)
        self.root.BrightnessChanged(self.name, value, sender, context)

    @dbus.service.method(BRIGHTNESS + ".Display", in_signature="iu", sender_keyword="sender")
    def SetBrightness(self, value, flags, sender=None):
        self.store(value, sender, "")

    @dbus.service.method(BRIGHTNESS + ".Display", in_signature="ius", sender_keyword="sender")
    def SetBrightnessWithContext(self, value, flags, context, sender=None):
        self.store(value, sender, context)


class Brightness(Properties):
    def __init__(self, bus):
        self.props = {BRIGHTNESS: {"DisplaysDBusNames": dbus.Array(["display0", "display1"], signature="s")}}
        super().__init__(bus, "/org/kde/ScreenBrightness")
        self.displays = [Display(bus, "display0", "Built-in Screen", True, 7200, self),
                         Display(bus, "display1", "DELL U2723QE", False, 4500, self)]

    @dbus.service.signal(BRIGHTNESS, signature="siss")
    def BrightnessChanged(self, name, value, client, context):
        pass


PROFILE = "org.kde.Solid.PowerManagement.Actions.PowerProfile"


class Profiles(dbus.service.Object):
    current = "balanced"

    @dbus.service.method(PROFILE, out_signature="as")
    def profileChoices(self):
        return ["power-saver", "balanced", "performance"]

    @dbus.service.method(PROFILE, out_signature="s")
    def currentProfile(self):
        return self.current

    @dbus.service.method(PROFILE, out_signature="s")
    def configuredProfile(self):
        return self.current

    @dbus.service.method(PROFILE, out_signature="s")
    def performanceInhibitedReason(self):
        return ""

    @dbus.service.method(PROFILE, out_signature="s")
    def performanceDegradedReason(self):
        return ""

    @dbus.service.method(PROFILE, out_signature="aa{sv}")
    def profileHolds(self):
        return dbus.Array([], signature="a{sv}")

    @dbus.service.method(PROFILE, in_signature="s")
    def setProfile(self, name):
        log("profile", name)
        self.current = str(name)
        self.currentProfileChanged(name)
        self.configuredProfileChanged(name)

    @dbus.service.signal(PROFILE, signature="s")
    def currentProfileChanged(self, name):
        pass

    @dbus.service.signal(PROFILE, signature="s")
    def configuredProfileChanged(self, name):
        pass


CONNECT = "org.kde.kdeconnect"
PHONE = "a1b2c3d4"


class Daemon(dbus.service.Object):
    @dbus.service.method(CONNECT + ".daemon", in_signature="bb", out_signature="as")
    def devices(self, reachable=False, paired=False):
        return [PHONE]

    @dbus.service.method(CONNECT + ".daemon", in_signature="bb", out_signature="a{ss}")
    def deviceNames(self, reachable=False, paired=False):
        return {PHONE: "Pixel 10 Pro"}

    @dbus.service.method(CONNECT + ".daemon", out_signature="s")
    def announcedName(self):
        return "lunaria-pc"


class Phone(Properties):
    def __init__(self, bus):
        self.props = {CONNECT + ".device": {
            "type": "phone", "name": "Pixel 10 Pro", "iconName": "smartphone",
            "statusIconName": "smartphone-connected", "isReachable": True, "isPaired": True,
            "isPairRequested": False, "isPairRequestedByPeer": False, "pairState": dbus.Int32(3),
            "supportedPlugins": dbus.Array([], signature="s")}}
        super().__init__(bus, f"/modules/kdeconnect/devices/{PHONE}")

    @dbus.service.method(CONNECT + ".device", in_signature="s", out_signature="b")
    def hasPlugin(self, name):
        return name in ("kdeconnect_battery", "kdeconnect_findmyphone", "kdeconnect_sftp", "kdeconnect_clipboard")

    @dbus.service.method(CONNECT + ".device", out_signature="as")
    def loadedPlugins(self):
        return ["kdeconnect_battery", "kdeconnect_findmyphone", "kdeconnect_sftp", "kdeconnect_clipboard"]

    @dbus.service.method(CONNECT + ".device", out_signature="b")
    def isPaired(self):
        return True


class PhoneBattery(Properties):
    props = {CONNECT + ".device.battery": {"charge": dbus.Int32(64), "isCharging": False, "hasBattery": True,
                                           "iconName": "battery-060-symbolic"}}


class PhoneAction(dbus.service.Object):
    @dbus.service.method(CONNECT + ".device.findmyphone")
    def ring(self):
        log("phone ring")

    @dbus.service.method(CONNECT + ".device.sftp", out_signature="b")
    def startBrowsing(self):
        log("phone browse")
        return True

    @dbus.service.method(CONNECT + ".device.clipboard")
    def sendClipboard(self):
        log("phone clipboard")


class Mains(dbus.service.Object):
    @dbus.service.method("org.freedesktop.PowerManagement", out_signature="b")
    def GetPowerSaveStatus(self):   # what Plasma reads as "on battery"
        return True


def session():
    bus = dbus.SessionBus()
    keep = [Brightness(bus), Profiles(bus, "/org/kde/Solid/PowerManagement/Actions/PowerProfile"),
            Daemon(bus, "/modules/kdeconnect"), Phone(bus),
            Mains(bus, "/org/freedesktop/PowerManagement")]
    base = f"/modules/kdeconnect/devices/{PHONE}/"
    keep += [PhoneBattery(bus, base + "battery")]
    keep += [PhoneAction(bus, base + n) for n in ("findmyphone", "sftp", "clipboard")]
    keep += [dbus.service.BusName(n, bus) for n in (
        BRIGHTNESS, "org.kde.Solid.PowerManagement", "org.freedesktop.PowerManagement", CONNECT)]
    return keep


def sound():
    for command in ("pipewire", "wireplumber", "pipewire-pulse"):
        subprocess.Popen([command], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        time.sleep(0.7)
    for name, label in (("speakers", "Built-in Speakers"), ("headset", "WH-1000XM5"), ("hdmi", "DELL U2723QE")):
        subprocess.run(["pactl", "load-module", "module-null-sink", f"sink_name={name}",
                        f"sink_properties='device.description=\"{label}\"'"], stdout=subprocess.DEVNULL)
    subprocess.run(["pactl", "load-module", "module-null-sink", "media.class=Audio/Source/Virtual",
                    "sink_name=mic", "sink_properties='device.description=\"Built-in Microphone\"'"],
                   stdout=subprocess.DEVNULL)
    subprocess.run(["pactl", "set-default-sink", "speakers"])
    subprocess.run(["pactl", "set-sink-volume", "speakers", "62%"])


dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
for step in (battery, bluetooth, wifi, sound):
    try:
        step()
    except Exception as error:   # one missing service must not stop the others
        log("failed", step.__name__, error)
kept = session()
log("ready")
GLib.MainLoop().run()
