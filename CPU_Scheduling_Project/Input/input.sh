
#!/bin/bash

echo "===================================="
echo "       CPU SCHEDULING SIMULATION"
echo "===================================="
echo "Please enter the following information for each process:"
echo "PID, Arrival Time, Burst Time, and Priority."
echo "------------------------------------"

# Number of processes
read -p "Enter number of processes: " n

while ! [[ "$n" =~ ^[0-9]+$ ]] || (( n <= 0 ))
do
    echo "Invalid number! Please enter a positive integer."
    read -p "Enter number of processes: " n
done

# Arrays
declare -a PID AT BT Priority

# Input processes
for ((i=0; i<n; i++))
do
    echo ""
    echo "========== Process $((i+1)) =========="

    # PID
    read -p "Enter PID: " PID[i]

    while [[ -z "${PID[i]}" ]]
    do
        echo "PID cannot be empty!"
        read -p "Enter PID: " PID[i]
    done

    # Check duplicate PID
    for ((j=0; j<i; j++))
    do
        while [[ "${PID[i]}" == "${PID[j]}" ]]
        do
            echo "PID already exists! Enter another PID."
            read -p "Enter PID: " PID[i]
        done
    done

    # Arrival Time
    read -p "Enter Arrival Time: " AT[i]

    while ! [[ "${AT[i]}" =~ ^[0-9]+$ ]]
    do
        echo "Invalid Arrival Time! Enter a non-negative integer."
        read -p "Enter Arrival Time: " AT[i]
    done

    # Burst Time
    read -p "Enter Burst Time: " BT[i]

    while ! [[ "${BT[i]}" =~ ^[0-9]+$ ]] || (( BT[i] <= 0 ))
    do
        echo "Burst Time must be greater than zero!"
        read -p "Enter Burst Time: " BT[i]
    done

    # Priority
    read -p "Enter Priority: " Priority[i]

    while ! [[ "${Priority[i]}" =~ ^[0-9]+$ ]] || (( Priority[i] <= 0 ))
    do
        echo "Priority must be greater than zero!"
        read -p "Enter Priority: " Priority[i]
    done

    echo "Process $((i+1)) added successfully!"
done

# Display process information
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
echo "All process data has been entered successfully!"
