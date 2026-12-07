require "discordrb"
require "net/http"
require "json"
require_relative "quote_book"

token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])
book = QuoteBook.new

active_vote = false
active_vote_votes = {}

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

bot.message(start_with: "!omröstning") do |event|
  if active_vote then
    event.respond("Cannot start a vote while one is already active")
    break
  end

  split = event.content.sub("!omröstning", "").strip.split("; ")
  if split.length < 3 then
    event.respond("Incorrect usage, correct format: \"!omröstning [title]; [option 1]; [option 2]; ... [option n]\"")
    break
  end

  response = ""
  split.each_with_index do |element, i|
    if i == 0 then 
      response += element 
      next
    end

    response += "\n#{i.to_s}: #{element}"
    active_vote_votes[i.to_s] = 0
  end
  response += "\nVoting is active!"

  active_vote = true

  event.respond(response)
end

bot.message(start_with: "!vote") do |event|
   if !active_vote then
    event.respond("No active vote to vote in")
    break
   end

  choice = event.content.sub("!vote", "").strip
  if active_vote_votes[choice] == nil then
    event.respond("#{choice} is not an option in this vote. \nValid options: #{active_vote_votes.keys.to_s.delete_prefix("[").delete_sufix("]")}")
    break
  end

  active_vote_votes[choice] += 1

  
end

bot.run
