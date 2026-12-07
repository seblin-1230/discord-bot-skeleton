require "discordrb"
require "net/http"
require "json"
require_relative "quote_book"

token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])
book = QuoteBook.new

bot.message(content: "!hej") do |event|
  event.respond("Hej #{event.user.name}!")
end

bot.message(start_with: "!dog") do |event|
  begin
    breed = event.content.sub("!dog", "").strip
    if breed == "!dog" then
      body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/image/random"))
      data = JSON.parse(body)
      event.respond(data["message"])
      return
    end

    body = Net::HTTP.get(URI("https://dog.ceo/api/breed/#{breed}/images/random"))
    data = JSON.parse(body)

    if data["status"] == "error"
      case data["code"]
      in 404
        event.respond("Cannot find dogs of breed #{breed}");
      end
    else
      event.respond(data["message"])
    end
  rescue SocketError
    event.respond("I can't access the dogs at the moment.")
  end
end

bot.message(start_with: "!quote new") do |event|
  begin
    text = event.content.sub("!quote new", "").strip
    book.add(text)
    event.respond("Sparat. Citatboken har #{book.count} citat.")
  rescue ArgumentError => e
    event.respond(e.message)
  end
end

bot.message(content: "!quote") do |event|
    quote = book.random
    if quote
      event.respond(quote)
    else
      event.respond("Quote book is empty")
    end
end

bot.run
