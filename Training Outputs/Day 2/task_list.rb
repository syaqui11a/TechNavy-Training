def show_tasks(tasks)
  if tasks.empty?
    puts "No tasks yet."
    return
  end

  tasks.each_with_index do |task, index|
    puts "#{index + 1}. #{task[:title]} (#{task[:priority]} priority)"
  end
end

tasks = []

loop do
  puts "\n1. Add task | 2. List tasks | 3. Exit"
  print "Choose an option: "
  choice = gets&.strip
  break if choice.nil? || choice == "3"

  case choice
  when "1"
    print "Task title: "
    title = gets&.strip
    break if title.nil?

    if title.empty?
      puts "Enter a task title."
      next
    end

    print "Priority (low, medium, high): "
    priority = gets&.strip&.downcase
    break if priority.nil?

    unless %w[low medium high].include?(priority)
      puts "Choose low, medium, or high."
      next
    end

    tasks << { title: title, priority: priority }
    puts "Task added."
  when "2"
    show_tasks(tasks)
  else
    puts "Choose 1, 2, or 3."
  end
end
