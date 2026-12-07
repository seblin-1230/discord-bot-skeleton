class QuoteBook
  def initialize
    @quotes = []
  end

  def add(text)
    text = text.strip
    raise ArgumentError, "A quote can't be empty" if text.empty?
    raise ArgumentError, "That quote already exists" if @quotes.include?(text)

    @quotes << text
  end

  def random
    @quotes.sample
  end

  def count
    @quotes.length
  end
end