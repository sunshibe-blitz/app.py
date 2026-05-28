import requests
import time
from telegram import Update
from telegram.ext import Application, CommandHandler, ContextTypes

TELEGRAM_TOKEN = "8834008181:AAEnuiIKoOpGu5VACsWhAQcqe7UBbo1AU9o"
API_BASE_URL = "https://breach.vip"

last_request_time = 0
MIN_INTERVAL = 4.0


def detect_fields(search_term: str):
    if search_term.isdigit() and len(search_term) in range(17, 20):
        return ["discordid"]
    if search_term.startswith("+") or (
            search_term.replace("+", "").replace("-", "").isdigit() and len(search_term) >= 10):
        return ["phone"]
    if search_term.count(".") == 3 and all(part.isdigit() for part in search_term.split(".")):
        return ["ip"]
    if "@" in search_term:
        return ["email", "username", "phone", "ip"]
    return ["username", "email", "phone", "name"]


def call_breach_api(search_term):
    global last_request_time
    now = time.time()
    if now - last_request_time < MIN_INTERVAL:
        time.sleep(MIN_INTERVAL - (now - last_request_time))
    last_request_time = time.time()

    url = f"{API_BASE_URL}/api/search"
    fields = detect_fields(search_term)

    payload = {
        "term": search_term,
        "fields": fields,
        "categories": None,
        "wildcard": False,
        "case_sensitive": False
    }

    try:
        response = requests.post(url, json=payload, timeout=10)

        if response.status_code == 200:
            data = response.json()
            if isinstance(data, list):
                return {"success": True, "data": data, "count": len(data)}
            elif isinstance(data, dict):
                if "results" in data:
                    return {"success": True, "data": data["results"], "count": len(data["results"])}
                elif "data" in data:
                    return {"success": True, "data": data["data"], "count": len(data["data"])}
                else:
                    return {"success": True, "data": [data], "count": 1}
            else:
                return {"success": False, "error": f"Unexpected type: {type(data)}"}
        else:
            return {"success": False, "error": f"API error {response.status_code}"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def format_results(search_term, result):
    if not result["success"]:
        return f"Error: {result['error']}"

    raw_data = result.get("data", [])
    if not isinstance(raw_data, list):
        raw_data = [raw_data] if raw_data else []

    if len(raw_data) == 0:
        return f"Ничего не найдено {search_term}"

    output = f"Результаты найдены!: {search_term}\nFound {result['count']} records\n\n"

    for idx, record in enumerate(raw_data[:10], 1):
        output += f"Record {idx}:\n"
        if isinstance(record, dict):
            for key, value in record.items():
                output += f"  {key}: {str(value)[:100]}\n"
        else:
            output += f"  {str(record)[:200]}\n"
        output += "\n"

    if len(output) > 4000:
        output = output[:3950] + "\n...(truncated)"

    return output


async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(
        "Лики л0г0B от bogkmo\n\n"
        "Ищи Д3НнЫе испольЗуя:\n"
        "• 3m3il: /search test@gmail.com\n"
        "• Тел3Ф0Н: /search +79001234567\n"
        "• А1п1 : /search 8.8.8.8\n"
        "• А1Ди Дискорд: /search 123456789012345678\n"
        "• Юзернейм: /search john_doe\n\n"
        "Спасибо за использование. Бот полностью бесплатен от bogkmo то бишь абстракция "
    )


async def search(update: Update, context: ContextTypes.DEFAULT_TYPE):
    if not context.args:
        await update.message.reply_text("Использование: /search <term>")
        return

    search_term = " ".join(context.args)
    msg = await update.message.reply_text(f" поиск {search_term}...")

    try:
        result = call_breach_api(search_term)
        formatted = format_results(search_term, result)
        await msg.edit_text(formatted)
    except Exception as e:
        await msg.edit_text(f"Error: {str(e)[:200]}")


def main():
    app = Application.builder().token(TELEGRAM_TOKEN).build()
    app.add_handler(CommandHandler("start", start))
    app.add_handler(CommandHandler("search", search))
    print("Bot running with IP, phone, and Discord ID support...")
    app.run_polling()


if __name__ == "__main__":
    main()
