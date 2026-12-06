# Clickjacking: Attack and Mitigation

A 15-minute security presentation with a live demo, built on the
[SEED Labs Clickjacking Lab](https://seedsecuritylabs.org/Labs_20.04/Web/Web_Clickjacking_Cupcakes/).
The demo shows the attack, a JavaScript frame-busting defense, an attacker
bypass using `sandbox`, and the server-side fix with `X-Frame-Options` and
`Content-Security-Policy: frame-ancestors`.

## Layout

```
demo/
  stage.sh        switch the lab between demo stages
  parts/          attacker/defender files for each stage
  check.py        automated load-and-click test of every stage
  DEMO.md         run sheet: checklist, timing, troubleshooting, Q&A
slides/           slide source (deck.json, deck.css, one HTML file per slide)
docs/             SEED lab handout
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
3. Copy this repo’s `demo/` folder to `~/clickjacking/demo`, then disable caching
   on the attacker site and start the containers:
   ```bash
   cp ~/clickjacking/demo/parts/apache_attacker.conf ~/clickjacking/Labsetup-arm/image_attacker/
   cd ~/clickjacking/Labsetup-arm && docker compose up -d --build
   ```
   `stage.sh` expects the lab at `~/clickjacking/Labsetup-arm`. If you use the x86 `Labsetup.zip`, change `LAB` at the top of `stage.sh`.
4. In Firefox, open `about:config` and set
   `dom.security.framebusting_intervention.enabled` to `false`. Otherwise
   Firefox blocks the frame-busting redirect itself and stage 3 shows nothing.

## Usage

```bash
~/clickjacking/demo/stage.sh 2   # stages: 0 1 2 2r 3 4 5x 5c 5
```

Then reload `http://www.cjlab-attacker.com` with Ctrl+Shift+R. See
[demo/DEMO.md](demo/DEMO.md) for what each stage shows and the presentation flow.

To test all stages automatically (requires `selenium`, `geckodriver` and the snap Firefox):

```bash
python3 -m venv ~/clickjacking/.venv && ~/clickjacking/.venv/bin/pip install selenium
~/clickjacking/.venv/bin/python demo/check.py
```

## Credits

Lab design and original lab files: SEED Labs, “Clickjacking Lab” © 2021 Collin
Howland, Faith Letzkus, Julio Trujillo and Steve Cole, Washington University in
St. Louis, licensed under CC BY-NC-SA 4.0. The files in `demo/parts/` are
modified versions of those lab files and are covered by the same license.
