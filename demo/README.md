# Demo Guide

Every step follows the same pattern: **run `stage.sh <stage>` in the terminal → reload the page with Ctrl+Shift+R → interact**.
All commands run in a terminal inside the VM.

---

## 1. Before Class (10 minutes ahead)

1. **Start the VM**: start "Linux" in UTM and log in.
2. **Start the containers**: open a terminal and run
   ```bash
   cd ~/clickjacking/Labsetup-arm && docker compose up -d
   docker ps
   ```
   You should see two containers: `defender-10.9.0.5` and `attacker-10.9.0.105`.
   If you get `permission denied`, run `newgrp docker`, or log out and back in.
3. **Configure Firefox**: open `about:config`, accept the warning, and change two settings:
   | Setting | Value | Otherwise |
   |---|---|---|
   | `dom.security.framebusting_intervention.enabled` | `false` | Step 4 (frame busting) does not redirect |
   | `media.autoplay.default` | `0` | The video starts muted and needs a click for sound |
4. **Open two tabs**:
   - Tab A: `http://www.cjlab.com` (the real site)
   - Tab B: `http://www.cjlab-attacker.com` (the attacker’s site)
5. **Make Firefox full screen** and zoom out with Ctrl+- until the whole Cupcakes page fits.
6. **Check the alignment**: run `~/clickjacking/demo/stage.sh 2r`, reload tab B, and confirm the red box sits exactly over “Explore Menu”.
7. **Reset**: run `~/clickjacking/demo/stage.sh 1`.
8. **Enlarge the terminal font** and place the terminal next to Firefox so the audience can read the commands.
9. The VM needs internet access: the page fonts and Bootstrap load from CDNs.

---

## 2. Talk Timeline (15 minutes)

| Time | Slides | Content |
|---|---|---|
| 0–3 min | 1–6 | Introduction: definition, how it works, incidents, why browsers allow it |
| 3–8 min | 7–10 | **Live demo of the attack**: steps 1–3 below |
| 8–13 min | 11–14 | **Live demo of the defenses**: steps 4–7 below |
| 13–15 min | 15–17 | Conclusion, references, Q&A |

---

## 3. Live Demo: The Attack (switch to the VM at slide 9)

### Step 1: Copy the site
```bash
~/clickjacking/demo/stage.sh 1
```
- In tab A, click “Explore Menu” to show the normal behavior: it opens the bakery’s menu page. Click “Back to Home”.
- Reload tab B: the Cupcakes page, with a blue Malicious Button in the top-left corner.
- Switch between tabs A and B to show the two pages look the same.
- Say: *“With one iframe, the attacker’s site becomes a copy of the real one.”*

### Step 2: Launch the attack
```bash
~/clickjacking/demo/stage.sh 2
```
- Reload tab B: the blue button is gone, and the page looks exactly like the real site.
- Hover over “Explore Menu”: the cursor is a hand, as expected.
- **Click**: the page navigates away and the video starts playing.
- Say: *“I thought I was opening the menu, but I clicked the attacker’s button.”*

### Step 3: Reveal the hidden button
```bash
~/clickjacking/demo/stage.sh 2r
```
- Press the browser’s Back button to return to the attacker’s page, then reload.
- A red dashed box appears over “Explore Menu”.
- Say: *“This is the hidden button. In the real attack it is fully transparent.”*

Switch back to the slides for slide 10.

---

## 4. Live Demo: The Defenses (switch back to the VM at slide 11)

### Step 4: Defense 1, frame busting (slide 11)
```bash
~/clickjacking/demo/stage.sh 3
```
- Reload tab B: the whole tab jumps to `www.cjlab.com`. Point at the address bar.
- Say: *“The site detects it is framed and takes over the whole tab.”*

### Step 5: The attacker’s bypass (slide 12)
```bash
~/clickjacking/demo/stage.sh 4
```
- ⚠️ Tab B is now on the real site, so **don’t just reload**. Type `www.cjlab-attacker.com` in the address bar and press Enter.
- The disguise is back; clicking “Explore Menu” plays the video again.
- Say: *“One attribute, sandbox, stops the site’s JavaScript, so the defense never runs.”*

### Step 6: Defense 2, X-Frame-Options (slide 13)
```bash
~/clickjacking/demo/stage.sh 5x
```
- Wait about 5 seconds while the script rebuilds the container; it then prints `X-Frame-Options: DENY`.
- Go back to the attacker’s page and reload: the iframe shows **“Firefox Can’t Open This Page”**.
- Say: *“The browser refuses to show the framed page, before any page script runs, so sandbox doesn’t help.”*
- If asked: clicking where the button was still navigates, because that button belongs to the attacker’s own page. But the disguise is gone, so no one is fooled.

### Step 7: Defense 2, CSP (slide 13)
```bash
~/clickjacking/demo/stage.sh 5c
```
- Reload: same result as step 6, this time blocked by `Content-Security-Policy: frame-ancestors 'none'`.
- Say: *“CSP frame-ancestors is the modern standard. X-Frame-Options is the fallback.”*

Switch back to the slides and continue from slide 14 to the end.

---

## 5. Stage Reference

| Stage | Change | What www.cjlab-attacker.com shows |
|---|---|---|
| 0 | Original lab files | A lone blue button |
| 1 | Add the iframe (Task 1) | The Cupcakes page plus a visible blue button |
| 2 | Hide and align the button (Task 2) | Same as the real site; a click plays the video |
| 2r | Same as 2, button outlined in red | A red dashed box over “Explore Menu” |
| 3 | Target adds a frame buster (Task 3) | The tab jumps to www.cjlab.com |
| 4 | Attacker adds `sandbox` (Task 4) | The disguise is back; a click plays the video again |
| 5x | `X-Frame-Options: DENY` (Task 5) | The iframe shows “Can’t Open This Page” |
| 5c | `CSP: frame-ancestors 'none'` (Task 5) | Same as 5x |
| 5 | Both headers | Same as 5x |
