#!/bin/bash

# =====================================================================
#  CPU Scheduling Simulation
#  Priority Scheduling (Non-Preemptive) + SJF to break priority ties
#  Convention: smaller priority number = higher priority
# =====================================================================
#  Parts:
#    Part 1 : Input & Validation        (Member 1)
#    Part 2 : Scheduling Algorithm      (Member 2)
#    Part 3 : Time Calculations         (Member 3)
#    Part 4 : Gantt Chart & Output      (Member 4)
#    Part 5 : Testing & Integration     (Member 5)
#
#  Usage:
#    ./main.sh                 interactive menu
#    ./main.sh --manual        enter processes manually
#    ./main.sh --test          run all built-in test scenarios
#    ./main.sh --test N        run test scenario N (1-5)
#    ./main.sh --help          show help
# =====================================================================

export LC_NUMERIC=C   # make sure decimals use "." in printf/awk

# =====================================================================
# Shared global data (all parts use these exact names)
# =====================================================================
n=0
PID=(); AT=(); BT=(); Priority=()                 # Part 1 outputs
Done=(); Execution_Order=(); Start_Time=(); CT=() # Part 2 outputs
Gantt_Process=(); Gantt_Start=(); Gantt_End=(); g=0
TAT=(); WT=()                                     # Part 3 outputs
sum_wt=0; sum_tat=0; avg_wt=0; avg_tat=0
total_idle=0
test_ok=1
tests_passed=0; tests_failed=0

reset_state()
{
    n=0
    PID=(); AT=(); BT=(); Priority=()
    Done=(); Execution_Order=(); Start_Time=(); CT=()
    Gantt_Process=(); Gantt_Start=(); Gantt_End=(); g=0
    TAT=(); WT=()
    sum_wt=0; sum_tat=0; avg_wt=0; avg_tat=0
    total_idle=0
}


# =====================================================================
# Part 1: Input & Validation
# =====================================================================

# Read one line; stop the program cleanly if the input ends (Ctrl+D)
ask()
{
    local __line
    if ! read -r -p "$1" __line
    then
        echo ""
        echo "Input ended unexpectedly. Exiting."
        exit 1
    fi
    REPLY_VALUE=$__line
}

