"""Verify both signed components share only the intended preference group."""
import plistlib
import subprocess
import sys
from pathlib import Path

app = Path(sys.argv[1])
groups = []
for bundle in (app, app / "PlugIns/ZhrebiWidgets.appex"):
    info = plistlib.loads((bundle / "Info.plist").read_bytes())
    group = info.get("ChanceSharedKeychainGroup")
    assert group and "$(" not in group, f"{bundle.name}: shared language group missing"
    ent = subprocess.check_output(["/usr/bin/codesign", "-d", "--entitlements", "-", str(bundle)],
                                  stderr=subprocess.DEVNULL)
    lines = ent.decode().splitlines()
    offset = next(i for i, line in enumerate(lines) if line.strip() == "[Key] keychain-access-groups")
    actual = []
    for line in lines[offset + 1:]:
        if line.strip().startswith("[Key]"):
            break
        if line.strip().startswith("[String] "):
            actual.append(line.strip().removeprefix("[String] "))
    assert actual == [group]
    groups.append(group)
assert groups[0] == groups[1]
assert "WidgetCenter.shared.reloadAllTimelines()" in Path("App/ZhrebiApp.swift").read_text()
assert "SharedLanguagePreference.read() ?? configuration.language" in Path("Widgets/RollWidgets.swift").read_text()
print("Matching signed access group, app refresh request and widget read path verified.")
