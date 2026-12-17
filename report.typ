// report.typ — презентация по докладу «Контейнеризация: Docker и Docker Compose»
// Компиляция: typst compile report.typ report.pdf
// Требуется пакет polylux: #import "@preview/polylux:0.4.0": *

#import "@preview/polylux:0.4.0": *

// ---------- Палитра и оформление ----------
#let navy = rgb(22, 40, 70)
#let accent = rgb(35, 105, 175)
#let soft = rgb(232, 240, 250, 230)
#let code-bg = rgb(24, 33, 48, 238)
#let code-stroke = rgb(90, 120, 160, 150)

#set text(lang: "ru", size: 18pt, font: ("DejaVu Sans", "Libertinus Serif"))
#set par(justify: true, leading: 0.62em)
#set page(paper: "presentation-16-9", margin: (x: 0.75cm, y: 0.65cm))

// Все инлайн-команды — в полупрозрачные «чипы»,
// блоки кода — в тёмные блоки с мягкой рамкой.
#show raw: it => {
  if it.block {
    block(
      width: 100%,
      fill: code-bg,
      stroke: code-stroke,
      radius: 6pt,
      inset: (x: 12pt, y: 9pt),
      above: 0.5em,
      below: 0.5em,
    )[
      #set text(font: "DejaVu Sans Mono", size: 11pt, fill: rgb(228, 238, 252))
      #it
    ]
  } else {
    box(
      fill: rgb(80, 120, 170, 60),
      stroke: rgb(90, 130, 180, 90),
      radius: 3pt,
      inset: (x: 4pt, y: 1pt),
      outset: (y: 1pt),
    )[
      #set text(size: 0.88em, fill: navy)
      #it
    ]
  }
}

// Обёртка для обычных слайдов: акцентная полоса, заголовок,
// прогресс-бар и номер слайда внизу.
#let deck-slide(title, body) = slide[
  #place(top + left, dx: -0.25cm, dy: -0.2cm)[
    #rect(width: 1.6cm, height: 3pt, fill: accent, radius: 2pt)
  ]
  #if title != none {
    text(size: 25pt, weight: "bold", fill: navy)[#title]
    v(0.3em)
  }
  #body
  #place(bottom + left, dx: -0.25cm, dy: 0.22cm)[
    #toolbox.progress-ratio(ratio => stack(
      dir: ltr,
      rect(width: ratio * 9cm, height: 2pt, fill: accent, radius: 1pt),
      rect(width: (1 - ratio) * 9cm, height: 2pt, fill: rgb(205, 212, 222), radius: 1pt),
    ))
  ]
  #place(bottom + right, dx: 0.25cm, dy: 0.1cm)[
    #text(size: 9pt, fill: rgb(110, 118, 130))[
      #toolbox.slide-number / #toolbox.last-slide-number
    ]
  ]
]

// ---------- Слайд 1. Титул ----------
#slide[
  #place(top + left, dx: -0.25cm, dy: -0.2cm)[
    #rect(width: 2.4cm, height: 4pt, fill: accent, radius: 2pt)
  ]
  #align(center + horizon)[
    #block(
      width: 100%,
      fill: soft,
      stroke: rgb(180, 200, 225, 150),
      radius: 8pt,
      inset: 20pt,
    )[
      #text(size: 34pt, weight: "bold", fill: navy)[Контейнеризация: Docker и Docker Compose]
      #v(0.6em)
      #text(size: 21pt, fill: accent)[Как упаковать тестовый проект, чтобы он одинаково запускался везде]
      #v(1.4em)
      #text(size: 14pt, fill: rgb(95, 105, 120))[
        Пример: UI-автотесты SauceDemo · Playwright + JUnit 5 + Allure
      ]
    ]
  ]
  #place(bottom + right, dx: 0.25cm, dy: 0.1cm)[
    #text(size: 9pt, fill: rgb(110, 118, 130))[
      #toolbox.slide-number / #toolbox.last-slide-number
    ]
  ]
]

// ---------- Слайд 2. Проблема ----------
#deck-slide[Проблема, которую решает контейнеризация][
  - «У меня работает» — разные версии JDK / Maven / браузера / ОС.
  - Нужны: JDK 25, Maven, Chromium, системные библиотеки Playwright (`libgtk`, `libflite` и др.).
  - В CI нужно воспроизвести то же окружение, что и локально.
  - Новый участник команды тратит время на настройку машины, а не на тесты.

  #v(0.5em)
  #block(fill: soft, radius: 5pt, inset: 10pt)[
    *Пример из проекта:* локально тесты запустились, но Playwright предупреждал об отсутствующих системных зависимостях; в WSL без Docker Desktop интеграции `docker` вообще недоступен.

    *Вывод:* нужен способ упаковать «код + окружение + команда запуска».
  ]
]

