# Clickjacking demo – run sheet

Slides: https://claude.ai/artifact/Ppes7H57kfyGBafdBQcRa6 (speaker notes on every slide)

## Before class (10 min)

1. Start the UTM VM "Linux", then in a VM terminal:
   ```bash
   cd ~/clickjacking/Labsetup-arm && docker compose up -d
   ~/clickjacking/demo/stage.sh 1
   ```
2. Firefox in the VM → `about:config` → set
   `dom.security.framebusting_intervention.enabled` = **false**
   (otherwise Firefox itself blocks the frame buster in stage 3; see slide 11).
3. Open two tabs: `http://www.cjlab.com` and `http://www.cjlab-attacker.com`.
4. Zoom so the whole Cupcakes page fits (Ctrl -). The overlay uses fixed px like the
   page, so zoom should scale both together. Check with `stage.sh 2r` at your zoom level.
5. Font size of the terminal up, so the class can read `stage.sh` output.
6. Fonts and Bootstrap come from Google/StackPath CDNs, so the VM needs internet.

## Timing (15 min)

| Min | Slides | Action |
|---|---|---|
| 0–3 | 1–6 | Intro, how it works, why browsers allow it |
| 3–8 | 7–10 | Switch to VM: `stage.sh 1`, `stage.sh 2` (click → hacked), `stage.sh 2r` (reveal) |
| 8–13 | 11–14 | `stage.sh 3` (bounce to cjlab.com), `stage.sh 4` (sandbox, hacked again), `stage.sh 5x`, `stage.sh 5c` (blank frame) |
| 13–15 | 15–17 | Conclusion, references, Q&A slide |

After **every** `stage.sh`, reload the attacker tab with **Ctrl+Shift+R**.
**After stage 3 the tab has been redirected to www.cjlab.com**: for stage 4 retype
`www.cjlab-attacker.com` in the address bar (refreshing would reload the real site).
`5x` / `5c` / `5` rebuild the defender container (~5 s); the script prints the headers it now sends.

## Stages

| Stage | What changes | Expected on www.cjlab-attacker.com |
|---|---|---|
| 0 | original lab files | lone blue button |
| 1 | iframe + CSS (Task 1) | Cupcakes page + visible blue button |
| 2 | invisible button over Explore Menu (Task 2) | looks identical; click → “You Have Been Hacked” |
| 2r | same, overlay in red | red dashed box on Explore Menu |
| 3 | defender frame buster (Task 3) | tab jumps to www.cjlab.com |
| 4 | attacker adds `sandbox` (Task 4) | disguise back; click → hacked |
| 5x | `X-Frame-Options: DENY` (Task 5) | blank frame |
| 5c | `CSP: frame-ancestors 'none'` (Task 5) | blank frame |
| 5 | both headers | blank frame |

Verified on 2026-12-06 with scripted Firefox 154 in the VM (load + click per stage).

## If something breaks

- Page doesn’t change → Ctrl+Shift+R, or open a private window (Ctrl+Shift+P).
- Site unreachable → `docker ps`; if the containers are missing, `cd ~/clickjacking/Labsetup-arm && docker compose up -d`.
- Stage 3 doesn’t redirect → the about:config pref is still true. Make it a talking point: “modern browsers already block this”.
- Anything else → use the backup screenshots on slide 10 and the headers slide.

## Likely questions

- **Why not just JavaScript?** The framing page can disable it with `sandbox`. Classic bypasses also exist (Rydstedt et al. 2010).
- **XFO vs CSP?** CSP `frame-ancestors` is the standard: it allows an origin allow-list and overrides XFO when both are sent. XFO is a fallback for old browsers.
- **Can CSP go in a `<meta>` tag?** Not `frame-ancestors`: it is ignored there and must be an HTTP header.
- **After the headers, why does the click still go to hacked.html?** The attacker’s button is the attacker’s own element. The headers only stop the victim’s page from being shown, so there is no disguise left to fool anyone.
- **Does SameSite stop it?** It helps: a framed cross-site page gets no `SameSite=Lax/Strict` cookies, so it loads logged out. It doesn’t help with actions that need no session.
- **Without iframes?** Yes. DoubleClickjacking (2024) swaps windows between the two clicks of a double-click, and cursorjacking fakes the mouse pointer.
- **Our lab variant vs. classic?** The lab hides the *attacker’s* button over a visible victim. The classic variant makes the *victim* frame `opacity:0` on top of bait, so the click performs a real action on the victim site, such as a purchase or a like.
