def each_assignment(entries, &block)
  entries.each do |entry|
    case entry
    in { title: String => title, minutes: Integer => minutes }
      block.call(title, minutes)
    in { assignments: Array => assignments }
      each_assignment(assignments, &block)
    end
  end
end

study_plan = [
  { title: "Read the history chapter", minutes: 25 },
  { subject: "Math", assignments: [
    { title: "Finish the practice problems", minutes: 35 },
    { title: "Review my quiz mistakes", minutes: 15 }
  ] }
]

total_minutes = 0
each_assignment(study_plan) do |title, minutes|
  puts "#{title} (#{minutes} min)"
  total_minutes += minutes
end

puts "Total study time: #{total_minutes} minutes"
