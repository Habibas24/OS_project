# CPU Scheduling Simulation Project
## Part 1: Input & Validation Module

### 1. Introduction
The Input & Validation module is the first stage of the CPU Scheduling Simulation project. It is responsible for collecting process information, checking the validity of the entered data, and storing it for the scheduling algorithm.

### 2. Objectives
- Read the total number of processes.
- Collect information for each process.
- Validate all user inputs.
- Prevent empty or duplicate Process IDs.
- Store process data in Bash arrays.
- Display the entered information in a formatted table.

### 3. Input Requirements

The program collects four values for each process:

| Input | Description | Validation |
|---|---|---|
| PID | Process ID | Must not be empty or duplicated |
| Arrival Time (AT) | Time when a process arrives | Non-negative integer |
| Burst Time (BT) | Required CPU execution time | Positive integer |
| Priority | Process priority level | Positive integer |

The total number of processes must also be a positive integer.

### 4. Implementation

The module was implemented using Bash scripting.

The main commands and programming concepts used are:

- `read`: Receives information from the user.
- `echo`: Displays instructions and messages.
- `if` conditions: Check input validity.
- `while` loops: Repeat input requests when invalid data is entered.
- `for` loops: Process all processes and check duplicate IDs.
- Bash arrays: Store process information.
- `printf`: Display the final process table.

### 5. Data Storage

Four Bash arrays are used to store the process information:

| Array | Description |
|---|---|
| `PID[i]` | Process ID |
| `AT[i]` | Arrival Time |
| `BT[i]` | Burst Time |
| `Priority[i]` | Priority |

The variable `n` stores the total number of processes.

These array names are shared with the scheduling algorithm module to make integration between team members easier.

### 6. Input Validation

The program checks the following conditions:

1. The number of processes must be a positive integer.
2. The PID cannot be empty.
3. Duplicate PIDs are not allowed.
4. Arrival Time must be a non-negative integer.
5. Burst Time must be greater than zero.
6. Priority must be greater than zero.

If the user enters invalid data, the program displays an error message and requests the value again.

### 7. User Interface and Messages

To make the program easier to use, informative messages were added.

The program displays:
- The project title.
- Instructions explaining the required process information.
- A separate heading for each process.
- A success message after each process is entered.
- A final success message after all data is collected.

### 8. Testing and Results

The program was tested using the OneCompiler online Bash environment.

The following cases were tested:

| Test Case | Expected Result |
|---|---|
| Valid process information | Accepted |
| Empty PID | Rejected |
| Duplicate PID | Rejected |
| Invalid Arrival Time | Rejected |
| Zero or invalid Burst Time | Rejected |
| Zero or invalid Priority | Rejected |
| Invalid number of processes | Rejected |

After entering valid information, the program successfully displayed the process data in a formatted table.

### 9. Conclusion

The Input & Validation module was implemented using Bash and successfully tested.

It collects process information, prevents invalid inputs, and stores the data in organized arrays. The module is ready to be integrated with the scheduling algorithm module.
