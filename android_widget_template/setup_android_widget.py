import pathlib
import re
import shutil


def detect_app_package(android_app: pathlib.Path) -> tuple[str, pathlib.Path]:
    kotlin_root = android_app / "kotlin"
    for main_kt in kotlin_root.rglob("MainActivity.kt"):
        text = main_kt.read_text(encoding="utf-8")
        m = re.search(r"^\s*package\s+([A-Za-z0-9_.]+)", text, re.MULTILINE)
        if m:
            return m.group(1), main_kt.parent

    # Fallback: read namespace from build.gradle.kts or build.gradle
    app_dir = android_app.parent.parent.parent
    for gradle_name in ("build.gradle.kts", "build.gradle"):
        gradle_path = app_dir / gradle_name
        if gradle_path.exists():
            text = gradle_path.read_text(encoding="utf-8")
            m = re.search(r'namespace\s*=?\s*["\']([A-Za-z0-9_.]+)["\']', text)
            if m:
                pkg = m.group(1)
                target_dir = kotlin_root.joinpath(*pkg.split("."))
                return pkg, target_dir

    pkg = "com.economic.tycoon.economic_tycoon"
    return pkg, kotlin_root.joinpath(*pkg.split("."))


def main() -> None:
    root = pathlib.Path(__file__).resolve().parent.parent
    tpl = root / "android_widget_template"
    android_app = root / "android" / "app" / "src" / "main"

    if not android_app.exists():
        raise SystemExit("android/app/src/main bulunamadı; önce flutter create çalıştırılmalı.")

    app_pkg, target_kotlin_dir = detect_app_package(android_app)
    target_kotlin_dir.mkdir(parents=True, exist_ok=True)

    kt_src = (tpl / "TycoonHomeWidgetProvider.kt").read_text(encoding="utf-8")
    kt_src = re.sub(
        r"^\s*package\s+[A-Za-z0-9_.]+",
        f"package {app_pkg}",
        kt_src,
        count=1,
        flags=re.MULTILINE,
    )
    (target_kotlin_dir / "TycoonHomeWidgetProvider.kt").write_text(
        kt_src, encoding="utf-8"
    )

    res_src = tpl / "res"
    res_dst = android_app / "res"
    for item in res_src.rglob("*"):
        if item.is_file():
            rel = item.relative_to(res_src)
            target = res_dst / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(item, target)

    manifest_path = android_app / "AndroidManifest.xml"
    manifest = manifest_path.read_text(encoding="utf-8")
    if "TycoonHomeWidgetProvider" not in manifest:
        receiver_xml = (
            '        <receiver\n'
            f'            android:name="{app_pkg}.TycoonHomeWidgetProvider"\n'
            '            android:exported="true"\n'
            '            android:label="Economic Tycoon">\n'
            '            <intent-filter>\n'
            '                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />\n'
            '            </intent-filter>\n'
            '            <meta-data\n'
            '                android:name="android.appwidget.provider"\n'
            '                android:resource="@xml/tycoon_home_widget_info" />\n'
            '        </receiver>\n'
        )
        manifest = manifest.replace("</application>", f"{receiver_xml}    </application>")
        manifest_path.write_text(manifest, encoding="utf-8")


if __name__ == "__main__":
    main()