# read_number "prompt" "error message" minimum_value  -> result in REPLY_VALUE
read_number()
{
    local prompt=$1 err=$2 min=$3
    while true
    do
        ask "$prompt"
        if [[ "$REPLY_VALUE" =~ ^[0-9]+$ ]] && (( 10#$REPLY_VALUE >= min ))
        then
            REPLY_VALUE=$(( 10#$REPLY_VALUE ))
            return
        fi
        echo "$err"
    done
}

# pid_exists count value -> true if value is among the first <count> PIDs
pid_exists()
{
    local j
    for ((j=0; j<$1; j++))
    do
        [[ "${PID[j]}" == "$2" ]] && return 0
    done
    return 1
}

read_input()
{
    reset_state

    echo "===================================="
    echo "       CPU SCHEDULING SIMULATION"
    echo "===================================="
    echo "Please enter the following information for each process:"
    echo "PID, Arrival Time, Burst Time, and Priority."
    echo "(Smaller priority number = higher priority)"
    echo "------------------------------------"

    read_number "Enter number of processes: " \
        "Invalid number! Please enter a positive integer." 1
    n=$REPLY_VALUE

    for ((i=0; i<n; i++))
    do
        echo ""
        echo "========== Process $((i+1)) =========="

        # PID: not empty, no spaces, not "Idle", not duplicated
        while true
        do
            ask "Enter PID: "
            if [[ -z "$REPLY_VALUE" ]]
            then
                echo "PID cannot be empty!"
            elif [[ "$REPLY_VALUE" =~ [[:space:]] ]]
            then
                echo "PID cannot contain spaces!"
            elif [[ "$REPLY_VALUE" == [Ii][Dd][Ll][Ee] ]]
            then
                echo "PID cannot be 'Idle' (reserved for the Gantt Chart)!"
            elif pid_exists "$i" "$REPLY_VALUE"
            then
                echo "PID already exists! Enter another PID."
            else
                break
            fi
        done
        PID[i]=$REPLY_VALUE

        read_number "Enter Arrival Time: " \
            "Invalid Arrival Time! Enter a non-negative integer." 0
        AT[i]=$REPLY_VALUE

        read_number "Enter Burst Time: " \
            "Burst Time must be a positive integer (greater than zero)!" 1
        BT[i]=$REPLY_VALUE

        read_number "Enter Priority: " \
            "Priority must be a positive integer (greater than zero)!" 1
        Priority[i]=$REPLY_VALUE

        echo "Process $((i+1)) added successfully!"
    done

    show_process_info
}

show_process_info()
{
    echo ""
    echo "========== Process Information =========="

    printf "%-10s %-15s %-15s %-10s\n" \
    "PID" "Arrival Time" "Burst Time" "Priority"

    for ((i=0; i<n; i++))
    do
        printf "%-10s %-15s %-15s %-10s\n" \
        "${PID[i]}" "${AT[i]}" "${BT[i]}" "${Priority[i]}"
    done

    echo "=========================================="
}


# =====================================================================
# Part 2: Scheduling Algorithm
# Priority Scheduling (Non-Preemptive) + SJF for ties
# Convention: smaller priority number = higher priority
# =====================================================================
#
# Inputs : n, PID[], AT[], BT[], Priority[]
# Outputs: Execution_Order[], Start_Time[], CT[],
#          Gantt_Process[], Gantt_Start[], Gantt_End[], g
# =====================================================================
schedule()
{
    local current_time=0   # current CPU time
    local completed=0      # number of finished processes
    local selected next_arrival

    g=0
    Done=(); Execution_Order=(); Start_Time=(); CT=()
    Gantt_Process=(); Gantt_Start=(); Gantt_End=()

    # Initialize all processes as not finished
    for ((i=0; i<n; i++))
    do
        Done[i]=0
    done

    # Scheduling loop: repeat until all processes are completed
    while (( completed < n ))
    do
        selected=-1     # index of the chosen process (-1 means none)

        # Find the best available process
        for ((i=0; i<n; i++))
        do
            # Consider only processes that are not finished and have arrived
            if (( Done[i] == 0 && AT[i] <= current_time ))
            then
                # First available process found
                if (( selected == -1 ))
                then
                    selected=$i

                # Higher priority (smaller number) wins
                elif (( Priority[i] < Priority[selected] ))
                then
                    selected=$i

                # Same priority
                elif (( Priority[i] == Priority[selected] ))
                then
                    # SJF: the shorter burst time wins
                    if (( BT[i] < BT[selected] ))
                    then
                        selected=$i

                    # Same burst time: the earlier arrival wins (FCFS)
                    elif (( BT[i] == BT[selected] && AT[i] < AT[selected] ))
                    then
                        selected=$i
                    fi
                fi
            fi
        done

        # No available process: CPU is Idle
        if (( selected == -1 ))
        then
            # Find the earliest arrival time among unfinished processes
            next_arrival=-1

            for ((i=0; i<n; i++))
            do
                if (( Done[i] == 0 ))
                then
                    if (( next_arrival == -1 || AT[i] < next_arrival ))
                    then
                        next_arrival=${AT[i]}
                    fi
                fi
            done

            # Store the Idle block for the Gantt Chart
            Gantt_Process[g]="Idle"
            Gantt_Start[g]=$current_time
            Gantt_End[g]=$next_arrival
            g=$((g + 1))

            # Jump to the next arrival time
            current_time=$next_arrival

        else
            # Store the index of the selected process in the execution order
            Execution_Order[completed]=$selected

            # Store the process start time (using the process index)
            Start_Time[selected]=$current_time

            # Store the start of the Gantt block
            Gantt_Process[g]=${PID[selected]}
            Gantt_Start[g]=$current_time

            # Execute the process until it finishes (non-preemptive)
            current_time=$((current_time + BT[selected]))

            # Store the completion time (using the process index)
            CT[selected]=$current_time

            # Store the end of the Gantt block
            Gantt_End[g]=$current_time
            g=$((g + 1))

            # Mark the process as completed
            Done[selected]=1
            completed=$((completed + 1))
        fi
    done
}


# =====================================================================
# Part 3: Time Calculations
# =====================================================================

calculate()
{
    TAT=(); WT=()
    sum_wt=0
    sum_tat=0

    for ((i=0; i<n; i++))
    do
        # Turnaround Time = Completion Time - Arrival Time
        TAT[i]=$(( CT[i] - AT[i] ))

        # Waiting Time = Turnaround Time - Burst Time
        WT[i]=$(( TAT[i] - BT[i] ))

        sum_wt=$(( sum_wt + WT[i] ))
        sum_tat=$(( sum_tat + TAT[i] ))
    done

    avg_wt=$(awk -v sum="$sum_wt" -v n="$n" \
        'BEGIN { printf "%.2f", sum/n }')

    avg_tat=$(awk -v sum="$sum_tat" -v n="$n" \
        'BEGIN { printf "%.2f", sum/n }')
}

print_time_table()
{
    echo ""
    echo "========== Time Calculations =========="

    printf "%-10s %-10s %-10s %-10s %-10s %-10s\n" \
    "PID" "AT" "BT" "CT" "TAT" "WT"

    for ((k=0; k<n; k++))
    do
        # Get process index from execution order
        i=${Execution_Order[k]}

        printf "%-10s %-10s %-10s %-10s %-10s %-10s\n" \
        "${PID[i]}" "${AT[i]}" "${BT[i]}" \
        "${CT[i]}" "${TAT[i]}" "${WT[i]}"
    done

    echo "=========================================="
    echo "Average Waiting Time    : $avg_wt"
    echo "Average Turnaround Time : $avg_tat"
}


# =====================================================================
# Part 4: Gantt Chart & Output
# =====================================================================

# Execution order as a space-separated string, e.g. "P2 P1 P3"
get_order_string()
{
    local s="" k
    for ((k=0; k<n; k++))
    do
        s+="${PID[${Execution_Order[k]}]} "
    done
    echo "${s% }"
}

print_execution_order()
{
    local s
    s=$(get_order_string)
    echo ""
    echo "Execution Order: ${s// / -> }"
}

# Draw a horizontal border line using the block widths in gw[]
draw_border()
{
    local b
    for ((b=0; b<g; b++))
    do
        printf "+"
        printf '%*s' "${gw[b]}" '' | tr ' ' '-'
    done
    echo "+"
}

display_gantt()
{
    # Check if Gantt data exists
    if (( g <= 0 ))
    then
        echo "Error: No Gantt Chart data available!"
        return 1
    fi

    echo ""
    echo "=============================================="
    echo "              CPU GANTT CHART"
    echo "=============================================="

    # Find the maximum block duration (used for scaling)
    local max_duration=0 duration b name_length width
    for ((b=0; b<g; b++))
    do
        duration=$(( Gantt_End[b] - Gantt_Start[b] ))
        (( duration > max_duration )) && max_duration=$duration
    done

    # Compute the width of every block once
    gw=()
    for ((b=0; b<g; b++))
    do
        duration=$(( Gantt_End[b] - Gantt_Start[b] ))
        width=$(( duration * 20 / max_duration ))
        name_length=${#Gantt_Process[b]}

        (( width > 30 )) && width=30
        (( width < name_length + 2 )) && width=$(( name_length + 2 ))

        gw[b]=$width
    done

    # Top border
    draw_border

    # Process names (centered inside each block)
    local padding remaining
    for ((b=0; b<g; b++))
    do
        name_length=${#Gantt_Process[b]}
        padding=$(( (gw[b] - name_length) / 2 ))
        remaining=$(( gw[b] - padding - name_length ))

        printf "|"
        printf '%*s' "$padding" ''
        printf "%s" "${Gantt_Process[b]}"
        printf '%*s' "$remaining" ''
    done
    echo "|"

    # Bottom border
    draw_border

    # Time labels aligned under the block borders
    for ((b=0; b<g; b++))
    do
        printf "%-*s" $(( gw[b] + 1 )) "${Gantt_Start[b]}"
    done
    echo "${Gantt_End[g-1]}"

    # Block details
    echo ""
    echo "========== Gantt Block Details =========="

    printf "%-12s %-15s %-15s %-12s\n" \
    "Process" "Start Time" "End Time" "Duration"

    total_idle=0
    for ((b=0; b<g; b++))
    do
        duration=$(( Gantt_End[b] - Gantt_Start[b] ))

        printf "%-12s %-15s %-15s %-12s\n" \
        "${Gantt_Process[b]}" "${Gantt_Start[b]}" "${Gantt_End[b]}" "$duration"

        if [[ "${Gantt_Process[b]}" == "Idle" ]]
        then
            total_idle=$(( total_idle + duration ))
        fi
    done

    echo "=========================================="

    local total_time=${Gantt_End[g-1]}
    local utilization
    utilization=$(awk -v idle="$total_idle" -v total="$total_time" \
        'BEGIN { printf "%.2f", (total-idle)*100/total }')

    echo "Total CPU Idle Time : $total_idle"
    echo "Total Time          : $total_time"
    echo "CPU Utilization     : ${utilization}%"
}


# =====================================================================
# Run the full pipeline on the data currently in memory
# =====================================================================
run_pipeline()
{
    schedule
    calculate
    print_execution_order
    display_gantt
    print_time_table
}


# =====================================================================
# Part 5: Testing
# Each scenario: title, expected order, expected avg WT, expected avg TAT,
# expected total idle time, then the processes ("PID AT BT Priority").
# Expected values were calculated by hand.
# =====================================================================

load_data()
{
    local line p a b pr
    reset_state
    for line in "$@"
    do
        read -r p a b pr <<< "$line"
        PID[n]=$p; AT[n]=$a; BT[n]=$b; Priority[n]=$pr
        n=$((n + 1))
    done
}

check_line()
{
    local label=$1 expected=$2 actual=$3
    if [[ "$expected" == "$actual" ]]
    then
        printf "  %-22s expected: %-12s actual: %-12s [PASS]\n" \
            "$label" "$expected" "$actual"
    else
        printf "  %-22s expected: %-12s actual: %-12s [FAIL]\n" \
            "$label" "$expected" "$actual"
        test_ok=0
    fi
}

run_test()
{
    local title=$1 exp_order=$2 exp_wt=$3 exp_tat=$4 exp_idle=$5
    shift 5

    echo ""
    echo "################################################################"
    echo "# $title"
    echo "################################################################"

    load_data "$@"
    show_process_info
    run_pipeline

    echo ""
    echo "---------- Verification (expected vs actual) ----------"
    test_ok=1
    check_line "Execution order"    "$exp_order" "$(get_order_string)"
    check_line "Average WT"         "$exp_wt"    "$avg_wt"
    check_line "Average TAT"        "$exp_tat"   "$avg_tat"
    check_line "Total idle time"    "$exp_idle"  "$total_idle"

    if (( test_ok == 1 ))
    then
        echo "  Result: PASSED"
        tests_passed=$(( tests_passed + 1 ))
    else
        echo "  Result: FAILED"
        tests_failed=$(( tests_failed + 1 ))
    fi
}

run_scenario()
{
    case "$1" in
    1)
        run_test "Test 1: All processes arrive at time 0" \
            "P2 P1 P3" "3.67" "7.67" "0" \
            "P1 0 5 2" "P2 0 3 1" "P3 0 4 3"
        ;;
    2)
        run_test "Test 2: Different arrival times" \
            "P1 P2 P3" "3.67" "7.67" "0" \
            "P1 0 6 2" "P2 2 4 1" "P3 3 2 3"
        ;;
    3)
        run_test "Test 3: Different arrival times with CPU Idle Time" \
            "P1 P2" "0.00" "2.50" "5" \
            "P1 2 3 1" "P2 8 2 2"
        ;;
    4)
        run_test "Test 4: Equal priorities (SJF tie-break)" \
            "P2 P3 P1" "3.67" "9.00" "0" \
            "P1 0 8 1" "P2 0 3 1" "P3 0 5 1"
        ;;
    5)
        run_test "Test 5: Mixed - priorities, SJF tie-break and Idle Time" \
            "P1 P3 P2 P4" "1.00" "3.00" "4" \
            "P1 0 3 2" "P2 1 2 1" "P3 2 1 1" "P4 10 2 3"
        ;;
    *)
        echo "Unknown scenario: $1 (choose 1-5)"
        return 1
        ;;
    esac
}

