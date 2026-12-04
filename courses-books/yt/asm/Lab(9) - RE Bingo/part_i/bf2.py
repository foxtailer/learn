import itertools
import zipfile

ZIP_PATH = 'lockbox.zip'
base_letters = ['i', 'e', 'w', 's', 'f']
suffixes = ['', 'x', '', 'xo', 'x', '', 'o', 'o']

def crack_lockbox():
    with zipfile.ZipFile(ZIP_PATH, 'r') as zf:
        target_file = zf.namelist()[0]
        total = len(base_letters) ** len(suffixes)
        print(f'Всего комбинаций: {total:,}')

        for attempt, combo in enumerate(itertools.product(base_letters, repeat=len(suffixes)), 1):
            password = '_'.join(letter + suf for letter, suf in zip(combo, suffixes))
            pwd_bytes = password.encode('utf-8')
            
            try:
                # Читаем только первые 16 байт вместо 1.5 МБ!
                with zf.open(target_file, pwd=pwd_bytes) as f:
                    header = f.read(16)
                
                # Проверяем сигнатуру GIF и только затем сверяем полный CRC файла
                if header.startswith(b'GIF8'):
                    zf.read(target_file, pwd=pwd_bytes)
                    print(f'\n[+] УСПЕХ! Найден пароль: {password}')
                    zf.extractall(pwd=pwd_bytes)
                    print('[+] Архив успешно распакован (bounty.gif)!')
                    return
            except (RuntimeError, zipfile.BadZipFile, Exception):
                if attempt % 50_000 == 0:
                    print(f'Проверено: {attempt:,} / {total:,} (текущий: {password})')

        print('\n[-] Пароль не подошёл. Попробуй убрать "_" (заменить "_".join на "".join) или проверь суффиксы.')

if __name__ == '__main__':
    crack_lockbox()

#Nov 30, 2026, 09:49:53
