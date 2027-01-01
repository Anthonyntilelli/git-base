#!/usr/bin/env bash
################ Script metadata ###############################################
#: Title        : 
#: Author       : Anthony Tilelli
#: Description  : 
#: Requirements : BASH 4.0+
#: Env Variables:
#:              : `DEBUG` set this to 1,yes or true to enable debug mode
#:              : `LOG_FILE` set this to control Log output
#: Version      : Major.minor.patch (https://semver.org/)
#: ExitCodes    : (reserved https://www.tldp.org/LDP/abs/html/exitcodes.html)
#:              : 0 "Success"
#:              : 1 General Failure (varied message)
#:              : 3 Bash-4.0+ is required to run this script
#:              : 4 Error on the pre_flight_checks function
#:              : 5 Error on the parse_arg function
################ Script metadata ###############################################

# Strict mode
# http://redsymbol.net/articles/unofficial-bash-strict-mode/
# https://disconnected.systems/blog/another-bash-strict-mode/
set -euo pipefail
IFS=$'\n\t'

# Bash version check
if (( BASH_VERSINFO[0] < 4 )); then
  printf 'Bash 4.0+ is required.\n' >&2
  exit 3
fi

# GLOBALS
declare debug_active="no"
declare log_destination="/dev/null"
WORKING_DIRECTORY="$(mktemp -d)"
readonly WORKING_DIRECTORY

# Example varibles in parse arg
declare example_a="false"
declare example_b=""
declare example_f=""

# Traps
# shellcheck disable=SC2317
function error_trap() {
  local rc="$?"
  local command="${0}"
  echo "${command}: Error on line ${LINENO}: ${BASH_COMMAND}" >&2
  if [[ "${debug_active}" != "yes" ]]; then
    echo "${command}: Error on line ${LINENO}: ${BASH_COMMAND}" >> "${log_destination:-/dev/null}"
  fi
  exit "$rc"
}
trap error_trap ERR

# shellcheck disable=SC2317
function cleanup_trap() {
  #@ DESCRIPTION:  Cleans up temp directory used in trap
  #@ USAGE:  `trap cleanup_trap EXIT`
  # No cleanup on debug
  if [[ "${debug_active}" != "yes" ]]; then
    if [[ -n "${WORKING_DIRECTORY:-}" ]]; then
      rm -rf -- "${WORKING_DIRECTORY}"
    fi
  fi
}
trap cleanup_trap EXIT 

# Function
function init() {
  #@ DESCRIPTION:  Sets debug and logs settings
  #@ USAGE:  init

  # Enable xtrace if the DEBUG environment variable is set
  if [[ ${DEBUG-UNSET} =~ ^(1|yes|true)$ ]]; then
    set -o xtrace       # Trace the execution of the script (debug)
    log_destination="/proc/self/fd/1"   # stdout
    debug_active="yes"
  else
    log_destination="$(realpath -- "${LOG_FILE:-/dev/null}")"
    if [ "$log_destination" != "/dev/null" ]; then
      if [ -d "$log_destination" ]; then
        die 5 "$log_destination is a directory."
      fi
      # Don't want to overwrite existing file.
      if [ -e "$log_destination" ]; then
        die 5  "$log_destination file already exists."
      fi
      local dir # SC2155
      dir="$(dirname -- "$log_destination")"

      # Creates directory if it does not exist
      if [ -n "$dir" ] && [ "$dir" != "." ]; then
        mkdir -p -- "$dir"
      fi

      # create the file if it doesn't exist
      : > "$log_destination" 2>/dev/null || { die 7 "Cannot create output: $log_destination"; }
    fi
  fi
  echo "Starting $0 on $(date)" >> "$log_destination"
}

function die() {
  #@ DESCRIPTION:  prints error-message and exits script
  #@ USAGE:  die ERRORCODE ERROR_MESSAGE or die

  local -r ERRORCODE="${1:-1}"
  local -r ERROR_MESSAGE="${2:-"No \"ERROR_MESSAGE\" provided"}"
  local -r TIMESTAMP="$(date)"
  printf "FATAL %d: %s: %s\\n" "$ERRORCODE" "$TIMESTAMP" "$ERROR_MESSAGE" >&2
  [[ "$debug_active" == "yes" ]] && printf "FATAL %d: %s: %s\\n" "$ERRORCODE" "$TIMESTAMP" "$ERROR_MESSAGE" >> "${log_destination:-/dev/null}"
  exit "$ERRORCODE"
}

