# Student Assignment Tracker

## Author
Luvinga Kahise

## Project Description
The Student Assignment Tracker is a command-line application for organizing school assignments. It allows students to add assignments, view them, edit or delete them, update their status, search or filter the list, sort assignments, and view a progress summary.

Assignment data is saved in JSON format so it remains available when the program is restarted.

## Programming Language Used
- Ruby

## Requirements
- Ruby installed
- A terminal or command prompt
- Ruby's `date` and `json` libraries, which are normally included with Ruby.

## Compilation
No separate compilation step is required to run this Ruby application.
However, you can check the syntax before running the program using:

```
ruby -c main.rb
```

## How to Run
1. Open a terminal.
2. Navigate to the project directory:

```
cd "/Users/luvingakahise/Desktop/Projects/Final project"
```

3. Start the program:

```
ruby main.rb
```

4. Enter a number from the main menu and follow the prompts.
5. Choose option `10` to save the assignments and exit the program.

## Main Features
1. **Add Assignment:** Add assignments with a title, course, due date, priority, and default `Pending` status.
2. **View Assignments:** View all assignments and the total assignment count.
3. **Edit Assignment:** Modify an existing assignment.
4. **Delete Assignment:** Delete an assignment after confirmation.
5. **Update Status:** Change an assignment's status to `Pending`, `In Progress`, or `Completed`.
6. **Search Assignments:** Search assignments by title or course name.
7. **Filter Assignments:** Filter assignments by course, priority, or status.
8. **Sort Assignments:** Sort assignments by due date, priority, or course.
9. **View Summary:** View total assignments, status counts, overdue assignments, and completion percentage.
10. **Save and Exit:** Save assignments to `assignments.json` and exit the program.

## Data Storage
The program reads `assignments.json` from the current working directory when it starts. Each assignment is stored as a JSON object within an array. Each object contains an ID, title, course, due date, priority, and status.

For example:
```
[
  {
    "id": 1,
    "title": "Essay",
    "course": "English",
    "due_date": "2026-12-17",
    "priority": "High",
    "status": "Pending"
  }
]
```

If `assignments.json` does not exist, the program starts with an empty assignment list. The file is automatically created or updated when option `10` is selected.

## Data Structures
The application uses two main data structures:
- **Arrays:** Used to store the collection of assignments.
- **Hashes:** Used to store individual assignment details as key-value pairs, including `id`, `title`, `course`, `due_date`, `priority`, and `status`.

Ruby constants define valid priorities and statuses, while an additional hash maps priorities to numerical values for sorting.

## Input Formats
- Due dates should follow the `YYYY-MM-DD` format, such as `2026-12-17`.
- Priorities are `High`, `Medium`, or `Low`.
- Statuses are `Pending`, `In Progress`, or `Completed`.
- Assignment titles and course names cannot be blank.
- Menu selections and assignment IDs should be entered as integers.

## Known Limitations
- Numeric input validation may accept mixed inputs such as `1abc` as `1`.
- Date validation may accept alternative ISO date formats.
- Malformed JSON or JSON with an unexpected structure may cause errors or data loss.
- Assignment changes are saved only when option `10` is selected during normal use.
- Unexpected program termination may result in the loss of unsaved changes.

These limitations provide opportunities for future improvements in input validation, error handling, and data storage.