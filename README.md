# Clickjacking: Attack and Mitigation

A 15-minute security presentation with a live demo, built on the
[SEED Labs Clickjacking Lab](https://seedsecuritylabs.org/Labs_20.04/Web/Web_Clickjacking_Cupcakes/).
The demo shows the attack, a JavaScript frame-busting defense, an attacker
bypass using `sandbox`, and the server-side fix with `X-Frame-Options` and
`Content-Security-Policy: frame-ancestors`.

## Project Structure

```
demo/
  README.md          step-by-step demo guide
  stage.sh           switches the lab between demo stages
  check_stages.py    automated load-and-click test of every stage
  parts/             attacker and defender files used by each stage
    menu.html          real destination of the target site’s “Explore Menu” button
    hacked.html        landing page of the hijacked click (plays media/hacked.mp4)
    apache_*.conf      Apache configs (cache disabled; Task 5 headers)
  media/             hacked.mp4, the video played after the click (not tracked by git)
slides/
  deck.json          slide order, sections and fonts
  deck.css           shared slide styles
  pages/             one HTML file per slide, with speaker notes
docs/
  Web_Clickjacking_Cupcakes.pdf   SEED lab handout
```

## Setup

Tested on Ubuntu 26.04 (ARM64, UTM) with Docker 29 and Firefox 154.

1. Download and unzip the lab files (use `Labsetup.zip` on x86):
   ```bash
   mkdir -p ~/clickjacking && cd ~/clickjacking
   wget https://seedsecuritylabs.org/Labs_20.04/Files/Web_Clickjacking_Cupcakes/Labsetup-arm.zip
   unzip Labsetup-arm.zip
   ```
2. Install Docker and map the host names:
   ```bash
   sudo apt install -y docker.io docker-compose-v2
   sudo usermod -aG docker $USER   # log out and back in afterwards
   printf "10.9.0.5 www.cjlab.com\n10.9.0.105 www.cjlab-attacker.com\n" | sudo tee -a /etc/hosts
   ```
3. Copy this repository’s `demo/` folder to `~/clickjacking/demo`, then disable
   caching on the attacker site and start the containers:
   ```bash
   cp ~/clickjacking/demo/parts/apache_attacker.conf ~/clickjacking/Labsetup-arm/image_attacker/
   cd ~/clickjacking/Labsetup-arm && docker compose up -d --build
   ```
   `stage.sh` expects the lab at `~/clickjacking/Labsetup-arm`. If you use the
   x86 `Labsetup.zip`, change `LAB` at the top of `stage.sh`.
4. Put the video to play after the click at `~/clickjacking/demo/media/hacked.mp4`.
   Use H.264 or AV1. Firefox on Linux cannot play HEVC.
5. In Firefox, open `about:config` and set:
   - `dom.security.framebusting_intervention.enabled` to `false`. Otherwise
     Firefox blocks the frame-busting redirect itself, and stage 3 shows nothing.
   - `media.autoplay.default` to `0`, so the video plays with sound.

## Usage

```bash
~/clickjacking/demo/stage.sh 2   # stages: 0 1 2 2r 3 4 5x 5c 5
```

Then reload `http://www.cjlab-attacker.com` with Ctrl+Shift+R. See
[demo/README.md](demo/README.md) for the full presentation flow and what each
stage shows.

To test all stages automatically (requires `selenium`, `geckodriver` and the
snap Firefox):

```bash
python3 -m venv ~/clickjacking/.venv && ~/clickjacking/.venv/bin/pip install selenium
~/clickjacking/.venv/bin/python ~/clickjacking/demo/check_stages.py
```

## Credits

Lab design and original lab files: SEED Labs, “Clickjacking Lab” © 2021 Collin
Howland, Faith Letzkus, Julio Trujillo and Steve Cole, Washington University in
St. Louis, licensed under CC BY-NC-SA 4.0. The files in `demo/parts/` are
modified versions of those lab files and are covered by the same license.
