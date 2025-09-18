using StaticArrays
using StructTypes
using Rotations
export geometry_type, TargetShape, Spherical, Rectangular, Circular
export surface_area
export PhotonTarget, PixelatedTarget, SphericalMultiPMTTarget, get_pmt_count
export HomogeneousTarget
export SphericalHomogeneousTarget
export get_pmt_positions

export DummyTarget, DummyShape
export cross_section
export Detector, UnstructuredDetector, LineDetector
export get_detector_modules, get_detector_medium, get_detector_lines
export get_detector_pmts



"""
    TargetShape
Base type for photon target shapes.
"""
abstract type TargetShape end

"""
surface_area(::TargetShape)
    Return the surface area of the target shape.
"""
surface_area(::TargetShape) = error("Not implemented")
cross_section(::TargetShape, direction) = error("Not implemented")

"""
    DummyShape{T <: Real} <: TargetShape

Dummy target shape, used to define a position.

### Fields
- `position` - Shape position
"""
struct DummyShape{T <: Real} <: TargetShape
    position::SVector{3, T}
end


"""
    Spherical{T <: Real} <: TargetShape

Spherical target shape

### Fields
- `position` - center point of the sphere (in m)
- `radius` - sphere radius (in m)
"""
struct Spherical{T <: Real} <: TargetShape
    position::SVector{3, T}
    radius::T
end

surface_area(s::Spherical) = 4*π*s.radius^2
cross_section(s::Spherical, direction) = π*s.radius^2

StructTypes.StructType(::Type{<:Spherical}) = StructTypes.Struct()

"""
    Rectangular{T <: Real} <: TargetShape

Rectangular target shape. 
*CAUTION*: The orientation is currently always e_z

### Fields
- `position` - center point of the rectangle (in m)
- `length_x` - length in x direction (in m)
- `length_y` - length in y direction (in m)
"""
struct Rectangular{T <: Real} <: TargetShape
    position::SVector{3, T}
    length_x::T
    length_y::T
end

surface_area(s::Rectangular) = s.length_x * s.length_y

StructTypes.StructType(::Type{<:Rectangular}) = StructTypes.Struct()

"""
    Circular{T <: Real} <: TargetShape

Circular target shape. 
*CAUTION*: The orientation is currently always e_z

### Fields
- `position` - center point of the rectangle (in m)
- `radius` - circle radius (in m)
"""
struct Circular{T <: Real} <: TargetShape 
    position::SVector{3,T}
    radius::T
end

surface_area(s::Circular) = π * s.radius^2

StructTypes.StructType(::Type{<:Circular}) = StructTypes.Struct()

function Base.convert(::Type{Spherical{T}}, x::Spherical) where {T}
    return Spherical(T.(x.position), T(x.radius))
end

function Base.convert(::Type{Rectangular{T}}, x::Rectangular) where {T}
    return Rectangular(T.(x.position), T(x.length_x), T(x.length_y))
end

function Base.convert(::Type{Circular{T}}, x::Circular) where {T}
    return Circular(T.(x.position), T(x.radius))
end



abstract type PhotonTarget{TS<:TargetShape} end

geometry_type(::PhotonTarget{TS}) where {TS <:TargetShape} = TS


abstract type PixelatedTarget{TS<:TargetShape} <: PhotonTarget{TS} end

struct DummyTarget{TS<:TargetShape} <: PhotonTarget{TS}
    shape::TS
    module_id::UInt16
end

function DummyTarget(position::SVector{3, T}, module_id::Integer) where {T <: Real}
    return DummyTarget(DummyShape(position), UInt16(module_id))
end


"""
    struct HomogeneousTarget{TS <: TargetShape} <: PhotonTarget{TS}

A struct representing a homogeneous target.

# Fields
- `shape::TS`: The shape of the target.
- `active_area::Float64`: The active area of the target.
- `module_id::UInt16`: The module ID of the target.

"""
struct HomogeneousTarget{TS <: TargetShape} <: PhotonTarget{TS}
    shape::TS
    active_area::Float64
    module_id::UInt16
end

StructTypes.StructType(::Type{<:HomogeneousTarget}) = StructTypes.Struct()


"""
    struct SphericalHomogeneousTarget{T} <: PhotonTarget{Spherical{T}}

A struct representing a spherical homogeneous target.

# Fields
- `shape::Spherical{T}`: The shape of the target.
- `active_area::Float64`: The active area of the target.
- `module_id::UInt16`: The module ID of the target.

"""
struct SphericalHomogeneousTarget{T} <: PhotonTarget{Spherical{T}}
    shape::Spherical{T}
    active_area::Float64
    module_id::Int32
end

StructTypes.StructType(::Type{<:SphericalHomogeneousTarget}) = StructTypes.Struct()

"""
    struct SphericalMultiPMTTarget{N,L,T,I} <: PixelatedTarget{Spherical{T}}

A struct representing a spherical multi-PMT target.

# Fields
- `shape::Spherical{T}`: The shape of the target.
- `pmt_area::Float64`: The area of each PMT.
- `pmt_coordinates::SMatrix{2,N,Float64,L}`: The coordinates of the PMTs.
- `wl_acceptance::I`: The wavelength acceptance of the target.
- `module_id::UInt16`: The ID of the module.

"""
struct SphericalMultiPMTTarget{N,L,T,I} <: PixelatedTarget{Spherical{T}}
    shape::Spherical{T}
    pmt_area::Float64
    pmt_coordinates::SMatrix{2,N,Float32,L}
    wl_acceptance::I
    module_id::UInt16
end

StructTypes.StructType(::Type{<:SphericalMultiPMTTarget}) = StructTypes.Struct()

get_pmt_count(::HomogeneousTarget) = 1
get_pmt_count(::SphericalMultiPMTTarget{N,L}) where {N,L} = N
get_pmt_count(::Type{SphericalMultiPMTTarget{N,L}}) where {N,L} = N

"""
    get_pmt_positions(target, orientation)

Compute the positions of the photomultiplier tubes (PMTs) in a pixelated target.

# Arguments
- `target`: A `PixelatedTarget` object representing the pixelated target.
- `orientation`: A `Rotation{3,<:Real}` object representing the orientation of the target.

# Returns
An array of `SVector{3, eltype(target.pmt_coordinates)}` representing the positions of the PMTs.

"""
function get_pmt_positions(
    target::PixelatedTarget,
    orientation::Rotation{3,<:Real})

    pmt_positions::Vector{SVector{3,eltype(target.pmt_coordinates)}} = [
        orientation * sph_to_cart(det_θ, det_ϕ)
        for (det_θ, det_ϕ) in eachcol(target.pmt_coordinates)
    ]

    return pmt_positions
end
