"""Interactive console for the VCPDFR overlay. Does not launch the game."""
from pathlib import Path
from install import run


def main():
    english = input("1. Русский    2. English > ").strip() == "2"

    def t(ru, en):
        return en if english else ru

    print(t("Закройте игру. Укажите папку, содержащую scripts, без самой scripts.",
            "Close the game. Select the directory containing scripts, not scripts itself."))
    path = input(t("Путь > ", "Path > ")).strip().strip('"')
    if not path:
        return
    root = Path(path)
    print(t("Для смены языка сначала восстановите исходные файлы.",
            "Restore the original files before changing language."))
    print(t("1. Русский патч   2. Английский интерфейс   3. Восстановление",
            "1. Russian patch   2. English UI   3. Restore"))
    mode = {"1": "ru", "2": "en", "3": "restore"}.get(input("> ").strip())
    if not mode:
        return
    print(t("Проверка файлов", "File check"), run(root, mode, check=True))
    if input(t("Введите + для применения, Enter для выхода > ",
               "Enter + to apply or press Enter to exit > ")).strip() == "+":
        print(run(root, mode))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as error:
        print("Ошибка / Error:", error)
    input("Enter — выход / exit ")
