import os
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup
from telegram.ext import ApplicationBuilder, MessageHandler, CallbackQueryHandler, ContextTypes, filters

TOKEN = os.getenv("TOKEN")
CHANNEL = os.getenv("CHANNEL")
ADMIN_ID = int(os.getenv("ADMIN_ID"))

posts = {}

async def receive(update: Update, context: ContextTypes.DEFAULT_TYPE):
    msg = update.message

    buttons = InlineKeyboardMarkup([
        [InlineKeyboardButton("Опубликовать", callback_data=f"post_{msg.message_id}")],
        [InlineKeyboardButton("Отклонить", callback_data=f"del_{msg.message_id}")]
    ])

    posts[msg.message_id] = msg

    await context.bot.forward_message(
        chat_id=ADMIN_ID,
        from_chat_id=msg.chat_id,
        message_id=msg.message_id
    )

    await context.bot.send_message(
        chat_id=ADMIN_ID,
        text="Новая заявка",
        reply_markup=buttons
    )

async def buttons(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()

    action, mid = query.data.split("_")
    mid = int(mid)

    msg = posts[mid]

    if action == "post":
        await context.bot.copy_message(
            chat_id=CHANNEL,
            from_chat_id=msg.chat_id,
            message_id=msg.message_id
        )
        await query.edit_message_text("Опубликовано")
    else:
        await query.edit_message_text("Отклонено")

app = ApplicationBuilder().token(TOKEN).build()

app.add_handler(MessageHandler(filters.ALL, receive))
app.add_handler(CallbackQueryHandler(buttons))

app.run_polling()
