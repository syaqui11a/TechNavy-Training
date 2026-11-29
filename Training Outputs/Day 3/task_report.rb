tasks = [
  { title: "Submit math homework", minutes: 20, done: true },
  { title: "Do laundry", minutes: 45, done: true },
  { title: "Study for the history quiz", minutes: 30, done: false },
  { title: "Pack my bag for tomorrow", minutes: 15, done: false }
]

pending_tasks = tasks.select { |task| !task[:done] }
puts "Debug: #{pending_tasks.inspect}" if ARGV.include?("--debug")

pending_titles = pending_tasks.map { |task| task[:title] }
pending_minutes = pending_tasks.reduce(0) { |total, task| total + task[:minutes] }
any_completed = tasks.any? { |task| task[:done] }
all_estimated = tasks.all? { |task| task[:minutes].positive? }

puts "Pending tasks: #{pending_titles.join(', ')}"
puts "Total pending time: #{pending_minutes} minutes"
puts "Any tasks completed? #{any_completed}"
puts "All tasks have positive estimates? #{all_estimated}"
