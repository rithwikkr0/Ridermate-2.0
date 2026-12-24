from pathlib import Path
from PIL import Image
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
page=root/'review/index.html'
for source,target in [('ride_tab','ride'),('emulator_memories_screen','journal')]:
    Image.open(root.parents[1]/'flutter'/(source+'.png')).save(page.parent/(target+'.png'))
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome')
    for width in [320,390,768,1440]:
        tab=b.new_page(viewport=dict(width=width,height=850))
        tab.goto(page.as_uri())
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth')
        assert tab.evaluate('[...document.images].every(i=>i.naturalWidth>0)')
        for link in tab.locator('a').all():
            link.click()
            assert tab.locator(link.get_attribute('href')).count()==1
        print(width,'passed')
    b.close()
