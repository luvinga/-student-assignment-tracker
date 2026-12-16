require "date"
require "json"

DATA_FILE = "assignments.json".freeze
VALID_PRIORITIES = ["High", "Medium", "Low"].freeze
VALID_STATUSES = ["Pending", "In Progress", "Completed"].freeze
PRIORITY_ORDER = {
  "High" => 1,
  "Medium" => 2,
  "Low" => 3
}.freeze

def display_menu
  puts "=" * 36
  puts "     STUDENT ASSIGNMENT TRACKER"
  puts "=" * 36
  puts
  puts "1. Add Assignment"
  puts "2. View Assignments"
  puts "3. Edit Assignment"
  puts "4. Delete Assignment"
  puts "5. Update Status"
  puts "6. Search Assignments"
  puts "7. Filter Assignments"
  puts "8. Sort Assignments"
  puts "9. View Summary"
  puts "10. Save and Exit"
  puts
  print "Enter your choice: "
end

def prompt_non_empty(prompt_text)
  loop do
    print prompt_text
    value = gets.chomp.strip
    return value unless value.empty?

    puts "Input cannot be blank. Please try again."
  end
end

def prompt_due_date(prompt_text = "Enter due date (YYYY-MM-DD): ")
  loop do
    print prompt_text
    value = gets.chomp.strip
    begin
      Date.iso8601(value)
      return value
    rescue ArgumentError
      puts "Invalid date. Please use YYYY-MM-DD format (for example, 2026-12-17)."
    end
  end
end

def prompt_priority
  loop do
    print "Enter priority (High/Medium/Low): "
    value = gets.chomp.strip.capitalize
    return value if VALID_PRIORITIES.include?(value)

    puts "Invalid priority. Please enter High, Medium, or Low."
  end
end

def parse_due_date_safe(date_str)
  Date.iso8601(date_str.to_s)
rescue ArgumentError
  Date.new(9999, 12, 31)
end

def find_assignment(assignments, id)
  assignments.find { |assignment| assignment["id"] == id }
end

def save_assignments(assignments)
  json_data = JSON.pretty_generate(assignments)
  File.write(DATA_FILE, json_data)
end

def load_assignments
  return [] unless File.exist?(DATA_FILE)

  data = File.read(DATA_FILE)
  return [] if data.strip.empty?

  JSON.parse(data)
rescue JSON::ParserError
  puts "Warning: #{DATA_FILE} is invalid JSON. Starting with an empty list."
  []
end

def add_assignment(assignments, next_id)
  puts
  puts "--------- ADD ASSIGNMENT ---------"
  puts

  title = prompt_non_empty("Enter assignment title: ")
  course = prompt_non_empty("Enter course name: ")
  due_date = prompt_due_date
  priority = prompt_priority

  assignments << {
    "id" => next_id,
    "title" => title,
    "course" => course,
    "due_date" => due_date,
    "priority" => priority,
    "status" => "Pending"
  }

  puts
  puts "Assignment added successfully!"
  next_id + 1
end

def view_assignments(assignments)
  puts
  puts "========== ALL ASSIGNMENTS =========="
  puts

  if assignments.empty?
    puts "No assignments found."
    return
  end

  assignments.each do |assignment|
    puts "ID: #{assignment["id"]}"
    puts "Title: #{assignment["title"]}"
    puts "Course: #{assignment["course"]}"
    puts "Due Date: #{assignment["due_date"]}"
    puts "Priority: #{assignment["priority"]}"
    puts "Status: #{assignment["status"]}"
    puts
  end

  puts "Total assignments: #{assignments.length}"
end

def edit_assignment(assignments)
  puts
  puts "========== EDIT ASSIGNMENT =========="
  view_assignments(assignments)

  return if assignments.empty?

  print "Enter assignment ID: "
  id = gets.chomp.to_i
  assignment = find_assignment(assignments, id)

  if assignment.nil?
    puts "Assignment not found."
    return
  end

  puts
  puts "Current title: #{assignment["title"]}"
  print "New title: "
  new_title = gets.chomp.strip
  assignment["title"] = new_title unless new_title.empty?

  puts
  puts "Current course: #{assignment["course"]}"
  print "New course: "
  new_course = gets.chomp.strip
  assignment["course"] = new_course unless new_course.empty?

  puts
  puts "Current due date: #{assignment["due_date"]}"
  print "New due date: "
  new_due_date = gets.chomp.strip
  unless new_due_date.empty?
    begin
      Date.iso8601(new_due_date)
      assignment["due_date"] = new_due_date
    rescue ArgumentError
      puts "Invalid date format; keeping #{assignment["due_date"]}."
    end
  end

  puts
  puts "Current priority: #{assignment["priority"]}"
  print "New priority: "
  new_priority = gets.chomp.strip
  unless new_priority.empty?
    normalized = new_priority.capitalize
    if VALID_PRIORITIES.include?(normalized)
      assignment["priority"] = normalized
    else
      puts "Invalid priority; keeping #{assignment["priority"]}."
    end
  end

  puts "Assignment updated successfully!"
end

def delete_assignment(assignments)
  puts
  puts "========== DELETE ASSIGNMENT =========="
  view_assignments(assignments)

  return if assignments.empty?

  print "Enter assignment ID: "
  id = gets.chomp.to_i
  assignment = find_assignment(assignments, id)

  if assignment.nil?
    puts "Assignment not found."
    return
  end

  puts
  puts "Assignment: #{assignment["title"]}"
  puts
  print "Are you sure you want to delete it? (y/n): "
  confirm = gets.chomp.strip.downcase

  if confirm == "y"
    assignments.delete(assignment)
    puts "Assignment deleted successfully!"
  else
    puts "Deletion cancelled."
  end
