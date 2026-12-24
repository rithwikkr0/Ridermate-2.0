from pathlib import Path
from reportlab.pdfgen import canvas
from pypdf import PdfReader
import textwrap,re,hashlib,zipfile
r=Path(__file__).parent
a=r.parent/'06_App_Audit'
def log(name):
 p=r/(name+'.log')
 return p.read_text(errors='replace') if p.exists() else ''
suite=log('tests')
count=re.findall(r'\d+:\d+ (\+\d+(?: ~\d+)?(?: -\d+)?):',suite)
result='Finished' if 'All tests passed!' in suite or 'Some tests failed' in suite else 'Incomplete'
progress=count[-1] if count else 'no count'
analysis=log('static')
lint=re.findall(r'\d+ issues? found|No issues found',analysis)
build=log('jdk21')
apk=r/'RiderMate_2.0_Patched_Candidate.apk'
sha=hashlib.sha256(apk.read_bytes()).hexdigest()
with zipfile.ZipFile(apk) as z: assert 'AndroidManifest.xml' in z.namelist() and z.testzip() is None
notes=[
('Scope and environment','21 December 2026 | Flutter 3.41.7, Android SDK 37, Windows 11. Android licenses incomplete and Windows Visual Studio absent. No physical Android device attached. No calls, messages or live deployment tests.'),
('API tests  /  PASS','11 tests passed with one warning per checkout (api-current.log and api-release.log). Temporary SQLite databases isolated the API checks. The SOS endpoint now acknowledges storage only. No Azure production validation.'),
('Flutter release checkout  /  '+result,'Dependency resolution passed offline after restoring missing files in three locked packages. Flutter test count: '+progress+' (tests.log). Privacy regression: '+('passed on retry after a locked SQLite DLL' if 'All tests passed!' in log('privacy-retry') else 'no standalone pass recorded')+'. Analyzer: '+(lint[-1] if lint else 'no conclusive release result')+'.'),
('Build and distribution','Java 25 build failed. Java 21 produced RiderMate_2.0_Patched_Candidate.apk in 751.9 seconds. ZIP CRC and v2 signature checks passed. The shorter Candidate filename is the archived 15 December APK. Do not distribute either binary.'),
('Emulator smoke / PARTIAL','Offline install and cold launch reached onboarding. Android System UI ANR obscured all captures. Restart timed out and rotation did not render a changed layout. These checks remain open.'),
('Required device checks','Use an isolated emulator with fake contacts and intercept outgoing intents. Deny location, remove connectivity and disconnect BLE. Cancel during GPS lookup, rotate, suspend, restart and check SQLite ownership. Measure battery drain and screen-reader usability.'),
('Release decision  /  HOLD','No physical workflow certified. Require authenticated cloud access, validated migrations, signing identity review and controlled device tests before pilot use. Patched APK SHA-256 below.')]
pdf=r/'RiderMate_Test_Report.pdf'
c=canvas.Canvas(str(pdf),pagesize=(595,842))
c.setFillColorRGB(.08,.12,.16);c.rect(0,727,595,115,fill=1,stroke=0)
c.setFillColorRGB(1,.49,.15);c.setFont('Helvetica-Bold',12);c.drawString(40,799,'RIDERMATE 2.0    /    ENGINEERING    /    0c4b5138 + LOCAL PATCH')
c.setFillColorRGB(1,1,1);c.setFont('Helvetica-Bold',26);c.drawString(40,751,'Android readiness report')
y=696
for h,b in notes:
 c.setFillColorRGB(.67,.24,.04);c.setFont('Helvetica-Bold',13);c.drawString(40,y,h);y-=19
 c.setFillColorRGB(.09,.14,.2);c.setFont('Helvetica',10.5)
 for line in textwrap.wrap(b,95):
  assert c.stringWidth(line,'Helvetica',10.5)<520
  c.drawString(40,y,line);y-=14
 y-=19
assert y>34
c.setFont('Courier',10);c.drawString(40,y,sha);c.save()
assert sha in PdfReader(pdf).pages[0].extract_text()
print(notes[2:4])
(a/'RiderMate_Release_Notes.md').write_text('''# RiderMate | Internal candidate only

Release base 0c4b5138 in codex/au-tbi-safety. SOS requests an external draft or dialer. The user completes the action. A snapshot is not a live feed. Motion events are not confirmed crashes.

Local patch removes the default unauthenticated SOS Firebase target. Scheduled and resolved events must no longer leave through this transport unless explicitly configured. Other cloud channels require separate review. Test in flutter/test/sos_privacy_test.dart uses MockClient.

Earlier checkout 04019749 on codex/au-tbi-dec24 has separate changes. Demo initialization now requires RIDERMATE_DEMO_SEED. Existing demo rows are retained. SMS, WhatsApp and direct call timeline entries reflect the service result. This older branch may still initiate a direct call. Do not use it for a demonstration.

'''+ '\n\n'.join('## '+h+'\n\n'+b for h,b in notes)+'\n\n'+sha,encoding='utf8')

