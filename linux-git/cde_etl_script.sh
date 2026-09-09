#!/bin/bash

# ==============================================================================
# COMPANY: CoreDataEngineers
# DESCRIPTION: Daily Automated ETL Pipeline for Financial Dataset
# ==============================================================================

# 1. INITIALIZE LOGGING FORMAT
# Creates a distinct log name using the execution date/time (e.g., etl_run_20260909_200500.log)
EXEC_DATE=$(date +"%Y%m%d_%H%M%S")
LOG_DIR="Logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/etl_run_${EXEC_DATE}.log"

# Function to write clean, timestamped logs
log_message() {
    local MESSAGE="$1"
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] $MESSAGE" | tee -a "$LOG_FILE"
}

log_message "=== STARTING CORE DATA ENGINEERS ETL PIPELINE ==="

# 2. DEFINE ENVIRONMENT VARIABLES & DIRECTORIES
# The URL path requested by your manager
export DATA_URL="https://www.stats.govt.nz/assets/Uploads/Annual-enterprise-survey/Annual-enterprise-survey-2023-financial-year-provisional/Download-data/annual-enterprise-survey-2023-financial-year-provisional.csv"

RAW_DIR="raw"
TRANSFORMED_DIR="Transformed"
GOLD_DIR="Gold"

# 3. EXTRACTION PHASE
log_message "[START] Extract Phase: Downloading raw data."

mkdir -p "$RAW_DIR"
# Download using curl; silences progress bar but logs errors
curl -sS "$DATA_URL" -o "$RAW_DIR/raw_data.csv"

# Verify Extraction
if [ -f "$RAW_DIR/raw_data.csv" ] && [ -s "$RAW_DIR/raw_data.csv" ]; then
    log_message "[SUCCESS] Extract Phase complete. File verified in '$RAW_DIR/' folder."
else
    log_message "[CRITICAL ERROR] Extract Phase failed. File missing or empty."
    exit 1
fi
log_message "[END] Extract Phase."


# 4. TRANSFORMATION PHASE
log_message "[START] Transform Phase: Modifying schema and filtering columns."

mkdir -p "$TRANSFORMED_DIR"
INPUT_CSV="$RAW_DIR/raw_data.csv"
OUTPUT_CSV="$TRANSFORMED_DIR/2023_year_finance.csv"

# Pure Bash/Awk Processing:
# - Replaces the header "Variable_code" with "variable_code"
# - Isolates columns: year, Value, Units, variable_code
awk -F',' '
BEGIN { OFS="," }
NR==1 {
    # Dynamically find the indexes of the required columns
    for(i=1; i<=NF; i++) {
        if($i=="year") col_year=i;
        if($i=="Value") col_value=i;
        if($i=="Units") col_units=i;
        if($i=="Variable_code") col_vcode=i;
    }
    # Output renamed header row
    print "year", "Value", "Units", "variable_code"
    next
}
{
    # Output matching data lines dynamically mapped to their headers
    print $col_year, $col_value, $col_units, $col_vcode
}' "$INPUT_CSV" > "$OUTPUT_CSV"

# Verify Transformation
if [ -f "$OUTPUT_CSV" ]; then
    log_message "[SUCCESS] Transform Phase complete. '2023_year_finance.csv' generated in '$TRANSFORMED_DIR/'."
else
    log_message "[CRITICAL ERROR] Transform Phase failed. Transformed target file not found."
    exit 1
fi
log_message "[END] Transform Phase."


# 5. LOADING PHASE
log_message "[START] Load Phase: Archiving data asset to production tier."

mkdir -p "$GOLD_DIR"
cp "$OUTPUT_CSV" "$GOLD_DIR/"

# Verify Load
if [ -f "$GOLD_DIR/2023_year_finance.csv" ]; then
    log_message "[SUCCESS] Load Phase complete. Certified data safely written into '$GOLD_DIR/' folder."
else
    log_message "[CRITICAL ERROR] Load Phase failed. File transfer to production tier failed."
    exit 1
fi
log_message "[END] Load Phase."

log_message "=== ETL PIPELINE EXECUTION COMPLETED SUCCESSFULLY ==="
