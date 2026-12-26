"""Install or remove the current user's optional Codex pairing helper."""
import os
import plistlib
import shutil
import subprocess
import sys
from pathlib import Path

if sys.platform != 'darwin' or os.getuid() == 0:
    sys.exit('Run as your regular macOS user.')
os.umask(0o077)
label = 'io.github.life-in-bloom.pair'
domain = f'gui/{os.getuid()}'
home = Path.home()
root = home / 'Library/Application Support/Life in Bloom/Pairing'
plist = home / 'Library/LaunchAgents' / (label + '.plist')
bundle = root / 'BloomPair.app/Contents'
binary = bundle / 'MacOS/BloomPair'
src = Path(__file__).resolve().parent
run = subprocess.run

def stop():
    if plist.exists():
        run(['launchctl', 'bootout', domain, str(plist)], check=False)

if sys.argv[1:] == ['remove']:
    stop()
    for path in (plist, root / 'smart.mjs', binary, bundle / 'Info.plist'):
        path.unlink(missing_ok=True)
    sys.exit()
if len(sys.argv) != 1:
    sys.exit('background-mac.py [remove]')
node = shutil.which('node')
codex = shutil.which('codex') or '/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex'
if not node or not os.access(codex,os.X_OK):
    sys.exit('Install Node.js 22+ and Codex CLI first.')
root.mkdir(parents=True, exist_ok=True)
plist.parent.mkdir(parents=True,exist_ok=True)
path = ':'.join([str(Path(node).parent),str(Path(codex).parent),'/usr/bin:/bin:/usr/sbin:/sbin'])
run([node,'--check',src/'smart.mjs'],check=True)
binary.parent.mkdir(parents=True, exist_ok=True)
run(['swiftc',src/'Pair.swift','-o',root/'BloomPair.new'],check=True)
shutil.copyfile(src/'smart.mjs',root/'smart.mjs.new')
stop()
(root/'BloomPair.new').replace(binary)
(root/'smart.mjs.new').replace(root/'smart.mjs')
(bundle/'Info.plist').write_bytes(plistlib.dumps(dict(
    CFBundleIdentifier=label+'.dialog',CFBundleExecutable='BloomPair',
    CFBundleName='BloomPair',CFBundlePackageType='APPL',CFBundleVersion='1')))
run(['codesign','--force','--sign','-',bundle.parent],check=True)
config = dict(Label=label,ProgramArguments=[node,str(root/'smart.mjs'),'--background'],
              EnvironmentVariables=dict(PATH=path,HOME=str(home)),WorkingDirectory=str(root),
              RunAtLoad=True,KeepAlive=dict(SuccessfulExit=False),ThrottleInterval=30,
              LimitLoadToSessionType='Aqua')
plist.write_bytes(plistlib.dumps(config))
run(['launchctl','bootstrap',domain,plist],check=True)
