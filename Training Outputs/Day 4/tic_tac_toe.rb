class Board
  WINNING_LINES = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6]
  ].freeze

  def initialize
    @squares = Array.new(9)
  end

  def place(position, mark)
    return false unless (1..9).cover?(position)

    index = position - 1
    return false if @squares[index]

    @squares[index] = mark
    true
  end

  def winner
    WINNING_LINES.each do |first, second, third|
      mark = @squares[first]
      return mark if mark && mark == @squares[second] && mark == @squares[third]
    end

    nil
  end

  def full?
    @squares.none?(&:nil?)
  end

  def to_s
    labels = @squares.map.with_index { |mark, index| mark || index + 1 }
    labels.each_slice(3).map { |row| row.join(" | ") }.join("\n--+---+--\n")
  end
end

class TicTacToe
  def initialize
    @board = Board.new
    @mark = "X"
  end

  def play
    puts "Tic-Tac-Toe"

    loop do
      puts @board
      print "Player #{@mark}, choose a square (1-9): "
      input = gets

      if input.nil?
        puts "\nGame ended."
        return
      end

      position = Integer(input.strip, 10, exception: false)
      unless position && @board.place(position, @mark)
        puts "Choose an available square from 1 to 9."
        next
      end

      winner = @board.winner
      if winner || @board.full?
        puts @board
        puts(winner ? "Player #{winner} wins!" : "It's a draw!")
        return
      end

      @mark = @mark == "X" ? "O" : "X"
    end
  end
end

TicTacToe.new.play if $PROGRAM_NAME == __FILE__
