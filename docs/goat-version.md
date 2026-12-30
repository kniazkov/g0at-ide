# Как Goat IDE может получить версию интерпретатора

Исследование [задачи #5](https://github.com/kniazkov/g0at-ide/issues/5) от 29 декабря 2026 года.
Связано с [выбором интерпретатора](main-window.md#runtime) и сценариями
[П03, П04 и П22](main-window.md#acceptance).

**Вывод.** У проверенной ревизии [4b0d68b](https://github.com/kniazkov/g0at/tree/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f)
нет штатного запроса версии самого `goat` без запуска программы. Команда
`goat --version` завершается с кодом 1. Стандартный вывод пуст. Включать
обязательную проверку при открытии окна пока нельзя. Требуемое изменение
зафиксировано в [Goat #1403](https://github.com/kniazkov/g0at/issues/1403).

## Что и где проверено

На Linux x86-64 (Debian 13, CMake 3.31.6) проверены четыре комплекта одной
ревизии. Для каждого запускались именно файлы из указанного каталога.

| Источник | Конфигурация | Компилятор |
| --- | --- | --- |
| Локальная сборка | Debug | GCC 14.2.0 |
| Установка через `cmake --install` в каталог с пробелом | Release | GCC 14.2.0 |
| [Пакет из CI Goat](https://github.com/kniazkov/g0at/actions/runs/52502622858/artifacts/18138437425) | Release | GCC 13.3.0 |
| [Пакет из CI Goat](https://github.com/kniazkov/g0at/actions/runs/52502622858/artifacts/18141670754) | Release | Clang 18.1.3 |

Коды завершения и байты обоих стримов совпали во всех четырёх прогонах.
В таблице `∅` означает ноль байт, `LF` означает один перевод строки.
В диагностике неизвестного ключа завершающего перевода строки нет.
Язык выбран переменной `GOAT_LANGUAGE=en`, кроме последней строки.

| Файлы отчёта | Команда | Код | stdout | stderr |
| --- | --- | --- | --- | --- |
| `version.*` | `goat --version` | 1 | ∅ | `Unknown option: '--version'` |
| `lower.*` | `goat -v` | 1 | ∅ | `Unknown option: '-v'` |
| `upper.*` | `goat -V` | 1 | ∅ | `Unknown option: '-V'` |
| `help.*` | `goat --help` | 1 | [Справка](#help-output), 1828 байт | ∅ |
| `inspect.*` | `goat-inspect --version` | 0 | `goat-inspect 1 (module format v1)` + LF | ∅ |
| `merge.*` | `goat-merge --version` | 0 | `goat-merge 1 (module format v1)` + LF | ∅ |
| `russian.*` | `goat --version` при `ru` | 1 | ∅ | `Неизвестный параметр командной строки: '--version'` |

[Отдельная проверка в GitHub Actions](../.github/workflows/goat-baseline.yml)
собирает три программы из той же ревизии на Linux x86-64 и Windows UCRT64.
Для каждой ОС сохраняются файлы отчёта. Проверка запускается вручную или
в PR при изменении сценария воспроизведения, сбора данных или самого workflow.
Результаты конкретного прогона см. в его артефактах. На macOS для этой
задачи проверяется стенд с тестовым процессом. Настоящий Goat на macOS
в это исследование не входит.

## Почему другие номера не подходят

| Источник | Что он сообщает |
| --- | --- |
| [Разбор CLI](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/cli/options.c#L81-L95) и [отказ](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/cli/options.c#L287-L288) | Для `--version` нет обработчика. Неизвестный параметр даёт локализованную ошибку. [main](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/main.c#L33-L38) завершает работу до исполнения программы |
| [Справка](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/cli/options.c#L371-L374) | Текст использования. Парсер тоже возвращает `NULL`, что объясняет код 1 |
| [goat-inspect](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/cli/inspect.c#L528-L546) и [goat-merge](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/merge.c#L524-L531) | Собственные строки вспомогательных утилит и версия формата модулей. Наличие соседнего файла ничего не доказывает о выбранном `goat` |
| [ABI модуля](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/include/goat/module_abi.h#L26) и [нативный ABI](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/include/goat/native_abi.h#L27) | Числа совместимости интерфейсов. Оба равны 2 на этой ревизии |
| [Описание модуля](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/docs/book/ru/30-modules.md) | Поле `version` принадлежит конкретному модулю. Его задаёт автор модуля |
| [Метаданные производителя](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/cli/module_program.c#L44-L54) | В `producers` записываются константа `0.0.0` и отдельный [идентификатор сборки](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/CMakeLists.txt#L87-L92). Эти сведения относятся к созданию архива |
| [Файлы поставки](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/scripts/package.cmake#L34-L49) | CPack задаёт `0.0.0`. В `build-info.txt` есть ревизия, платформа, конфигурация и версия компилятора C. После замены бинарника файл может остаться прежним |

<a name="help-output"></a>

Английская справка начинается с `Usage: goat [options] <input_file> [script arguments...]`.
В ней нет версии движка. [Текст на проверенной ревизии](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/resources/messages.c#L20-L48)
соответствует файлу `help.stdout`. Язык меняет [текст сообщения](https://github.com/kniazkov/g0at/blob/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f/src/resources/messages.c#L307-L325),
поэтому IDE не должна разбирать локализованную фразу как признак совместимости.

## Воспроизведение

Требуются CMake 3.16+ и заведомо доверенные бинарные файлы. Даже запрос
версии исполняет выбранный файл. Стенд не ищет программы в `PATH` и не читает
настройки проекта. Он запускает процесс напрямую в отдельном пустом каталоге
с пустым stdin, без исходников или модуля в аргументах. Он наследует окружение
терминала. Использовать нейтральное окружение без параметров проекта.

### Контрольная ревизия

Для готового комплекта достаточно последней команды. На Linux из корня репозитория
IDE воспроизвести полную сборку можно так.

```sh
git clone https://github.com/kniazkov/g0at.git build/goat-source
git -C build/goat-source checkout --detach 4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f
cmake -S build/goat-source -B build/goat -DCMAKE_BUILD_TYPE=Release
cmake --build build/goat --parallel 4 --target goat goat-inspect goat-merge
cmake "-DGOAT_BIN_DIR=$PWD/build/goat" -DREPORT_DIR=build/baseline -P test/version/baseline.cmake
```

Для Windows UCRT64 из PowerShell с настроенным [путём к инструментам](../README.md#windows-x64)
использовать тот же исходный код и генератор MinGW.

```powershell
cmake -S build/goat-source -B build/goat -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release
cmake --build build/goat --parallel 4 --target goat goat-inspect goat-merge
cmake "-DGOAT_BIN_DIR=$PWD/build/goat" -DREPORT_DIR=build/baseline -P test/version/baseline.cmake
```

[Контрольный сценарий](../test/version/baseline.cmake) проверяет все семь
запросов из таблицы. Его успех означает, что исходное ограничение удалось
воспроизвести. В `REPORT_DIR` для каждого запроса сохраняются `.stdout`,
`.stderr` и `.result`. Последний содержит код процесса или причину, по которой
CMake не получил обычный код завершения. Для разных сборок указывать разные
каталоги отчётов. Повторный запуск в тот же каталог обновит одноимённые файлы.

### Проверка следующей сборки

[Проверка кандидата](../test/version/probe.cmake) обращается только к одному
файлу по абсолютному пути. На контрольной ревизии она обязана завершиться
с ошибкой `nonzero_exit`. Код 1 из `version.result` принадлежит Goat.
Код завершения команды `cmake -P` сообщает, принял ли стенд ответ.

```sh
cmake "-DGOAT_EXECUTABLE=$PWD/build/goat/goat" -DREPORT_DIR=build/candidate -P test/version/probe.cmake
```

Для PowerShell к имени исполняемого файла добавить `.exe`.
Сценарий не вызывает вспомогательные утилиты и не запускает пробную программу.

## Предложение для Goat и условие разблокировки

Предлагается запрос `goat --version` с единственным аргументом. Согласовать
окончательный формат в [Goat #1403](https://github.com/kniazkov/g0at/issues/1403).
Пример для **искусственной тестовой версии** `1.2.3` приведён ниже.

```text
goat 1.2.3
```

- Успех требует кода 0, пустого stderr и одной строки stdout длиной до 128 байт
  включительно. Учитывается конец строки LF или CRLF. Префикс `goat`,
  один пробел и три десятичных компонента через точку. Каждый компонент
  содержит только цифры ASCII, без ведущих нулей за исключением самого нуля.
  Язык сообщений не влияет на результат.
- Отсутствие файла или аварийное завершение, ненулевой код, данные в stderr,
  пустой или неправильный ответ не дают версии. Сохранять причину и оба
  стрима. Запрещено подставлять номер по умолчанию или прошлый успешный ответ.
- Срок ожидания на стенде — пять секунд. При превышении CMake завершает
  запрос, `version.result` содержит причину тайм-аута. Запрос не повторяется
  самопроизвольно. Лимит 128 байт относится к принятому ответу. Сырые данные
  стенд пишет в файлы. Для рабочего окна в #17 нужны асинхронный опрос,
  ограничение объёма данных, отмена и отбрасывание устаревших ответов.
- Если пригодной копии нет, применяется [диалог выбора из ТЗ](main-window.md#runtime).
  До подтверждения доверия проектный файл нельзя запускать даже с `--version`.

[Тест CTest](../test/version/contract.cmake) использует [контролируемый процесс](../test/src/version_fixture.c).
После сборки IDE запустить из `build/` команду `ctest -R research.goat_version --output-on-failure`.
Проверяются синтетические ответы, оба вида перевода строк, чужие имена,
посторонние данные, неуспешный выход, отсутствие файла и зависание.

**Условие снятия внешней зависимости.** В [чек-листе #3](https://github.com/kniazkov/g0at-ide/issues/3)
указать ревизию Goat с согласованным интерфейсом. Для каждой поставляемой
платформы проверить реальный исполняемый файл из целевого комплекта в отдельной
папке с пустым вводом, при английских и русских сообщениях. Сопоставить результат
с версией, заданной при сборке, и приложить журналы с кодом и обоими стримами.
Для переносимой Windows-сборки повторить проверку после распаковки без внешнего
Goat в `PATH`. Только после этого можно принимать соответствующие части
[#17](https://github.com/kniazkov/g0at-ide/issues/17),
[#18](https://github.com/kniazkov/g0at-ide/issues/18) и
[#19](https://github.com/kniazkov/g0at-ide/issues/19).
Успех тестовой программы сам по себе этих условий не выполняет.
