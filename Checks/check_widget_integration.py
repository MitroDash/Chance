"""Run against a built Zhrebi.app to verify both registration and widget hit area."""
import json
import sys
from pathlib import Path

app = Path(sys.argv[1])
extension = app / "PlugIns/ZhrebiWidgets.appex"
for bundle in (app, extension):
    path = bundle / "Metadata.appintents/extract.actionsdata"
    assert path.is_file(), f"{bundle.name} did not register App Intents"
    intent = json.loads(path.read_text())["actions"]["WidgetRollIntent"]
    assert intent["identifier"] == "WidgetRollIntent"
source = Path("Widgets/RollWidgets.swift").read_text()
assert "Button(intent: WidgetRollIntent(mode: mode))" in source
assert ".contentMarginsDisabled()" in source
assert ".widgetURL(" not in source
assert 'Image(systemName: "arrow.clockwise")' not in source
assert '?? "Бросить"' not in source
assert '.overlay {' in source
assert '.fill(Color.white.opacity(0.035))' in source
hit = source.split('Button(intent: WidgetRollIntent(mode: mode)) {', 1)[1].split('.buttonStyle', 1)[0]
assert 'artwork' not in hit
assert '.accessibilityHidden' not in hit
assert '.contentShape(Rectangle())' in source
assert (extension / "Assets.car").is_file()
print("Widget intent registered in both targets, artwork bundled, full interaction area enabled.")
