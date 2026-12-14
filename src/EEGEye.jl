module EEGEye

# Write your package code here.
using DataFrames
using Statistics

export load_eeg, validate_eeg, find_spikes, EEG_CHANNELS
export eye_state_counts, dataset_summary, channel_stats, DEFAULT_FS

include("load.jl")
include("validate.jl")
include("stats.jl")

end
