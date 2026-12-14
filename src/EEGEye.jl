module EEGEye

# Write your package code here.
using DataFrames
using Statistics

export load_eeg, validate_eeg, find_spikes, EEG_CHANNELS

include("load.jl")
include("validate.jl")

end
