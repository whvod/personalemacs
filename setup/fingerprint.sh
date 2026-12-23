#!/bin/sh
# Fingerprint reader 06cb:00a2 (ThinkPad L380 Yoga) for fprintd.
#
#   sudo setup/fingerprint.sh install     driver + daemon; login is not changed
#   sudo setup/fingerprint.sh on          finger for sudo and login (password still works)
#   sudo setup/fingerprint.sh off         password only
#   sudo setup/fingerprint.sh uninstall   off, and back to Mint's own fprintd
#
# libfprint has no driver for this reader. This uses python-validity PR #261
# (https://github.com/uunicorn/python-validity/pull/261) behind open-fprintd,
# which takes fprintd's place, both at fixed commits in /opt/fingerprint.
# fingerprint.patch closes holes in open-fprintd that let any program pass sudo.
#
# Then:  sudo fprintd-enroll -f right-index-finger YOU   (enrolling needs root)
#        fprintd-verify                                  (try a wrong finger too)

DIR=/opt/fingerprint
UNITS=/etc/systemd/system
POLICY=/etc/dbus-1/system.d/io.github.uunicorn.Fprint.conf
SLEEP=/usr/lib/systemd/system-sleep/fingerprint
DRIVER_URL=https://github.com/dmitriy-myz/python-validity.git
DRIVER_COMMIT=81d98fdfb4d0330309887ac63c0c35957c8fdfd6
DAEMON_URL=https://github.com/uunicorn/open-fprintd.git
DAEMON_COMMIT=b7073730bccca36e84484e3fcb4f8253ea038d07

die() { echo "fingerprint.sh: $*" >&2; exit 1; }

# fetch URL COMMIT DIR
fetch() {
  git init -q "$3" &&
  git -C "$3" fetch -q --depth 1 "$1" "$2" &&
  git -C "$3" -c advice.detachedHead=false checkout -q FETCH_HEAD &&
  [ "$(git -C "$3" rev-parse HEAD)" = "$2" ]
}

install_all() {
  patch=$(cd "$(dirname "$0")" && pwd)/fingerprint.patch
  [ -f "$patch" ] || die "missing $patch"
  lsusb -d 06cb:00a2 >/dev/null || die "no 06cb:00a2 reader on this machine"

  apt-get install -y git usbutils fprintd libpam-fprintd python3-usb \
    python3-numpy python3-cryptography python3-yaml python3-dbus python3-gi ||
    die "apt failed"

  # Get everything ready first; the system only changes once this has worked.
  umask 022
  new=$(mktemp -d /opt/fingerprint.XXXXXX) || exit 1
  trap 'rm -rf "$new"' EXIT
  chmod 755 "$new"
  fetch "$DRIVER_URL" "$DRIVER_COMMIT" "$new/driver" || die "driver download failed"
  fetch "$DAEMON_URL" "$DAEMON_COMMIT" "$new/daemon" || die "daemon download failed"
  git -C "$new/daemon" apply "$patch" || die "patch does not apply"

  systemctl stop python3-validity.service 2>/dev/null
  rm -rf "$DIR"
  mv "$new" "$DIR" || die "could not install to $DIR"
  trap - EXIT

  cp "$DIR/driver/dbus_service/io.github.uunicorn.Fprint.conf" "$POLICY"

  # Hides Mint's fprintd.service, which D-Bus starts on demand.
  cat > "$UNITS/fprintd.service" <<EOF
[Unit]
Description=Fingerprint daemon (open-fprintd, from personalemacs)

[Service]
Type=dbus
BusName=net.reactivated.Fprint
Environment=PYTHONPATH=$DIR/daemon
ExecStart=/usr/bin/python3 -B $DIR/daemon/dbus_service/open-fprintd
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
NoNewPrivileges=yes
EOF

  # The driver exits when the sensor reboots: Restart brings it back.
  # usbreset: a start that failed halfway leaves the sensor hung.
  cat > "$UNITS/python3-validity.service" <<EOF
[Unit]
Description=Fingerprint reader driver (python-validity, from personalemacs)
After=dbus.service
StartLimitIntervalSec=120
StartLimitBurst=8

[Service]
Environment=PYTHONPATH=$DIR/driver
ExecStartPre=-/usr/bin/usbreset 06cb:00a2
ExecStartPre=/usr/bin/sleep 1
ExecStart=/usr/bin/python3 -B $DIR/driver/dbus_service/dbus-service
Restart=always
RestartSec=3
TimeoutStopSec=10
RuntimeDirectory=python-validity
RuntimeDirectoryPreserve=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
NoNewPrivileges=yes

[Install]
WantedBy=multi-user.target
EOF

  # The sensor forgets its session in sleep: stop before, start again after.
  cat > "$SLEEP" <<'EOF'
#!/bin/sh
case $1 in
  pre)  systemctl stop python3-validity.service ;;
  post) systemctl --no-block start python3-validity.service ;;
esac
exit 0
EOF
  chmod 755 "$SLEEP"

  systemctl daemon-reload
  systemctl reload dbus.service
  systemctl restart fprintd.service || die "daemon did not start: journalctl -u fprintd"
  systemctl reset-failed python3-validity.service 2>/dev/null
  systemctl enable python3-validity.service
  systemctl restart python3-validity.service

  echo "Waiting for the reader (up to a minute)..."
  i=0
  while [ $i -lt 20 ]; do
    if timeout 10 fprintd-list "${SUDO_USER:-root}" 2>/dev/null | grep -q '^found [1-9]'; then
      echo "Reader is up. Next:"
      echo "  sudo fprintd-enroll -f right-index-finger ${SUDO_USER:-YOU}"
      echo "  fprintd-verify"
      return 0
    fi
    i=$((i + 1))
    sleep 3
  done
  journalctl -u python3-validity -u fprintd -n 40 --no-pager
  die "installed, but the reader did not come up (log above)"
}

on_all() {
  [ -d "$DIR" ] || die "not installed yet: run install first"
  pam-auth-update --enable fprintd || die "could not turn it on"
  grep -q pam_fprintd /etc/pam.d/common-auth || die "still off: common-auth was edited by hand?"
  echo "On: a finger works for sudo and login, and so does your password."
}

off_all() {
  pam-auth-update --disable fprintd || die "could not turn it off"
  ! grep -q pam_fprintd /etc/pam.d/common-auth || die "still on: common-auth was edited by hand?"
  echo "Off: password only. Your enrolled fingers are kept."
}

uninstall_all() {
  off_all    # exits here if login would still use the reader
  systemctl disable --now python3-validity.service
  systemctl stop fprintd.service
  rm -rf "$DIR"
  rm -f "$UNITS/fprintd.service" "$UNITS/python3-validity.service" "$POLICY" "$SLEEP"
  systemctl daemon-reload
  systemctl reload dbus.service
  echo "Removed. Enrolled fingers stay on the sensor; the apt packages stay too."
}

case $1 in
  install|on|off|uninstall) ;;
  *) sed -n '4,7p' "$0" | sed 's/^# *//' >&2; exit 2 ;;
esac
[ "$(id -u)" = 0 ] || die "run it with sudo"
"$1_all"
