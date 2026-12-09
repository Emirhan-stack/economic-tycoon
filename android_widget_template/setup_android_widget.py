import pathlib
import shutil


def main() -> None:
    root = pathlib.Path(__file__).resolve().parent.parent
    tpl = root / "android_widget_template"
    android_app = root / "android" / "app" / "src" / "main"

    if not android_app.exists():
        raise SystemExit("android/app/src/main bulunamadı; önce flutter create çalıştırılmalı.")

    kotlin_dir = android_app / "kotlin" / "com" / "economic" / "tycoon"
    kotlin_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy2(tpl / "TycoonHomeWidgetProvider.kt", kotlin_dir / "TycoonHomeWidgetProvider.kt")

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
            '            android:name=".TycoonHomeWidgetProvider"\n'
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
