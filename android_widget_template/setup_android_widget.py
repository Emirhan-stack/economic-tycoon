import pathlib
import re
import shutil


PROGUARD_RULES = """# Economic Tycoon, home_widget & flutter_local_notifications R8/ProGuard rules
-dontwarn com.google.android.play.core.**
-keep class es.antonborri.home_widget.** { *; }
-dontwarn es.antonborri.home_widget.**
-keep class com.dexterous.** { *; }
-dontwarn com.dexterous.**
-keep class androidx.work.** { *; }
-dontwarn androidx.work.**
-keep class com.economic.tycoon.** { *; }
"""


def detect_app_package(android_app: pathlib.Path) -> tuple[str, pathlib.Path]:
    kotlin_root = android_app / "kotlin"
    for main_kt in kotlin_root.rglob("MainActivity.kt"):
        text = main_kt.read_text(encoding="utf-8")
        m = re.search(r"^\s*package\s+([A-Za-z0-9_.]+)", text, re.MULTILINE)
        if m:
            return m.group(1), main_kt.parent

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


def configure_proguard(android_app_dir: pathlib.Path) -> None:
    proguard_file = android_app_dir / "proguard-rules.pro"
    proguard_file.write_text(PROGUARD_RULES, encoding="utf-8")

    kts = android_app_dir / "build.gradle.kts"
    if kts.exists():
        text = kts.read_text(encoding="utf-8")
        if "proguard-rules.pro" not in text:
            text = re.sub(
                r"(buildTypes\s*\{\s*release\s*\{)",
                r'\1\n            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")',
                text,
                count=1,
            )
        if "isCoreLibraryDesugaringEnabled" not in text:
            text = re.sub(
                r"(compileOptions\s*\{)",
                r"\1\n        isCoreLibraryDesugaringEnabled = true",
                text,
                count=1,
            )
        if "multiDexEnabled" not in text:
            text = re.sub(
                r"(defaultConfig\s*\{)",
                r"\1\n        multiDexEnabled = true",
                text,
                count=1,
            )
        if "desugar_jdk_libs" not in text:
            if re.search(r"\bdependencies\s*\{", text):
                text = re.sub(
                    r"(dependencies\s*\{)",
                    r'\1\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")',
                    text,
                    count=1,
                )
            else:
                text = (
                    text.rstrip()
                    + '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
                )
        kts.write_text(text, encoding="utf-8")
        return

    groovy = android_app_dir / "build.gradle"
    if groovy.exists():
        text = groovy.read_text(encoding="utf-8")
        if "proguard-rules.pro" not in text:
            text = re.sub(
                r"(buildTypes\s*\{\s*release\s*\{)",
                r"\1\n            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'",
                text,
                count=1,
            )
        if "coreLibraryDesugaringEnabled" not in text:
            text = re.sub(
                r"(compileOptions\s*\{)",
                r"\1\n        coreLibraryDesugaringEnabled true",
                text,
                count=1,
            )
        if "multiDexEnabled" not in text:
            text = re.sub(
                r"(defaultConfig\s*\{)",
                r"\1\n        multiDexEnabled true",
                text,
                count=1,
            )
        if "desugar_jdk_libs" not in text:
            if re.search(r"\bdependencies\s*\{", text):
                text = re.sub(
                    r"(dependencies\s*\{)",
                    r"\1\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'",
                    text,
                    count=1,
                )
            else:
                text = (
                    text.rstrip()
                    + "\n\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n"
                )
        groovy.write_text(text, encoding="utf-8")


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
    manifest_changed = False

    if "android:appCategory=" not in manifest:
        updated_manifest, count = re.subn(
            r"<application\b",
            '<application\n        android:appCategory="game"',
            manifest,
            count=1,
        )
        if count > 0:
            manifest = updated_manifest
            manifest_changed = True

    required_permissions = [
        "android.permission.POST_NOTIFICATIONS",
        "android.permission.RECEIVE_BOOT_COMPLETED",
        "android.permission.VIBRATE",
    ]
    missing_perms = [
        f'    <uses-permission android:name="{perm}" />'
        for perm in required_permissions
        if perm not in manifest
    ]
    if missing_perms:
        perm_block = "\n".join(missing_perms) + "\n    <application"
        manifest = manifest.replace("<application", perm_block, 1)
        manifest_changed = True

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
        manifest_changed = True

    if manifest_changed:
        manifest_path.write_text(manifest, encoding="utf-8")

    configure_proguard(root / "android" / "app")


if __name__ == "__main__":
    main()
