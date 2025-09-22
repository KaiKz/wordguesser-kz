# app.rb
require 'sinatra/base'
require 'sinatra/flash'
require_relative 'lib/wordguesser_game'

class WordGuesserApp < Sinatra::Base
  enable :sessions
  register Sinatra::Flash

  # helpful in Codio/local to avoid host checks blocking
  set :host_authorization, { permitted_hosts: [] }

  # Load current game object before each request
  before do
    @game = session[:game]
  end

  # Persist game object after each request (in case it changed)
  after do
    session[:game] = @game
  end

  # convenience: redirect root to /new
  get '/' do
    redirect '/new'
  end

  # Show the "start new game" form (GET is appropriate: does not change state)
  get '/new' do
    erb :new
  end

  # Create a new game, then redirect to /show (POST: changes state)
  post '/create' do
    chosen = params[:word].to_s.strip
    word   = chosen.empty? ? WordGuesserGame.get_random_word : chosen
    @game  = WordGuesserGame.new(word)
    redirect '/show'
  end

  # Display current game state; redirect to /win or /lose if finished
  get '/show' do
    redirect '/new' unless @game

    case @game.check_win_or_lose
    when :win  then redirect '/win'
    when :lose then redirect '/lose'
    else
      erb :show
    end
  end

  # Apply a guess, then redirect to /show (POST: changes state)
  post '/guess' do
    redirect '/new' unless @game

    letter = params[:guess].to_s[0] # take first char only
    begin
      ok = @game.guess(letter)
      flash[:notice] = 'Repeated guess ignored.' unless ok
    rescue ArgumentError
      flash[:error] = 'Please enter a single alphabetic letter.'
    end
    redirect '/show'
  end

  # End pages
  get '/win' do
    redirect '/new' unless @game
    erb :win
  end

  get '/lose' do
    redirect '/new' unless @game
    erb :lose
  end
end
