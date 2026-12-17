# EEGEye.jl

Classify eye state (open vs. closed) from EEG recordings in Julia.
Project of Group A for the Julia Machine Learning course (JuML), TU Berlin, WiSe 26/27.

**Current status (Milestone 1):** loading, validation and basic statistics of the
UCI EEG Eye State dataset. Preprocessing and classification will follow.

## Installation

```julia
using Pkg
Pkg.add(url = "https://github.com/Danieliyo-17/EEGEye")
```

For development, clone the repository and run `julia --project=.` inside it,
then `using Pkg; Pkg.instantiate()`.

## Getting the data

The dataset is not stored in this repository. Download it from the
[UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/264/eeg+eye+state)
and unzip it into a folder called `data`.

Windows (PowerShell):

```powershell
mkdir data
Invoke-WebRequest -Uri "https://archive.ics.uci.edu/static/public/264/eeg+eye+state.zip" -OutFile data\eeg.zip
Expand-Archive data\eeg.zip -DestinationPath data
```

macOS / Linux:

```bash
mkdir -p data
curl -L -o data/eeg.zip "https://archive.ics.uci.edu/static/public/264/eeg+eye+state.zip"
unzip data/eeg.zip -d data
```

You should now have `data/EEG Eye State.arff`.

## Getting started

Start Julia in the folder that contains `data/`, so that the relative path below works.

```julia
using EEGEye

# 1. Load the data: 14 980 samples, 14 EEG channels + label column `eyeDetection`
df = load_eeg(joinpath("data", "EEG Eye State.arff"))

# 2. Validate it: stops with an error if the data is unusable,
#    otherwise returns the rows with extreme spikes
spikes = validate_eeg(df)    # [899, 10387, 11510, 13180]

# 3. Basic statistics
eye_state_counts(df)         # (open = 8257, closed = 6723)
print_summary(df)            # samples, open/closed, duration, state changes
channel_stats(df; exclude_rows=spikes)   # mean, std, min, max per channel
```

Labels: `0` = eyes open, `1` = eyes closed. The recording is sampled at 128 Hz,
so 14 980 samples ≈ 117 seconds.

| Function | What it does |
|---|---|
| `load_eeg(path)` | Reads the ARFF file into a `DataFrame` |
| `validate_eeg(df)` | Checks columns, missing values and labels; returns the spike rows |
| `find_spikes(df; threshold=20)` | Rows where a channel is more than `threshold` MADs from its median |
| `eye_state_counts(df)` | Number of open-eye and closed-eye samples |
| `duration_seconds(df; fs=128)` | Length of the recording in seconds |
| `count_state_changes(df)` | How often the eye state switches |
| `channel_stats(df; exclude_rows)` | Mean, standard deviation, min and max of each channel |
| `print_summary(df)` | Prints an overview of the dataset |

## Running the tests

```julia
using Pkg
Pkg.test()
```

The tests use a small synthetic dataset, so the real data is not needed to run them.

## Dataset

Roesler, O. (2013). *EEG Eye State*. UCI Machine Learning Repository.
https://doi.org/10.24432/C57G7J

One continuous recording (~117 s) with an Emotiv EEG Neuroheadset; eye state was
labelled manually from video.

## Acknowledgements

- Packages used: [DataFrames.jl](https://github.com/JuliaData/DataFrames.jl), Statistics (Julia standard library), [CSV.jl](https://github.com/JuliaData/CSV.jl).
- Parts of the code were developed with the help of an AI assistant (Claude, Anthropic).
  All code was reviewed, tested and is understood by the team.

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://Danieliyo-17.github.io/EEGEye.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://Danieliyo-17.github.io/EEGEye.jl/dev/)
[![Build Status](https://github.com/Danieliyo-17/EEGEye.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/Danieliyo-17/EEGEye.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/Danieliyo-17/EEGEye.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/Danieliyo-17/EEGEye.jl)
