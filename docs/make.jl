using EEGEye
using Documenter

DocMeta.setdocmeta!(EEGEye, :DocTestSetup, :(using EEGEye); recursive=true)

makedocs(;
    modules=[EEGEye],
    authors=" Oscar Nagl Hernandez <oscar.nagl.hernandez@campus.tu-berlin.de>,  Martin Poza Tejedor  <poza.tejedor@campus.tu-berlin.de>,  Miguel Rodriguez Sendin <rodriguez.sendin@campus.tu-berlin.de>,  Daniel Yanez Aguilera <d.yanez.aguilera@campus.tu-berlin.de>",
    sitename="EEGEye.jl",
    format=Documenter.HTML(;
        canonical="https://Danieliyo-17.github.io/EEGEye.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/Danieliyo-17/EEGEye.jl",
    devbranch="main",
)
