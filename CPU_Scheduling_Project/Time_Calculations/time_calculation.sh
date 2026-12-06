# =====================================================
# Part 3: Time Calculations
# =====================================================

# Arrays for calculated times
declare -a TAT
declare -a WT

# Variables for total times
sum_wt=0
sum_tat=0

# Calculate TAT and WT for each process
for ((i=0; i<n; i++))
do
    # Turnaround Time = Completion Time - Arrival Time
    TAT[i]=$(( CT[i] - AT[i] ))

    # Waiting Time = Turnaround Time - Burst Time
    WT[i]=$(( TAT[i] - BT[i] ))

    # Calculate total times
    sum_wt=$(( sum_wt + WT[i] ))
    sum_tat=$(( sum_tat + TAT[i] ))
done

# Calculate average times
avg_wt=$(awk -v sum="$sum_wt" -v n="$n" \
    'BEGIN { printf "%.2f", sum/n }')

avg_tat=$(awk -v sum="$sum_tat" -v n="$n" \
    'BEGIN { printf "%.2f", sum/n }')

# Display results in execution order
echo ""
echo "========== Time Calculations =========="

# Display table headers
printf "%-10s %-10s %-10s %-10s %-10s %-10s\n" \
"PID" "AT" "BT" "CT" "TAT" "WT"

# Display process data
for ((k=0; k<n; k++))
do
    # Get process index from execution order
    i=${Execution_Order[k]}

    printf "%-10s %-10s %-10s %-10s %-10s %-10s\n" \
    "${PID[i]}" "${AT[i]}" "${BT[i]}" \
    "${CT[i]}" "${TAT[i]}" "${WT[i]}"
done

echo "=========================================="

# Display averages
echo "Average Waiting Time: $avg_wt"
echo "Average Turnaround Time: $avg_tat"
