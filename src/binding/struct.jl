struct RayRectangle
    x::Cfloat        # Rectangle top-left corner position x
    y::Cfloat        # Rectangle top-left corner position y
    width::Cfloat    # Rectangle width
    height::Cfloat   # Rectangle height
end

struct RayImage
    data::Ptr{Cvoid}         # Image raw data
    width::Cint              # Image base width
    height::Cint             # Image base height
    mipmaps::Cint            # Mipmap levels, 1 by default
    format::Cint             # Data format (PixelFormat type)
end

struct RayTexture
    id::Cuint        # OpenGL texture id
    width::Cint      # Texture base width
    height::Cint     # Texture base height
    mipmaps::Cint    # Mipmap levels, 1 by default
    format::Cint     # Data format (PixelFormat type)
end

const RayTexture2D = RayTexture
const RayTextureCubemap = RayTexture

struct RayRenderTexture
    id::Cuint                # OpenGL framebuffer object id
    texture::RayTexture      # Color buffer attachment texture
    depth::RayTexture        # Depth buffer attachment texture
end

const RayRenderTexture2D = RayRenderTexture

struct RayNPatchInfo
    source::RayRectangle     # Texture source rectangle
    left::Cint               # Left border offset
    top::Cint                # Top border offset
    right::Cint              # Right border offset
    bottom::Cint             # Bottom border offset
    layout::Cint             # Layout of the n-patch: 3x3, 1x3 or 3x1
end

struct RayGlyphInfo
   value::Cint              # Character value (Unicode)
   offsetX::Cint            # Character offset X when drawing
   offsetY::Cint            # Character offset Y when drawing
   advanceX::Cint           # Character advance position X
   image::RayImage          # Character image data
end

struct RayFont
    baseSize::Cint                 # Base size (default chars height)
    glyphCount::Cint               # Number of glyph characters
    glyphPadding::Cint             # Padding around the glyph characters
    texture::RayTexture            # Texture atlas containing the glyphs
    recs::Ptr{RayRectangle}        # Rectangles in texture for the glyphs
    glyphs::Ptr{RayGlyphInfo}      # Glyphs info data
end

struct RayMesh
    vertexCount::Cint        # Number of vertices stored in arrays
    triangleCount::Cint      # Number of triangles stored (indexed or not)

    # Vertex attributes data
    vertices::Ptr{Cfloat}        # Vertex position (XYZ - 3 components per vertex) (shader-location = 0)
    texcoords::Ptr{Cfloat}       # Vertex texture coordinates (UV - 2 components per vertex) (shader-location = 1)
    texcoords2::Ptr{Cfloat}      # Vertex second texture coordinates (useful for lightmaps) (shader-location = 5)
    normals::Ptr{Cfloat}         # Vertex normals (XYZ - 3 components per vertex) (shader-location = 2)
    tangents::Ptr{Cfloat}        # Vertex tangents (XYZW - 4 components per vertex) (shader-location = 4)
    colors::Ptr{Cuchar}          # Vertex colors (RGBA - 4 components per vertex) (shader-location = 3)
    indices::Ptr{Cuchar}         # Vertex indices (in case vertex data comes indexed)

    # Skin data for animation
    boneCount::Cint              # Number of bones (MAX: 256 bones)
    boneIndices::Ptr{Cuchar}     # Vertex bone indices, up to 4 bones influence by vertex (skinning)
    boneWeights::Ptr{Cfloat}     # Vertex bone weight, up to 4 bones influence by vertex (skinning)

    # Runtime animation vertex data (CPU skinning)
    animVertices::Ptr{Cfloat}    # Animated vertex positions (after bones transformations)
    animNormals::Ptr{Cfloat}     # Animated normals (after bones transformations)

    # OpenGL identifiers
    vaoId::Cuint                 # OpenGL Vertex Array Object id
    vboId::Ptr{Cuint}            # OpenGL Vertex Buffer Objects id (default vertex data)
end

struct RayShader
    id::Cuint                    # Shader program id
    locs::Ptr{Cint}              # Shader locations array (RL_MAX_SHADER_LOCATIONS)
end

struct RayMaterialMap
    texture::RayTexture        # Material map texture
    color::RayColor            # Material map color
    value::Cfloat              # Material map value
end

struct RayMaterial
    shader::RayShader                # Material shader
    maps::Ptr{RayMaterialMap}        # Material maps array (MAX_MATERIAL_MAPS)
    params::NTuple{4, Cfloat}        # Material generic parameters (if required)
end

struct RayTransform
    translation::RayVector3     # Translation
    rotation::RayQuaternion     # Rotation
    scale::RayVector3           # Scale
end

# ModelAnimPose, an array of Transform[]
const RayModelAnimPose = Ptr{RayTransform}

struct RayBoneInfo
    name::NTuple{32, Cchar}          # Bone name
    parent::Cint                     # Bone parent
end

struct RayModelSkeleton
    boneCount::Cint                   # Number of bones
    bones::Ptr{RayBoneInfo}           # Bones information (skeleton)
    bindPose::RayModelAnimPose         # Bones base transformation (Transform[])
end

struct RayModel
    transform::RayMatrix              # Local transform matrix

    meshCount::Cint                   # Number of meshes
    materialCount::Cint               # Number of materials
    meshes::Ptr{RayMesh}              # Meshes array
    materials::Ptr{RayMaterial}       # Materials array
    meshMaterial::Ptr{Cint}           # Mesh material number

    # Animation data
    skeleton::RayModelSkeleton         # Skeleton for animation

    # Runtime animation data (CPU/GPU skinning)
    currentPose::RayModelAnimPose      # Current animation pose (Transform[])
    boneMatrices::Ptr{RayMatrix}       # Bones animated transformation matrices
end

