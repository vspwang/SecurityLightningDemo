"""Load the attacker page at each demo stage, click "Explore Menu", and print where the browser ends up.

Run inside the VM. Needs selenium, the snap Firefox and geckodriver.
The frame-busting intervention is turned off so that stage 3 behaves as the lab intends.
"""
import subprocess, time, os
from selenium import webdriver
from selenium.webdriver.firefox.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.common.action_chains import ActionChains
opt = webdriver.FirefoxOptions(); opt.add_argument("--headless"); opt.set_preference("dom.security.framebusting_intervention.enabled", False)
opt.binary_location = "/snap/firefox/current/usr/lib/firefox/firefox"
d = webdriver.Firefox(options=opt, service=Service("/snap/bin/geckodriver"))
d.set_window_size(1400, 900)
for st in ["2", "3", "4", "5x", "5c"]:
    subprocess.run([os.path.expanduser("~/clickjacking/demo/stage.sh"), st], capture_output=True)
    d.delete_all_cookies(); d.get("about:blank")
    d.get("http://www.cjlab-attacker.com/"); time.sleep(3)
    before = d.current_url
    # click where the victim's "Explore Menu" appears on screen
    body = d.find_element(By.TAG_NAME, "body")
    ActionChains(d).move_to_element_with_offset(body, 227 - body.rect["width"]/2, 418 - body.rect["height"]/2).click().perform()
    time.sleep(2)
    print(f"stage {st:3}: after load -> {before:35} after click -> {d.current_url}  [{d.title}]")
d.quit()
subprocess.run([os.path.expanduser("~/clickjacking/demo/stage.sh"), "2"], capture_output=True)
