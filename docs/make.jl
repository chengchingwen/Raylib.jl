using Raylib
using Documenter

DocMeta.setdocmeta!(Raylib, :DocTestSetup, :(using Raylib); recursive=true)

makedocs(;
    modules=[Raylib],
    authors="chengchingwen <adgjl5645@hotmail.com> and contributors",
    repo="https://github.com/chengchingwen/Raylib.jl/blob/{commit}{path}#{line}",
    sitename="Raylib.jl",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        canonical="https://chengchingwen.github.io/Raylib.jl",
        assets=String[],
        # raylib 6.0 has ~600 functions (up from ~487 in 4.0), pushing the @autodocs
        # page well past Documenter's default 200KiB hard cap.
        size_threshold_ignore=["bindings.md"],
    ),
    pages=[
        "Home" => "index.md",
        "Bindings" => "bindings.md",
    ],
)

deploydocs(;
    repo="github.com/chengchingwen/Raylib.jl",
    devbranch="main",
)
