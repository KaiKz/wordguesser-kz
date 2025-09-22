# lib/wordguesser_game.rb
class WordGuesserGame
  attr_accessor :word, :guesses, :wrong_guesses

  def initialize(word)
    @word = word.to_s.downcase
    @guesses = ''
    @wrong_guesses = ''
  end

  def word_with_guesses
    @word.chars.map { |ch| @guesses.include?(ch) ? ch : '-' }.join
  end

  def check_win_or_lose
    return :win  if word_with_guesses == @word
    return :lose if @wrong_guesses.length >= 7
    :play
  end

  def guess(letter)
    raise ArgumentError if letter.nil? || letter == ''
    c = letter.downcase
    raise ArgumentError unless c.match?(/\A[a-z]\z/)
  
    # Repeated guesses return false and do not change state
    return false if @guesses.include?(c) || @wrong_guesses.include?(c)
  
    if @word.include?(c)
      @guesses << c
    else
      @wrong_guesses << c
    end
  
    # Per spec: return true for both correct and incorrect NEW guesses
    true
  end
  

  def self.get_random_word
    require 'net/http'
    uri = URI('http://randomword.saasbook.info/RandomWord')
    Net::HTTP.post_form(uri, {}).body
  end
end
