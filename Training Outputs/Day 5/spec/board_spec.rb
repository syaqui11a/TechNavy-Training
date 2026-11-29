require_relative "../../Day 4/tic_tac_toe"

RSpec.describe Board do
  subject(:board) { described_class.new }

  it "starts with numbered squares and no winner" do
    expect(board.to_s).to include("1 | 2 | 3", "7 | 8 | 9")
    expect(board.winner).to be_nil
    expect(board).not_to be_full
  end

  it "places a mark on an open square" do
    expect(board.place(5, "X")).to be true
    expect(board.to_s).to include("4 | X | 6")
  end

  it "rejects positions outside the board" do
    expect(board.place(0, "X")).to be false
    expect(board.place(10, "O")).to be false
  end

  it "preserves the original mark when a square is occupied" do
    board.place(5, "X")

    expect(board.place(5, "O")).to be false
    expect(board.to_s).to include("4 | X | 6")
  end

  it "recognizes a row win" do
    [1, 2, 3].each { |position| board.place(position, "X") }

    expect(board.winner).to eq("X")
  end

  it "recognizes a column win" do
    [2, 5, 8].each { |position| board.place(position, "O") }

    expect(board.winner).to eq("O")
  end

  it "recognizes a diagonal win" do
    [3, 5, 7].each { |position| board.place(position, "X") }

    expect(board.winner).to eq("X")
  end

  it "recognizes a full board without a winner" do
    %w[X O X X O O O X X].each_with_index do |mark, index|
      board.place(index + 1, mark)
    end

    expect(board).to be_full
    expect(board.winner).to be_nil
  end
end