// ---------- Слайд 3. Что такое контейнер ----------
#deck-slide[Что такое контейнер][
  - *Контейнер* — изолированный процесс со своим окружением (файлы, зависимости, переменные), работающий на ядре хостовой ОС.
  - *Образ (image)* — шаблон / слепок «только для чтения».
  - Контейнеры легче виртуальных машин: не поднимают отдельную гостевую ОС, стартуют быстрее.

  #v(0.6em)
  #block(fill: soft, radius: 5pt, inset: 10pt)[
    *Аналогия:* образ = рецепт / заготовка, контейнер = приготовленное блюдо / запущенный процесс.
  ]
]

// ---------- Слайд 4. Как работает Docker ----------
#deck-slide[Как работает Docker][
  - *Docker Engine* — демон, который собирает образы и запускает контейнеры.
  - *Dockerfile* — инструкция сборки образа.
  - *Image layers* — образ состоит из слоёв; неизменённые слои берутся из кэша.
  - *Registry (Docker Hub)* — хранилище готовых образов.
  - *Volume* — папка, общая между хостом и контейнером.
  - *Network / ports* — порты контейнера пробрасываются на хост.

  #v(0.4em)
  ```text
  Dockerfile --docker build--> Image --docker run--> Container
  Docker Hub  --docker pull--> Image
  ```
]

// ---------- Слайд 5. Базовые команды ----------
#deck-slide[Базовые команды и понятия][
  ```bash
  docker build -t my-tests .      # собрать образ
  docker run --rm my-tests        # запустить и удалить после выхода
  docker ps / docker logs         # что работает и что пишет
  docker compose up -d            # поднять сервисы в фоне
  docker compose run --rm tests   # одноразовый запуск сервиса
  ```

  #v(0.3em)
  *Понятия:* image, container, tag, volume, port mapping (`5050:5050`), context.

  В повседневной работе чаще используется Compose, а не длинные `docker run`.
]

// ---------- Слайд 6. Dockerfile: из чего состоит образ ----------
#deck-slide[Dockerfile: из чего состоит образ][
  - `FROM` — базовый образ.
  - `WORKDIR` — рабочая директория внутри контейнера.
  - `COPY` — перенос файлов в образ.
  - `RUN` — команда на этапе сборки (установка зависимостей).
  - `ENV` — переменные окружения.
  - `USER` — от какого пользователя запускать процесс.
  - `CMD` — команда по умолчанию при запуске.

  #v(0.4em)
  #block(fill: soft, radius: 5pt, inset: 10pt)[
    *Важно:* порядок инструкций влияет на кэш. Редко меняющееся — выше, часто меняющееся (`src`) — ниже.

    Сначала копируем `pom.xml` и `checkstyle.xml`, ставим зависимости, и только потом копируем `src`.
  ]
]

// ---------- Слайд 7. Dockerfile нашего проекта ----------
#deck-slide[Dockerfile нашего проекта][
  #block(fill: soft, stroke: rgb(180, 200, 225, 150), radius: 5pt, inset: 10pt)[
    - `FROM maven:3.9-eclipse-temurin-25` — сразу JDK 25 + Maven.
    - `ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright` — браузеры в общей доступной папке.
    - `COPY pom.xml checkstyle.xml ./` + `RUN mvn dependency:go-offline` — кэш зависимостей.
    - `RUN mvn ... playwright.CLI ... "install --with-deps chromium"` — браузер и системные либы один раз в образе.
    - Пользователь `ubuntu`, копирование `/root/.m2`, `ENV HOME` / `MAVEN_CONFIG` — запуск не от root.
    - `COPY --chown=ubuntu:ubuntu src ./src` — код тестов.
    - `CMD ["mvn", "-B", "test"]` — запуск по умолчанию.
  ]

  #v(0.35em)
  *Акцент:* Dockerfile фиксирует окружение, которое раньше настраивалось руками.
]

// ---------- Слайд 8. Зачем нужен Docker Compose ----------
#deck-slide[Зачем нужен Docker Compose][
  - Один контейнер — это обычно один сервис / задача.
  - Проекту нужно несколько: тесты + сервис отчёта + UI отчёта.
  - Compose описывает всё в одном YAML: образы, порты, volumes, зависимости, переменные.
  - Одна команда поднимает нужную связку.

  #v(0.4em)
  #grid(columns: (1fr, 1fr), gutter: 10pt,
    block(fill: rgb(250, 235, 235, 230), radius: 5pt, inset: 10pt)[
      *Без Compose* \
      несколько длинных `docker run ...`, легко потерять параметры.
    ],
    block(fill: rgb(232, 245, 235, 230), radius: 5pt, inset: 10pt)[
      *С Compose* \
      `docker compose up -d` и `docker compose run --rm tests`.
    ],
  )
]

