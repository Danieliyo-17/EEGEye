module EEGEye

# Write your package code here.
using CSV
using DataFrames
using Statistics

export load_eeg, validate_eeg, find_spikes, EEG_CHANNELS
export eye_state_counts, duration_seconds, count_state_changes, channel_stats, print_summary

include("load.jl")
include("validate.jl")
include("stats.jl")

end
