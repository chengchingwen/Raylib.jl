function test_camera(camera::Raylib.RayCamera2D, ans::Vector)
    return all([
        camera.offset == ans[1],
        camera.target == ans[2],
        camera.rotation == ans[3],
        camera.zoom == ans[4]
    ])
end

function test_camera(camera::Raylib.RayCamera3D, ans::Vector)
    return all([
        camera.position == ans[1],
        camera.target == ans[2],
        camera.up == ans[3],
        camera.fovy == ans[4],
        camera.projection == ans[5]
    ])
end

@testset "set camera properties 2d" begin
    camera = Raylib.RayCamera2D(
        Raylib.rayvector(1, 2), # camera offset
        Raylib.rayvector(3, 4), # camera target
        0, # camera rotation
        1, # camera zoom
    )
    @test test_camera(camera, [
        Raylib.rayvector(1, 2),
        Raylib.rayvector(3, 4),
        0,
        1
    ])

    camera.offset += Raylib.rayvector(5, 6)
    camera.target += Raylib.rayvector(7, 8)
    camera.rotation = 45
    camera.zoom = 3
    @test test_camera(camera, [
        Raylib.rayvector(1, 2) + Raylib.rayvector(5, 6),
        Raylib.rayvector(3, 4) + Raylib.rayvector(7, 8),
        45,
        3
    ])
end

@testset "set camera properties 3d" begin
    camera = Raylib.RayCamera3D(
        Raylib.rayvector(0, 10, 10), # camera position
        Raylib.rayvector(0, 0, 0), # camera looking at point
        Raylib.rayvector(0, 1, 0), # camera up vector (rotation towards target)
        45, # camera field-of-view Y
        Raylib.CAMERA_PERSPECTIVE, # camera mode type
    )
    @test test_camera(camera, [
        Raylib.rayvector(0, 10, 10),
        Raylib.rayvector(0, 0, 0),
        Raylib.rayvector(0, 1, 0),
        45,
        Raylib.CAMERA_PERSPECTIVE
    ])

    camera.position += Raylib.rayvector(1, 2, 3)
    camera.target += Raylib.rayvector(3, 2, 1)
    camera.up += Raylib.rayvector(4, 5, 6)
    camera.fovy = 60
    camera.projection = Raylib.CAMERA_ORTHOGRAPHIC
    @test test_camera(camera, [
        Raylib.rayvector(0, 10, 10) + Raylib.rayvector(1, 2, 3),
        Raylib.rayvector(0, 0, 0) + Raylib.rayvector(3, 2, 1),
        Raylib.rayvector(0, 1, 0) + Raylib.rayvector(4, 5, 6),
        60,
        Raylib.CAMERA_ORTHOGRAPHIC
    ])

    # raylib 6.0's rcamera.h rewrite made UpdateCamera purely input-driven (IsKeyDown/
    # GetMouseDelta/GetFrameTime), unlike <=4.x's unconditional per-call recompute from
    # persisted static angle state. With no window/input backend (as here, headless),
    # those all report false/zero, so FIRST_PERSON is now a real no-op.
    Raylib.UpdateCamera!(camera, Raylib.CAMERA_FIRST_PERSON)
    @test test_camera(camera, [
        Raylib.rayvector(0, 10, 10) + Raylib.rayvector(1, 2, 3),
        Raylib.rayvector(0, 0, 0) + Raylib.rayvector(3, 2, 1),
        Raylib.rayvector(0, 1, 0) + Raylib.rayvector(4, 5, 6),
        60,
        Raylib.CAMERA_ORTHOGRAPHIC
    ])

    Raylib.UpdateCamera!(camera, Raylib.CAMERA_CUSTOM)
    camera.position = Raylib.rayvector(1, 2, 3)
    camera.target = Raylib.rayvector(3, 2, 1)
    camera.up = Raylib.rayvector(4, 5, 6)
    camera.fovy = 60
    camera.projection = Raylib.CAMERA_ORTHOGRAPHIC
    @test test_camera(camera, [
        Raylib.rayvector(1, 2, 3),
        Raylib.rayvector(3, 2, 1),
        Raylib.rayvector(4, 5, 6),
        60,
        Raylib.CAMERA_ORTHOGRAPHIC
    ])

    camera = Raylib.UpdateCamera(camera, Raylib.CAMERA_FIRST_PERSON)
    @test !test_camera(camera, [
        Raylib.rayvector(1, 2, 3),
        Raylib.rayvector(3, 2, 1),
        Raylib.rayvector(4, 5, 6),
        60,
        Raylib.CAMERA_FIRST_PERSON
    ])
end
