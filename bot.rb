require "discordrb"

token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])

bot.message(content: "!hej") do |event|
  p event.content
  p event.user.name
  event.respond("Hej #{event.user.name}!")
end

bot.message(content: "!tjo") do |event|
  sleep(0.1)
  event.respond("Tjo ho tjo ho!")
  sleep(0.55)
  event.respond("Jag är fri!")
end

bot.message(start_with: "!hund") do |event|
  _, breed, variant = event.content.split(' ', 3) 
  breed ||= 'default'
  if breed == 'default'
    body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/image/random"))
  elsif breed == "example"
    body = Net::HTTP.get(URI("https://example.com/"))
  elsif variant == nil
    body = Net::HTTP.get(URI("https://dog.ceo/api/breed/#{breed}/images/random"))
  else
    body = Net::HTTP.get(URI("https://dog.ceo/api/breed/#{breed}/#{variant}/images/random"))
  end
  begin
    data = JSON.parse(body)
    event.respond(data["message"])
  rescue
    event.respond("Jag får inte tag på hundarna just nu.")
    sleep(0.85)
    event.respond('Här är en lista över alla hundraser du kan välja på med "!hund #ras #variant".')
    event.respond('Till exempel kan du skriva: "!hund poodle toy"')
    begin
      body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/list/all"))
      data = JSON.parse(body)
      breeds_hash = (data["message"])
      breed_list = breeds_hash.keys.join(", ")
      event.respond("Available breeds:\n#{breed_list}")
    rescue
      event.respond('listan funkade inte....')
    end
  end
end

bot.run
