require "net/http"
require "json"

body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/image/random"))
puts body

data = JSON.parse(body)
puts data["message"]