// ---------- Слайд 9. docker-compose.yml нашего проекта ----------
#deck-slide[docker-compose.yml нашего проекта][
  *Сервисы:* `tests`, `tests-smoke`, `tests-regress`, `allure-api`, `allure-ui`.

  #v(0.2em)
  ```yaml
  x-tests: &tests
    image: vk-tests:ci
    user: "1000:1000"
    volumes:
      - ./target:/app/target

  tests-smoke:
    <<: *tests
    command: ["mvn", "-B", "test", "-Dgroups=smoke"]
  ```

  #v(0.2em)
  *Ключевое:* volume `./target:/app/target` — результаты видны Allure; `ports: 5050` и `5252` — доступ из браузера; `healthcheck` + `depends_on: service_healthy` — UI ждёт API; якорь `x-tests` убирает дублирование.
]

// ---------- Слайд 10. Сценарий запуска ----------
#deck-slide[Сценарий запуска][
  ```bash
  docker compose up -d allure-api allure-ui
  docker compose run --rm --build tests
  ```

  #v(0.3em)
  1. Собирается образ тестов.
  2. Maven внутри контейнера гонит JUnit + Playwright.
  3. Результаты пишутся в `./target/allure-results`.
  4. `allure-api` строит отчёт, `allure-ui` показывает его в браузере.

  #v(0.3em)
  *Открыть:* `http://localhost:5252` или `http://localhost:5050/allure-docker-service/latest-report`.
]

// ---------- Слайд 11. Проблемы, с которыми столкнулись ----------
#deck-slide[Проблемы и их решение][
  #table(
    columns: (1fr, 1fr),
    inset: 7pt,
    fill: (x, y) => if y == 0 { rgb(220, 232, 245) } else if calc.odd(y) { rgb(244, 247, 251) } else { white },
    table.header[*Проблема*][*Решение*],
    [Нет `docker` в WSL], [Включить WSL-интеграцию Docker Desktop],
    [`useradd: UID 1000 already exists`], [Использовать существующего `ubuntu`],
    [`AccessDeniedException` в Allure], [`chown 1000:1000` для смонтированных папок],
    [`mkdir '/root': Permission denied`], [Переопределить `HOME` и `MAVEN_CONFIG`],
    [`Cannot create /app/target/classes`], [Монтировать всю папку `./target`],
  )
]

// ---------- Слайд 12. Docker в CI ----------
#deck-slide[Docker в CI][
  - GitHub Actions собирает тот же образ через `docker/build-push-action`.
  - Кэш слоёв `cache-from/cache-to: type=gha` ускоряет повторные сборки.
  - Два job'а параллельно: `smoke` и `regress`.
  - Артефакты Allure мержатся, отдельный job публикует отчёт на GitHub Pages.

  #v(0.3em)
  ```yaml
  smoke:
    steps:
      - uses: docker/build-push-action@v6
        with:
          tags: vk-tests:ci
          cache-from: type=gha,scope=vk-tests
      - run: docker compose run --rm tests-smoke
  ```
]

// ---------- Слайд 13. Итоги ----------
#deck-slide[Когда Docker полезен][
  #grid(columns: (1fr, 1fr), gutter: 12pt,
    block(fill: rgb(232, 245, 235, 230), radius: 5pt, inset: 10pt)[
      *Полезен* \
      - много зависимостей и специфичное окружение;
      - нужна воспроизводимость локально и в CI;
      - несколько сервисов: тесты + отчёт / БД / моки.
    ],
    block(fill: rgb(250, 238, 232, 230), radius: 5pt, inset: 10pt)[
      *Может быть избыточен* \
      - маленький скрипт без зависимостей;
      - команда не готова поддерживать Docker-файлы;
      - нет доступа к Docker.
    ],
  )

  #v(0.5em)
  *Итог по проекту:* единый способ запускать Playwright-тесты и смотреть Allure-отчёт без ручной установки окружения.
]

// ---------- Слайд 14. Вопросы ----------
#deck-slide[Вопросы и обсуждение][
  #align(center + horizon)[
    #text(size: 30pt, weight: "bold", fill: navy)[Спасибо за внимание!]
    #v(0.8em)
    #text(size: 17pt)[
      Почему не просто `mvn test` на хосте? \
      Зачем отдельные сервисы для Allure? \
      Чем Compose отличается от Kubernetes?
    ]
  ]
]