function output() {
  #@ DESCRIPTION:  prints message
  #@ USAGE:  output <MESSAGE>

  local -r MESSAGE="${1:-"No \"MESSAGE\" provided"}"
  local -r TIMESTAMP="$(date)"
  printf "%s: (%s)\\n" "$MESSAGE" "$TIMESTAMP"
  [[ "$debug_active" == "yes" ]] && printf "%s: (%s)\\n" "$MESSAGE" "$TIMESTAMP" >> "${log_destination:-/dev/null}"
  return 0
}

function warn() {
  #@ DESCRIPTION:  prints message to stderr
  #@ USAGE:  warn <MESSAGE>

  local -r MESSAGE="${1:-"No \"MESSAGE\" provided"}"
  local -r TIMESTAMP="$(date)"
  printf "WARNING: %s (%s)\\n" "$MESSAGE" "$TIMESTAMP" >&2
  [[ "$debug_active" == "yes" ]] && printf "WARNING: %s (%s)\\n" "$MESSAGE" "$TIMESTAMP" >> "${log_destination:-/dev/null}"
  return 0

}

# shellcheck disable=SC2317
function trim() {
  #@ SOURCE: https://stackoverflow.com/questions/369758/how-to-trim-whitespace-from-a-bash-variable
  #@ DESCRIPTION:  Removes leading and trailling spaces
  #@ USAGE:  trim <string>

  local trimmed="$1"

  # Strip leading spaces.
  while [[ $trimmed == ' '* ]]; do
      trimmed="${trimmed## }"
  done
  # Strip trailing spaces.
  while [[ $trimmed == *' ' ]]; do
      trimmed="${trimmed%% }"
  done

  echo "$trimmed"
}

# FIXME:  Update usage for script 
function usage() {
  #@ DESCRIPTION:  Prints usage information
  #@ USAGE:  usage

  cat << EOF
Add script description here
Usage:
     -h          Displays this help
     -a          Example of arg with no variable
     -b <text>   Example of arg with variable
     -f <file>   Example of arg for file (required)
EOF
return 0
}

# FIXME: Update to mach usage and actual args expected
function parse_args() {
  #@ DESCRIPTION: Parsed args used in the script
  #@ USAGE: parse_args "$@"

  if [ "$#" == "0" ]; then
    usage
    exit 0
  fi

  while getopts "hab:f:" flag; do
    case "${flag}" in
      h)
        usage
        exit 0
        ;;
      a)
        example_a=true
        ;;
      b)
        example_b="${OPTARG}"
        ;;
      f)
        example_f="$(realpath -- "${OPTARG}")"
        if [ ! -s "$example_f" ] || [ ! -r "$example_f" ]; then
          die 5 "$example_f file is empty or not readable"
        fi
        ;;
      \?)
        # Error In parsing
        exit 5
        ;;
    esac
  done

  # Checking for left over args
  shift $((OPTIND - 1))

  # now, "$@" are leftovers
  if (( $# > 0 )); then
    die 5 "Unexpected argument(s): $*"
  fi

  # Check args are set
  if [[ -z "${example_f}" ]]; then
    die 5 "example_f file is not set"
  fi

  return 0
}

function pre_flight_checks() {
  #@ DESCRIPTION: Check if needed CLI commands are in place.
  #@ USAGE: pre_flight_checks

  local required_commands=(realpath)

  for cmd in "${required_commands[@]}"; do
    if ! command -v "$cmd" &>/dev/null; then
      die 4 "$cmd is missing. Install it, then run this tool again."
    fi
  done

  return 0
}


init
pre_flight_checks
parse_args "$@"
output "Debug active is set to $debug_active"
output "log_destination is set to $log_destination"
output "Example A flag is set to $example_a"
output "Exampe_f is set to $example_f"
warn "Example b flag is set to $example_b"

exit 0
