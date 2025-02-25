using NeutrinoTelescopeBase
using Documenter

DocMeta.setdocmeta!(NeutrinoTelescopeBase, :DocTestSetup, :(using NeutrinoTelescopeBase); recursive=true)

makedocs(;
    modules=[NeutrinoTelescopeBase],
    authors="Christian Haack <chr.hck@gmail.com>",
    sitename="NeutrinoTelescopeBase.jl",
    format=Documenter.HTML(;
        canonical="https://chrhck.github.io/NeutrinoTelescopeBase.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/chrhck/NeutrinoTelescopeBase.jl",
    devbranch="main",
)
