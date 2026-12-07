#!/bin/bash
# Switch the Clickjacking lab to one demo stage.  Run inside the VM:
#   ~/clickjacking/demo/stage.sh <stage>
# Stages:
#   0   original lab (attacker page = lone blue button)
#   1   Task 1: victim site in a full-page iframe, button still visible
#   2   Task 2: ATTACK - invisible button over "Explore Menu"
#   2r  Task 2 reveal: same attack, overlay shown in red (explain to audience)
#   3   Task 3: defender adds JS frame buster
#   4   Task 4: attacker adds sandbox -> frame buster is dead, attack works again
#   5x  Task 5: defender sends X-Frame-Options: DENY      (attacker keeps sandbox)
#   5c  Task 5: defender sends CSP frame-ancestors 'none' (attacker keeps sandbox)
#   5   Task 5: both headers
set -e
DEMO="$(cd "$(dirname "$0")" && pwd)"
P="$DEMO/parts"
LAB="$HOME/clickjacking/Labsetup-arm"

case "$1" in
  0)  A=orig;    C=orig;      D=orig;      F=orig; MSG="Original lab files" ;;
  1)  A=iframe;  C=visible;   D=orig;      F=orig; MSG="Task 1: iframe copy of the victim, malicious button visible" ;;
  2)  A=iframe;  C=invisible; D=orig;      F=orig; MSG="Task 2: clickjacking ATTACK (invisible button)" ;;
  2r) A=iframe;  C=reveal;    D=orig;      F=orig; MSG="Task 2 reveal: overlay shown in red" ;;
  3)  A=iframe;  C=invisible; D=framebust; F=orig; MSG="Task 3: defender frame buster ON (needs about:config dom.security.framebusting_intervention.enabled=false, else Firefox blocks the redirect itself)" ;;
  4)  A=sandbox; C=invisible; D=framebust; F=orig; MSG="Task 4: attacker sandbox bypasses frame buster" ;;
  5x) A=sandbox; C=invisible; D=framebust; F=xfo;  MSG="Task 5: X-Frame-Options: DENY" ;;
  5c) A=sandbox; C=invisible; D=framebust; F=csp;  MSG="Task 5: CSP frame-ancestors 'none'" ;;
  5)  A=sandbox; C=invisible; D=framebust; F=both; MSG="Task 5: XFO + CSP" ;;
  *)  sed -n 2,15p "$0"; exit 1 ;;
esac

cp "$P/attacker.$A.html" "$LAB/attacker/attacker.html"
cp "$P/attacker.$C.css"  "$LAB/attacker/attacker.css"
cp "$P/index.$D.html"    "$LAB/defender/index.html"
cp "$P/menu.html"        "$LAB/defender/menu.html"   # real destination of "Explore Menu"

# Landing page of the hijacked click: plays media/hacked.mp4 (not in git).
cp "$P/hacked.html"      "$LAB/attacker/hacked.html"
if [ -f "$DEMO/media/hacked.mp4" ] && ! cmp -s "$DEMO/media/hacked.mp4" "$LAB/attacker/hacked.mp4"; then
  cp "$DEMO/media/hacked.mp4" "$LAB/attacker/hacked.mp4"
fi

# The Apache conf is baked into the image: rebuild defender only when it changes.
if ! cmp -s "$P/apache_defender.$F.conf" "$LAB/image_defender/apache_defender.conf"; then
  cp "$P/apache_defender.$F.conf" "$LAB/image_defender/apache_defender.conf"
  echo "Rebuilding defender container (headers changed)..."
  (cd "$LAB" && docker compose up -d --build defender >/dev/null 2>&1)
  sleep 1
fi

echo
echo ">>> STAGE $1: $MSG"
echo ">>> Response headers from www.cjlab.com:"
wget -q -S -O /dev/null http://www.cjlab.com/ 2>&1 | grep -iE "x-frame-options|content-security-policy" || echo "    (no anti-framing headers)"
echo ">>> Reload the attacker page with Ctrl+Shift+R (or use a private window)."
