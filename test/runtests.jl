using Test
using NeutrinoTelescopeBase
using StaticArrays
using Rotations
using LinearAlgebra

include("aqua.jl")

@testset "Photon Targets" begin

    # Test for Spherical shape
    @testset "Spherical Shape" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        radius = 1.0
        spherical = Spherical(pos, radius)
        @test surface_area(spherical) ≈ 4 * π * radius^2
        @test cross_section(spherical, SVector{3, Float64}(1.0, 0.0, 0.0)) ≈ π * radius^2
    end

    # Test for Rectangular shape
    @testset "Rectangular Shape" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        length_x = 2.0
        length_y = 3.0
        rectangular = Rectangular(pos, length_x, length_y)
        @test surface_area(rectangular) ≈ length_x * length_y
    end

    # Test for Circular shape
    @testset "Circular Shape" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        radius = 1.0
        circular = Circular(pos, radius)
        @test surface_area(circular) ≈ π * radius^2
    end

    # Test for DummyTarget
    @testset "DummyTarget" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        module_id = 1
        dummy_target = DummyTarget(pos, module_id)
        @test dummy_target.shape.position == pos
        @test dummy_target.module_id == UInt16(module_id)
    end

    # Test for HomogeneousTarget
    @testset "HomogeneousTarget" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        radius = 1.0
        spherical = Spherical(pos, radius)
        active_area = 10.0
        module_id = 1
        target = HomogeneousTarget(spherical, active_area, UInt16(module_id))
        @test target.shape == spherical
        @test target.active_area == active_area
        @test target.module_id == UInt16(module_id)
    end

    # Test for SphericalMultiPMTTarget
    @testset "SphericalMultiPMTTarget" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        radius = 1.0
        spherical = Spherical(pos, radius)
        pmt_area = 1.0
        pmt_coordinates = @SMatrix [0.0 0.0; π/2 π/2]
        wl_acceptance = 1.0
        module_id = 1
        target = SphericalMultiPMTTarget(spherical, pmt_area, pmt_coordinates, wl_acceptance, UInt16(module_id))
        @test target.shape == spherical
        @test target.pmt_area == pmt_area
        @test target.pmt_coordinates == pmt_coordinates
        @test target.wl_acceptance == wl_acceptance
        @test target.module_id == UInt16(module_id)
    end

    # Test for get_pmt_positions
    @testset "get_pmt_positions" begin
        pos = SVector{3, Float64}(0.0, 0.0, 0.0)
        radius = 1.0
        spherical = Spherical(pos, radius)
        pmt_area = 1.0
        pmt_coordinates = @SMatrix [0.0 0.0; π/2 π/2]
        wl_acceptance = 1.0
        module_id = 1
        target = SphericalMultiPMTTarget(spherical, pmt_area, pmt_coordinates, wl_acceptance, UInt16(module_id))
        orientation = RotMatrix{3}(I(3))
        pmt_positions = get_pmt_positions(target, orientation)
        @test length(pmt_positions) == 2
    end

end

