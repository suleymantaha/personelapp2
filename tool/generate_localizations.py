"""Generate translations with Flutter and use the Flutter 3.50 UI delegates."""

from pathlib import Path
import shutil
import subprocess
import tempfile


root = Path(__file__).resolve().parents[1]
locale_dir = Path("lib/l10n")
flutter = shutil.which("flutter")
if not flutter:
    raise SystemExit("Flutter SDK missing from PATH")

# Flutter 3.50.1 gen-l10n still emits the pre-migration delegate import.
# Generate in isolation so a build cannot overwrite the migrated imports.
with tempfile.TemporaryDirectory() as temporary:
    project = Path(temporary)
    (project / "pubspec.yaml").write_text(
        "name: translations\nflutter:\n  generate: true\n", encoding="utf-8"
    )
    shutil.copyfile(root / "tool" / "l10n.yaml", project / "l10n.yaml")
    (project / locale_dir).mkdir(parents=True)
    for arb in (root / locale_dir).glob("*.arb"):
        shutil.copyfile(arb, project / locale_dir / arb.name)
    subprocess.run([flutter, "gen-l10n"], cwd=project, check=True)

    output = locale_dir / "generated"
    base = project / output / "app_localizations.dart"
    legacy = "import 'package:flutter_localizations/flutter_localizations.dart';"
    source = base.read_text(encoding="utf-8")
    if source.count(legacy) != 1:
        raise SystemExit("Flutter changed its localization template. Review the delegate imports.")
    base.write_text(source.replace(legacy, "\n".join([
        "import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;",
        "import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;",
        "import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;",
    ])), encoding="utf-8")
    for generated in (project / output).glob("*.dart"):
        shutil.copyfile(generated, root / output / generated.name)