end

def update_status(assignments)
  puts
  puts "========== UPDATE STATUS =========="
  view_assignments(assignments)

  return if assignments.empty?

  print "Enter assignment ID: "
  id = gets.chomp.to_i
  assignment = find_assignment(assignments, id)

  if assignment.nil?
    puts "Assignment not found."
    return
  end

  puts
  puts "Assignment: #{assignment["title"]}"
  puts "Current status: #{assignment["status"]}"
  puts
  puts "1. Pending"
  puts "2. In Progress"
  puts "3. Completed"
  puts
  print "Select new status: "
  choice = gets.chomp.to_i

  case choice
  when 1
    assignment["status"] = "Pending"
  when 2
    assignment["status"] = "In Progress"
  when 3
    assignment["status"] = "Completed"
  else
    puts "Invalid status choice. Status unchanged."
    return
  end

  puts "Status updated successfully!"
end

def search_assignments(assignments)
  puts
  puts "========== SEARCH ASSIGNMENTS =========="
  print "Enter search keyword: "
  keyword = gets.chomp.strip.downcase

  matches = assignments.select do |assignment|
    title = assignment["title"].to_s.downcase
    course = assignment["course"].to_s.downcase
    title.include?(keyword) || course.include?(keyword)
  end

  view_assignments(matches)
end

def filter_assignments(assignments)
  loop do
    puts
    puts "========== FILTER ASSIGNMENTS =========="
    puts
    puts "1. Filter by Course"
    puts "2. Filter by Priority"
    puts "3. Filter by Status"
    puts "4. Return to Main Menu"
    puts
    print "Enter your choice: "
    choice = gets.chomp.to_i

    case choice
    when 1
      print "Enter course name: "
      course_query = gets.chomp.strip.downcase
      matches = assignments.select { |a| a["course"].to_s.downcase == course_query }
      puts
      puts "Displaying matching assignments..."
      view_assignments(matches)
    when 2
      priority_query = prompt_priority
      matches = assignments.select { |a| a["priority"] == priority_query }
      puts
      puts "Displaying matching assignments..."
      view_assignments(matches)
    when 3
      print "Enter status (Pending/In Progress/Completed): "
      status_input = gets.chomp.strip.split.map(&:capitalize).join(" ")
      unless VALID_STATUSES.include?(status_input)
        puts "Invalid status. Please enter Pending, In Progress, or Completed."
        next
      end
      matches = assignments.select { |a| a["status"] == status_input }
      puts
      puts "Displaying matching assignments..."
      view_assignments(matches)
    when 4
      break
    else
      puts "Invalid choice. Please enter a number from 1 to 4."
    end
  end
end

def sort_assignments(assignments)
  loop do
    puts
    puts "========== SORT ASSIGNMENTS =========="
    puts "1. Sort by Due Date"
    puts "2. Sort by Priority"
    puts "3. Sort by Course"
    puts "4. Return to Main Menu"
    puts
    print "Enter your choice: "
    choice = gets.chomp.to_i

    case choice
    when 1
      sorted = assignments.sort_by { |a| parse_due_date_safe(a["due_date"]) }
      puts
      puts "Sorted by Due Date (earliest first):"
      view_assignments(sorted)
    when 2
      sorted = assignments.sort_by { |a| PRIORITY_ORDER.fetch(a["priority"], 99) }
      puts
      puts "Sorted by Priority (High to Low):"
      view_assignments(sorted)
    when 3
      sorted = assignments.sort_by { |a| a["course"].to_s.downcase }
      puts
      puts "Sorted by Course (A to Z):"
      view_assignments(sorted)
    when 4
      break
    else
      puts "Invalid choice. Please enter a number from 1 to 4."
    end
  end
end

def view_summary(assignments)
  total = assignments.length
  completed = assignments.count { |a| a["status"] == "Completed" }
  in_progress = assignments.count { |a| a["status"] == "In Progress" }
  pending = assignments.count { |a| a["status"] == "Pending" }

  today = Date.today
  overdue = assignments.count do |a|
    next false if a["status"] == "Completed"

    begin
      Date.iso8601(a["due_date"].to_s) < today
    rescue ArgumentError
      false
    end
  end

  completion_rate = total.zero? ? 0 : ((completed.to_f / total) * 100).round

  puts
  puts "========== ASSIGNMENT SUMMARY =========="
  puts "Total Assignments : #{total}"
  puts "Completed         : #{completed}"
  puts "In Progress       : #{in_progress}"
  puts "Pending           : #{pending}"
  puts "Overdue           : #{overdue}"
  puts
  puts "Completion Rate   : #{completion_rate}%"
  puts "Academic Progress"
  puts "#{completion_rate}%"
end

assignments = load_assignments
max_existing_id = assignments.map { |a| a["id"].to_i }.max || 0
next_id = max_existing_id + 1

loop do
  display_menu
  choice = gets.chomp.to_i

  case choice
  when 1
    next_id = add_assignment(assignments, next_id)
  when 2
    view_assignments(assignments)
  when 3
    edit_assignment(assignments)
  when 4
    delete_assignment(assignments)
  when 5
    update_status(assignments)
  when 6
    search_assignments(assignments)
  when 7
    filter_assignments(assignments)
  when 8
    sort_assignments(assignments)
  when 9
    view_summary(assignments)
  when 10
    save_assignments(assignments)
    puts "Saving and exiting..."
    break
  else
    puts "Invalid choice. Please enter a number from 1 to 10."
  end

  puts
end