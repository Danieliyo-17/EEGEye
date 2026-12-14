using EEGEye
using DataFrames
using Test

# A tiny fake dataset: 10 samples, all 14 channels with values 4001..4010,
# and labels with two blocks of "open" around one block of "closed".
function fake_eeg()
    df = DataFrame([ch => 4000.0 .+ (1:10) for ch in EEG_CHANNELS])
    df.eyeDetection = [0, 0, 0, 1, 1, 1, 1, 0, 0, 0]
    return df
end

# Write a DataFrame to an ARFF file with the same layout as the real one.
function write_arff(path, df)
    open(path, "w") do io
        println(io, "% tiny test file")
        println(io, "@RELATION test")
        for ch in EEG_CHANNELS
            println(io, "@ATTRIBUTE $ch NUMERIC")
        end
        println(io, "@ATTRIBUTE eyeDetection {0,1}")
        println(io)
        println(io, "@DATA")
        for row in eachrow(df)
            println(io, join(collect(row), ","))
        end
    end
end

@testset "EEGEye.jl" begin
    df = fake_eeg()

    @testset "load_eeg" begin
        path = tempname() * ".arff"
        write_arff(path, df)
        loaded = load_eeg(path)
        @test size(loaded) == (10, 15)
        @test names(loaded) == vcat(EEG_CHANNELS, "eyeDetection")
        @test loaded.AF3 == df.AF3
        @test loaded.eyeDetection == df.eyeDetection
        @test eltype(loaded.eyeDetection) == Int
        @test_throws ArgumentError load_eeg("does_not_exist.arff")
        rm(path)
    end

    @testset "validate_eeg" begin
        report = validate_eeg(df)
        @test report.n_rows == 10
        @test isempty(report.spike_rows)

        bad = copy(df); bad.eyeDetection[1] = 2          # label that is not 0/1
        @test_throws ArgumentError validate_eeg(bad)

        bad = select(df, Not("AF3"))                     # a channel is missing
        @test_throws ArgumentError validate_eeg(bad)

        bad = copy(df); bad.F7[3] = NaN                  # a missing value
        @test_throws ArgumentError validate_eeg(bad)

        spiky = copy(df); spiky.AF3[5] = 100_000.0       # one huge spike
        @test find_spikes(spiky) == [5]
        @test validate_eeg(spiky).spike_rows == [5]
    end

    @testset "statistics" begin
        @test eye_state_counts(df) == (open = 6, closed = 4)

        s = dataset_summary(df; fs = 2)                  # 10 samples at 2 Hz = 5 s
        @test s.n_samples == 10
        @test s.fraction_closed == 0.4
        @test s.duration_s == 5.0
        @test s.n_state_changes == 2

        cs = channel_stats(df)
        @test nrow(cs) == 14
        @test cs.mean[1] == 4005.5                       # mean of 4001..4010
        @test channel_stats(df; exclude_rows = [10]).max[1] == 4009.0
    end
end