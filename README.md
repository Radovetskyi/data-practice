# ClickHouse Practice

## 1. Встановити ClickHouse

### macOS
```bash
brew install clickhouse
```

### Linux (Ubuntu / Debian)
```bash
sudo apt-get install -y curl
curl https://clickhouse.com/ | sh
sudo ./clickhouse install
```

### Windows
Завантажити інсталятор: https://clickhouse.com/docs/install#windows

---

## 2. Запустити сервер

### macOS / Linux
```bash
clickhouse server
```
> Залишити термінал відкритим, або запустити як сервіс: `sudo clickhouse start`

### Windows
Запустити `clickhouse.exe server` або через Services після інсталяції.

---

## 3. Перевірити що працює

В новому терміналі:
```bash
clickhouse client --query "SELECT 1"
```

Очікуваний результат:
```
1
```

**Якщо не вийшло — не хвилюйся, розберемось на занятті.**

---

## 4. Встановити DBeaver

Завантажити Community Edition: https://dbeaver.io/download/

### Підключити драйвер ClickHouse

1. Відкрити DBeaver → **Database → Driver Manager**
2. Знайти **ClickHouse** у списку
3. Натиснути **Download** (драйвер завантажиться автоматично)
4. **Database → New Database Connection → ClickHouse**
   - Host: `localhost`
   - Port: `8123`
   - User: `default`
   - Password: *(порожньо)*
5. **Test Connection** → має бути `Connected` (якщо не вийшло то це ок, на занятті все покроково пройдемо)

---

## Опціонально: Docker

Кому цікаво розгорнути через докер, то наступне для вас

```bash
docker build -t clickhouse-saas .
docker run -d --name clickhouse-saas -p 8123:8123 clickhouse-saas
```
