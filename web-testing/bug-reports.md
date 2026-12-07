# Баг-репорты: Swag Labs

Найдены при прохождении [чек-листа](checklist.md) под пользователями `problem_user` и `error_user`.
Эталон поведения — тот же сценарий под `standard_user`.

**Окружение (для всех):** Windows 11, Chromium-based браузер, https://www.saucedemo.com, декабрь 2026.
**Предусловие (для всех):** выполнен вход под указанным пользователем, пароль `secret_sauce`, корзина пуста.

## Сводка
| ID | Заголовок | Пользователь | Серьёзность |
|---|---|---|---|
| BUG-001 | Оформление: ввод в Last Name попадает в First Name, заказ оформить нельзя | problem_user | Blocker |
| BUG-002 | Оформление: кнопка «Finish» не завершает заказ | error_user | Blocker |
| BUG-003 | Каталог: 3 из 6 товаров не добавляются в корзину | problem_user, error_user | Critical |
| BUG-004 | Оформление: поле Last Name не принимает ввод, валидация пропускает пустое поле | error_user | Major |
| BUG-005 | Каталог: кнопка «Remove» не удаляет товар из корзины | problem_user, error_user | Major |
| BUG-006 | Каталог: клик по названию открывает карточку другого товара | problem_user | Major |
| BUG-007 | Каталог: сортировка не применяется | problem_user | Major |
| BUG-008 | Каталог: при сортировке появляется alert «Sorting is broken!» | error_user | Major |
| BUG-009 | Каталог: у всех товаров одинаковое изображение-заглушка | problem_user | Minor |
| BUG-010 | Оформление: заказ с пустой корзиной успешно оформляется на $0 | standard_user | Major |

---

### BUG-001. [Checkout] Ввод в поле Last Name попадает в First Name — заказ оформить невозможно
**Серьёзность:** Blocker · **Приоритет:** High · **Пользователь:** problem_user
**Предусловие:** в корзине 1+ товар.
**Шаги:**
1. Корзина → «Checkout».
2. В First Name ввести `Aleftina`.
3. Кликнуть в Last Name, ввести `Test`.
4. В Zip/Postal Code ввести `050000`, нажать «Continue».

**Фактический результат:** после шага 3 First Name = `Test`, Last Name пустое. После шага 4 — «Error: Last Name is required», перейти к оплате нельзя.
**Ожидаемый результат:** Last Name = `Test`, First Name не меняется, открывается шаг Checkout: Overview.

### BUG-002. [Checkout: Overview] Кнопка «Finish» не завершает заказ
**Серьёзность:** Blocker · **Приоритет:** High · **Пользователь:** error_user
**Предусловие:** в корзине Backpack, Bike Light, Onesie; открыт шаг Overview.
**Шаги:**
1. Нажать «Finish».

**Фактический результат:** ничего не происходит, остаёмся на /checkout-step-two.html, счётчик корзины = 3. В Console: `Uncaught TypeError: Da.cesetRart is not a function` (опечатка в имени функции сброса корзины).
**Ожидаемый результат:** страница «Thank you for your order!», корзина очищена.

### BUG-003. [Каталог] Товары Bolt T-Shirt, Fleece Jacket, Test.allTheThings() T-Shirt не добавляются в корзину
**Серьёзность:** Critical · **Приоритет:** High · **Пользователь:** problem_user, error_user
**Шаги:**
1. На странице Products нажать «Add to cart» у Sauce Labs Bolt T-Shirt.
2. Повторить для Sauce Labs Fleece Jacket и Test.allTheThings() T-Shirt (Red).

**Фактический результат:** кнопка остаётся «Add to cart», счётчик корзины не меняется. Под error_user в Console: `Uncaught Error: Failed to add item to the cart.`
**Ожидаемый результат:** кнопка меняется на «Remove», счётчик +1, товар появляется в корзине.
**Примечание:** Backpack, Bike Light и Onesie добавляются корректно.

### BUG-004. [Checkout] Поле Last Name не принимает ввод, при этом форма проходит валидацию
**Серьёзность:** Major · **Приоритет:** High · **Пользователь:** error_user
**Шаги:**
1. Корзина → «Checkout».
2. First Name = `Aleftina`, Last Name = `Test`, Zip = `050000`.
3. Нажать «Continue».

**Фактический результат:** Last Name остаётся пустым, но открывается шаг Overview — заказ оформляется без фамилии.
**Ожидаемый результат:** Last Name принимает ввод; при пустом поле — «Error: Last Name is required».