struct RayModelAnimation
    name::NTuple{32, Cchar}                    # Animation name

    boneCount::Cint                            # Number of bones (per pose)
    keyframeCount::Cint                        # Number of animation key frames
    keyframePoses::Ptr{RayModelAnimPose}        # Animation sequence keyframe poses [keyframe][pose]
end

struct Ray
    position::RayVector3        # Ray position (origin)
    direction::RayVector3       # Ray direction
end

struct RayCollision
    hit::Bool                  # Did the ray hit something?
    distance::Cfloat           # Distance to nearest hit
    point::RayVector3          # Point of nearest hit
    normal::RayVector3         # Surface normal of hit
end

struct RayBoundingBox
    min::RayVector3     # Minimum vertex box-corner
    max::RayVector3     # Maximum vertex box-corner
end

struct RayWave
    frameCount::Cuint      # Total number of frames (considering channels)
    sampleRate::Cuint      # Frequency (samples per second)
    sampleSize::Cuint      # Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    channels::Cuint        # Number of channels (1-mono, 2-stereo, ...)
    data::Ptr{Cvoid}       # Buffer data pointer
end

struct RayAudioStream
    # rAudioBuffer *buffer;       // Pointer to internal data used by the audio system
    buffer::Ptr{Cvoid}
    # rAudioProcessor *processor; // Pointer to internal data processor, useful for audio effects
    processor::Ptr{Cvoid}

    sampleRate::Cuint    # Frequency (samples per second)
    sampleSize::Cuint    # Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    channels::Cuint      # Number of channels (1-mono, 2-stereo, ...)
end

struct RaySound
    stream::RayAudioStream         # Audio stream
    frameCount::Cuint              # Total number of frames (considering channels)
end

struct RayMusic
    stream::RayAudioStream        # Audio stream
    frameCount::Cuint             # Total number of frames (considering channels)
    looping::Bool                 # Music looping enable

    ctxType::Cint                 # Type of music context (audio filetype)
    ctxData::Ptr{Cvoid}           # Audio context data, depends on type
end

struct RayVrDeviceInfo
    hResolution::Cint                        # Horizontal resolution in pixels
    vResolution::Cint                        # Vertical resolution in pixels
    hScreenSize::Cfloat                      # Horizontal size in meters
    vScreenSize::Cfloat                      # Vertical size in meters
    eyeToScreenDistance::Cfloat              # Distance between eye and display in meters
    lensSeparationDistance::Cfloat           # Lens separation distance in meters
    interpupillaryDistance::Cfloat           # IPD (distance between pupils) in meters
    lensDistortionValues::NTuple{4, Cfloat}  # Lens distortion constant parameters
    chromaAbCorrection::NTuple{4, Cfloat}    # Chromatic aberration correction parameters
end

struct RayVrStereoConfig
    projection::NTuple{2, RayMatrix}           # VR projection matrices (per eye)
    viewOffset::NTuple{2, RayMatrix}           # VR view offset matrices (per eye)
    leftLensCenter::NTuple{2, Cfloat}          # VR left lens center
    rightLensCenter::NTuple{2, Cfloat}         # VR right lens center
    leftScreenCenter::NTuple{2, Cfloat}        # VR left screen center
    rightScreenCenter::NTuple{2, Cfloat}       # VR right screen center
    scale::NTuple{2, Cfloat}                   # VR distortion scale
    scaleIn::NTuple{2, Cfloat}                 # VR distortion scale in
end

struct RayFilePathList
    count::Cuint                 # Filepaths entries count
    paths::Ptr{Cstring}          # Filepaths entries
end

struct RayAutomationEvent
    frame::Cuint                 # Event frame
    type::Cuint                  # Event type (AutomationEventType)
    params::NTuple{4, Cint}      # Event parameters (if required)
end

struct RayAutomationEventList
    capacity::Cuint                       # Events max entries (MAX_AUTOMATION_EVENTS)
    count::Cuint                          # Events entries count
    events::Ptr{RayAutomationEvent}       # Events entries
end

struct RayGuiStyleProp
    controlId::Cushort
    propertyId::Cushort
    propertyValue::Cint
end

struct RayrlVertexBuffer
    elementCount::Cint             # Number of elements in the buffer (QUADS)

    vertices::Ptr{Cfloat}          # Vertex position (XYZ - 3 components per vertex)
    texcoords::Ptr{Cfloat}         # Vertex texture coordinates (UV - 2 components per vertex)
    normals::Ptr{Cfloat}           # Vertex normal (XYZ - 3 components per vertex)
    colors::Ptr{Cuchar}            # Vertex colors (RGBA - 4 components per vertex)
    indices::Ptr{Cuint}            # Vertex indices (desktop GL: unsigned int; GL ES2 uses unsigned short instead)

    vaoId::Cuint                   # OpenGL Vertex Array Object id
    vboId::NTuple{5, Cuint}        # OpenGL Vertex Buffer Objects id (5 types of vertex data)
end

struct RayrlDrawCall
    mode::Cint                     # Drawing mode: LINES, TRIANGLES, QUADS
    vertexCount::Cint              # Number of vertex of the draw
    vertexAlignment::Cint          # Number of vertex required for index alignment (LINES, TRIANGLES)
    textureId::Cuint               # Texture id to be used on the draw
end

struct RayrlRenderBatch
    bufferCount::Cint                    # Number of vertex buffers (multi-buffering support)
    currentBuffer::Cint                  # Current buffer tracking in case of multi-buffering
    vertexBuffer::Ptr{RayrlVertexBuffer}  # Dynamic buffer(s) for vertex data

    draws::Ptr{RayrlDrawCall}      # Draw calls array, depends on textureId
    drawCounter::Cint              # Draw calls counter
    currentDepth::Cfloat           # Current depth value for next draw
end