run_all_tests()
{
    tests_passed=0
    tests_failed=0

    for s in 1 2 3 4 5
    do
        run_scenario "$s"
    done

    echo ""
    echo "================================================================"
    echo "  TEST SUMMARY: $tests_passed passed, $tests_failed failed (total 5)"
    echo "================================================================"

    (( tests_failed == 0 ))
}


# =====================================================================
# Main
# =====================================================================

usage()
{
    echo "Usage: $0 [option]"
    echo "  (no option)    interactive menu"
    echo "  --manual       enter processes manually"
    echo "  --test         run all built-in test scenarios"
    echo "  --test N       run built-in test scenario N (1-5)"
    echo "  --help         show this help"
}

main_menu()
{
    local choice s
    while true
    do
        echo ""
        echo "===================================="
        echo "       CPU SCHEDULING SIMULATION"
        echo "  Priority Scheduling + SJF (tie-break)"
        echo "===================================="
        echo "  1) Enter processes manually"
        echo "  2) Run all test scenarios"
        echo "  3) Run one test scenario"
        echo "  4) Exit"
        echo "------------------------------------"

        read -r -p "Choose an option [1-4]: " choice || { echo ""; exit 0; }

        case "$choice" in
            1) read_input; run_pipeline ;;
            2) run_all_tests ;;
            3)
                read -r -p "Scenario number [1-5]: " s || { echo ""; exit 0; }
                if [[ "$s" =~ ^[1-5]$ ]]
                then
                    run_scenario "$s"
                else
                    echo "Invalid scenario number!"
                fi
                ;;
            4) echo "Goodbye!"; exit 0 ;;
            *) echo "Invalid option! Choose 1, 2, 3 or 4." ;;
        esac
    done
}

case "$1" in
    "")         main_menu ;;
    --manual)   read_input; run_pipeline ;;
    --test)
        if [[ -n "$2" ]]
        then
            run_scenario "$2"
        else
            run_all_tests
            exit $?
        fi
        ;;
    -h|--help)  usage ;;
    *)          usage; exit 1 ;;
esac