### BUG-005. [Каталог] Кнопка «Remove» не удаляет товар из корзины
**Серьёзность:** Major · **Приоритет:** Medium · **Пользователь:** problem_user, error_user
**Предусловие:** в корзину добавлены Backpack, Bike Light, Onesie (счётчик = 3).
**Шаги:**
1. На странице Products нажать «Remove» у Sauce Labs Backpack.

**Фактический результат:** кнопка остаётся «Remove», счётчик = 3. Под error_user в Console: `Uncaught Error: Failed to remove item from cart.`
**Ожидаемый результат:** кнопка меняется на «Add to cart», счётчик = 2.

### BUG-006. [Каталог] Клик по названию товара открывает карточку другого товара
**Серьёзность:** Major · **Приоритет:** Medium · **Пользователь:** problem_user
**Шаги:**
1. На странице Products кликнуть по названию «Sauce Labs Backpack».
2. Вернуться назад, повторить для остальных товаров.

**Фактический результат:**
| Клик по | Открывается |
|---|---|
| Sauce Labs Backpack | Sauce Labs Fleece Jacket (`?id=5`) |
| Sauce Labs Bike Light | Sauce Labs Bolt T-Shirt (`?id=1`) |
| Sauce Labs Bolt T-Shirt | Sauce Labs Onesie (`?id=2`) |
| Sauce Labs Fleece Jacket | «ITEM NOT FOUND» (`?id=6`) |
| Sauce Labs Onesie | Test.allTheThings() T-Shirt (Red) (`?id=3`) |
| Test.allTheThings() T-Shirt (Red) | Sauce Labs Backpack (`?id=4`) |

**Ожидаемый результат:** открывается карточка того товара, по которому кликнули.
**Примечание:** id в ссылке смещён на +1 относительно правильного.

### BUG-007. [Каталог] Сортировка не применяется
**Серьёзность:** Major · **Приоритет:** Medium · **Пользователь:** problem_user
**Шаги:**
1. В выпадающем списке сортировки выбрать «Price (low to high)».

**Фактический результат:** порядок товаров не меняется ($29.99, $9.99, $15.99, $49.99, $7.99, $15.99), в списке снова выбрано «Name (A to Z)».
**Ожидаемый результат:** товары по возрастанию цены, первый — $7.99.

### BUG-008. [Каталог] При сортировке появляется alert «Sorting is broken!»
**Серьёзность:** Major · **Приоритет:** Medium · **Пользователь:** error_user
**Шаги:**
1. В сортировке выбрать «Price (low to high)».

**Фактический результат:** системное окно «Sorting is broken! This error has been reported to Backtrace.», порядок товаров не меняется.
**Ожидаемый результат:** товары отсортированы по возрастанию цены, без ошибок.

### BUG-009. [Каталог] У всех товаров одинаковое изображение-заглушка
**Серьёзность:** Minor · **Приоритет:** Medium · **Пользователь:** problem_user
**Шаги:**
1. Открыть страницу Products.

**Фактический результат:** у всех 6 товаров одна картинка (собака), в DevTools → Elements у всех `src` = `sl-404-….jpg`.
**Ожидаемый результат:** у каждого товара своё фото (как у standard_user: `sauce-backpack-…jpg`, `bike-light-…jpg` и т. д.).

### BUG-010. [Checkout] Заказ с пустой корзиной успешно оформляется на $0.00
**Серьёзность:** Major · **Приоритет:** Medium · **Пользователь:** standard_user
**Предусловие:** корзина пуста (счётчик на иконке отсутствует).
**Шаги:**
1. Открыть корзину, нажать «Checkout».
2. Заполнить First Name, Last Name, Zip, нажать «Continue».
3. На Overview нажать «Finish».

**Фактический результат:** открывается Overview без товаров («Item total: $0», «Total: $0.00»), после «Finish» — «Thank you for your order!».
**Ожидаемый результат:** кнопка «Checkout» неактивна при пустой корзине или показывается сообщение «Корзина пуста»; пустой заказ не создаётся.

---

## Шаблон
```
ID: BUG-00X
Заголовок: [Где] Что происходит при каком условии
Серьёзность: Blocker / Critical / Major / Minor / Trivial
Приоритет: High / Medium / Low
Окружение: ОС, браузер и версия, разрешение, пользователь
Предусловие:
Шаги:
Фактический результат:
Ожидаемый результат:
Вложения: скриншот / видео / данные из DevTools (Network, Console)
```
