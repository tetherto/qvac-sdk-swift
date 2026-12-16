// swift-tools-version: 6.1
import PackageDescription

let package = Package(
  name: "QvacSDK",
  platforms: [.iOS(.v15), .macOS(.v13)],
  products: [
    .library(name: "QvacSDK", targets: ["QvacSDK"]),
    .library(name: "QvacBareKit", targets: ["QvacBareKit"]),
  ],
  dependencies: [
    .package(url: "https://github.com/holepunchto/bare-kit-swift", from: "2.6.0", traits: ["JavaScriptCore"]),
    .package(url: "https://github.com/holepunchto/bare-rpc-swift", .upToNextMajor(from: "3.0.0")),
    .package(url: "https://github.com/holepunchto/bare-stow-host-swift", .upToNextMinor(from: "0.2.2")),
    .package(url: "https://github.com/holepunchto/compact-encoding-swift", .upToNextMajor(from: "1.0.1")),
  ],
  targets: [
    .target(
      name: "QvacSDK",
      dependencies: [
        .product(name: "BareRPC", package: "bare-rpc-swift"),
        .product(name: "BareStowHost", package: "bare-stow-host-swift"),
        .product(name: "CompactEncoding", package: "compact-encoding-swift"),
      ],
      path: "Sources/QvacSDK"
    ),
    .target(
      name: "QvacBareKit",
      dependencies: [
        "QvacSDK",
        .product(name: "BareKit", package: "bare-kit-swift"),
        .product(name: "BareStowHost", package: "bare-stow-host-swift"),
      ],
      path: "Sources/QvacBareKit"
    ),
    .testTarget(
      name: "QvacSDKTests",
      dependencies: ["QvacSDK"],
      path: "Tests/QvacSDKTests"
    ),
  ]
)

// Worker profiles of this release.
package.products += [
  .library(name: "QvacWorkerAll", targets: ["QvacWorkerAllProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerAssistant", targets: ["QvacWorkerAssistantProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerLLM", targets: ["QvacWorkerLLMProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerSpeech", targets: ["QvacWorkerSpeechProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerVision", targets: ["QvacWorkerVisionProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerMedia", targets: ["QvacWorkerMediaProfile", "QvacBareKit"]),
  .library(name: "QvacWorkerRobotics", targets: ["QvacWorkerRoboticsProfile", "QvacBareKit"]),
]
package.targets += [
  .target(
    name: "QvacWorkerAllProfile",
    dependencies: [
      "QvacWorkerAll",
      .target(name: "qvac__asr-ggml-ios.0.17.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__audiogen-ggml-ios.0.15.0", condition: .when(platforms: [.iOS])),
      "qvac__bci-whispercpp.0.20.0",
      "qvac__classification-ggml.0.46.0",
      "qvac__decision-ggml.0.2.0",
      .target(name: "qvac__diffusion-cpp-ios.0.38.3", condition: .when(platforms: [.iOS])),
      "qvac__embed-llamacpp.0.63.0",
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.79.0",
      "qvac__ocr-ggml.0.39.0",
      "qvac__translation-nmtcpp.0.32.0",
      .target(name: "qvac__tts-ggml-ios.0.20.0", condition: .when(platforms: [.iOS])),
      "qvac__turbovec-ggml.0.12.0",
      "qvac__vla-ggml.0.42.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.6",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.17.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__audiogen-ggml-darwin-arm64.0.15.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__diffusion-cpp-darwin-arm64.0.38.3", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__tts-ggml-darwin-arm64.0.20.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerAll"
  ),
  .target(
    name: "QvacWorkerAssistantProfile",
    dependencies: [
      "QvacWorkerAssistant",
      .target(name: "qvac__asr-ggml-ios.0.17.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.79.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.6",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.17.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerAssistant"
  ),
  .target(
    name: "QvacWorkerLLMProfile",
    dependencies: [
      "QvacWorkerLLM",
      "qvac__embed-llamacpp.0.63.0",
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.79.0",
      "qvac__turbovec-ggml.0.12.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerLLM"
  ),
  .target(
    name: "QvacWorkerSpeechProfile",
    dependencies: [
      "QvacWorkerSpeech",
      .target(name: "qvac__asr-ggml-ios.0.17.0", condition: .when(platforms: [.iOS])),
      "qvac__bci-whispercpp.0.20.0",
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__translation-nmtcpp.0.32.0",
      .target(name: "qvac__tts-ggml-ios.0.20.0", condition: .when(platforms: [.iOS])),
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.6",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.17.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__tts-ggml-darwin-arm64.0.20.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerSpeech"
  ),
  .target(
    name: "QvacWorkerVisionProfile",
    dependencies: [
      "QvacWorkerVision",
      "qvac__classification-ggml.0.46.0",
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.79.0",
      "qvac__ocr-ggml.0.39.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerVision"
  ),
  .target(
    name: "QvacWorkerMediaProfile",
    dependencies: [
      "QvacWorkerMedia",
      .target(name: "qvac__audiogen-ggml-ios.0.15.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__diffusion-cpp-ios.0.38.3", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.6",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__audiogen-ggml-darwin-arm64.0.15.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__diffusion-cpp-darwin-arm64.0.38.3", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerMedia"
  ),
  .target(
    name: "QvacWorkerRoboticsProfile",
    dependencies: [
      "QvacWorkerRobotics",
      .target(name: "qvac__fabric-ios.0.38.0", condition: .when(platforms: [.iOS])),
      "qvac__vla-ggml.0.42.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-fs.4.10.0",
      "bare-gpu-info.0.1.4",
      "bare-hrtime.2.1.2",
      "bare-inspect.3.1.11",
      "bare-os.3.9.4",
      "bare-path.3.1.3",
      "bare-pipe.4.4.2",
      "bare-tcp.2.6.1",
      "bare-tls.4.2.2",
      "bare-type.1.4.0",
      "bare-url.2.7.0",
      "bare-zlib.1.4.2",
      "fs-native-extensions.1.6.0",
      "quickbit-native.2.4.9",
      "rabin-native.2.0.1",
      "rocksdb-native.3.21.1",
      "simdle-native.1.3.10",
      "sodium-native.5.2.2",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.38.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerRobotics"
  ),
  .binaryTarget(
    name: "qvac__asr-ggml-ios.0.17.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__asr-ggml-ios.0.17.0.xcframework.zip",
    checksum: "99136dac78422777f004f40eb60418b0466932e9d5dbd148e39391c0bcf16b1c"
  ),
  .binaryTarget(
    name: "qvac__audiogen-ggml-ios.0.15.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__audiogen-ggml-ios.0.15.0.xcframework.zip",
    checksum: "89654c663e8ae1903d162b5c11dff385925cbede305269e295544fa2462e9c09"
  ),
  .binaryTarget(
    name: "qvac__bci-whispercpp.0.20.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__bci-whispercpp.0.20.0.xcframework.zip",
    checksum: "47015be1c055023b95157f6b18a1ebdb30e3375f953969c012b8e28a293a9e07"
  ),
  .binaryTarget(
    name: "qvac__classification-ggml.0.46.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__classification-ggml.0.46.0.xcframework.zip",
    checksum: "64fe38b48bec6c6b943a2d490d2c9ff653d0669782ac3627c7ab476f6317c454"
  ),
  .binaryTarget(
    name: "qvac__decision-ggml.0.2.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__decision-ggml.0.2.0.xcframework.zip",
    checksum: "924c6a58cc0bf1e9622aa0a5e37cedc6ecd7de0dfccb11e5849645b7b0579dd9"
  ),
  .binaryTarget(
    name: "qvac__diffusion-cpp-ios.0.38.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__diffusion-cpp-ios.0.38.3.xcframework.zip",
    checksum: "b27266ed36a46e811405b6bab0982965103d61308c78f8884813ffeb48dd296b"
  ),
  .binaryTarget(
    name: "qvac__embed-llamacpp.0.63.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__embed-llamacpp.0.63.0.xcframework.zip",
    checksum: "111fc348a0e695429ecbf1eac52ebf1379801ba3895be81e88e335110e56d0d7"
  ),
  .binaryTarget(
    name: "qvac__fabric-ios.0.38.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__fabric-ios.0.38.0.xcframework.zip",
    checksum: "fe1733888ea50f59f7ca79d661d556d87621131a9d3f5254741d0c59b5ee1384"
  ),
  .binaryTarget(
    name: "qvac__llm-llamacpp.0.79.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__llm-llamacpp.0.79.0.xcframework.zip",
    checksum: "2326e8d8639daa3bd60dc0d1de2608077e3540bf4568c469f6f305dea792736c"
  ),
  .binaryTarget(
    name: "qvac__ocr-ggml.0.39.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__ocr-ggml.0.39.0.xcframework.zip",
    checksum: "6fe63e6e7503957784a78a2e8eea39fd00edd20975aba73eea68419f6d72dce3"
  ),
  .binaryTarget(
    name: "qvac__translation-nmtcpp.0.32.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__translation-nmtcpp.0.32.0.xcframework.zip",
    checksum: "75f6c6342206432508aa99844617eb4786723476549a81e8aa300d59e74766d3"
  ),
  .binaryTarget(
    name: "qvac__tts-ggml-ios.0.20.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__tts-ggml-ios.0.20.0.xcframework.zip",
    checksum: "7cff51fde8ca9c0d1de2fcb3f9bf27435f394f7a73ed8c3b9584a5a255ef3ef1"
  ),
  .binaryTarget(
    name: "qvac__turbovec-ggml.0.12.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__turbovec-ggml.0.12.0.xcframework.zip",
    checksum: "fef44cd90c96cd52ce92a8755e8bf4e67fe6d97c02f6327c2d57938dfa4c6d52"
  ),
  .binaryTarget(
    name: "qvac__vla-ggml.0.42.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__vla-ggml.0.42.0.xcframework.zip",
    checksum: "2ef298b25d11092e0cae87e5936861c81ff0a3c49b792410d60a255bf4a07144"
  ),
  .binaryTarget(
    name: "bare-buffer.3.7.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-buffer.3.7.4.xcframework.zip",
    checksum: "18397ecc8702a129453c2787ed99d52be21518cd48d0ecd2b669ff0797166096"
  ),
  .binaryTarget(
    name: "bare-cpu-info.0.1.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-cpu-info.0.1.2.xcframework.zip",
    checksum: "abdd8bab744ca237a7ef43d27eec3e9177496517d22d9f43dfabc3dccaa88f0f"
  ),
  .binaryTarget(
    name: "bare-crypto.1.18.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-crypto.1.18.0.xcframework.zip",
    checksum: "957cd0478cef41f323817e593c7f634e86f7ddc2229feb84fbb90ed34ba66e7f"
  ),
  .binaryTarget(
    name: "bare-dns.2.3.5",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-dns.2.3.5.xcframework.zip",
    checksum: "d9dcc28f19061a1f274ee809c9dfa36ff1198d62b7a61e03a7fa74cba35079c8"
  ),
  .binaryTarget(
    name: "bare-ffmpeg.1.7.6",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-ffmpeg.1.7.6.xcframework.zip",
    checksum: "79ea00d84826b997ae2bd224517042f609f29f7b72ec14947f606ba4473e6f34"
  ),
  .binaryTarget(
    name: "bare-fs.4.10.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-fs.4.10.0.xcframework.zip",
    checksum: "2c8cfa869ca01fec3b58fa426f31e0e1296efdae2d91f280def8003ee9ffecab"
  ),
  .binaryTarget(
    name: "bare-gpu-info.0.1.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-gpu-info.0.1.4.xcframework.zip",
    checksum: "4ed18efcfba311584d36be87051532da66525a4a836c694e283aa3f573581511"
  ),
  .binaryTarget(
    name: "bare-hrtime.2.1.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-hrtime.2.1.2.xcframework.zip",
    checksum: "80015c7d90d56552263b232e0023e2c962275567db1a41d377d6221ecb77aec7"
  ),
  .binaryTarget(
    name: "bare-inspect.3.1.11",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-inspect.3.1.11.xcframework.zip",
    checksum: "5aa214c5ca0613f1db959776356a976cc69176e1e8a61accf1068c6a00caf3c6"
  ),
  .binaryTarget(
    name: "bare-os.3.9.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-os.3.9.4.xcframework.zip",
    checksum: "3e49e815da503b91554a5a82db58e12e756bd3aee46b2d4f9ac54f09d822d0f3"
  ),
  .binaryTarget(
    name: "bare-path.3.1.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-path.3.1.3.xcframework.zip",
    checksum: "0c1cd53ab05e942cced3b95820299aa89586b88f3929802c88402bd0bb05efb7"
  ),
  .binaryTarget(
    name: "bare-pipe.4.4.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-pipe.4.4.2.xcframework.zip",
    checksum: "ffd53421ca5d44a1f1072ba1426e2483d293407cdfba15baf56753fca40623d3"
  ),
  .binaryTarget(
    name: "bare-tcp.2.6.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-tcp.2.6.1.xcframework.zip",
    checksum: "0f31c89f68804fcfb153ed165e475d9d90359a9ea9d701b87397d002fcd0a958"
  ),
  .binaryTarget(
    name: "bare-tls.4.2.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-tls.4.2.2.xcframework.zip",
    checksum: "1f7b66c39e22efd356439e24092b4170bfe9f23108839139aaf694a05018163a"
  ),
  .binaryTarget(
    name: "bare-type.1.4.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-type.1.4.0.xcframework.zip",
    checksum: "ea72a358cbdf5614d83d87ad76d86b9e81bb6cb69eb308657f9a9d55a843addb"
  ),
  .binaryTarget(
    name: "bare-url.2.7.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-url.2.7.0.xcframework.zip",
    checksum: "1d3acd88c59568ea5493c8d30b76cf30133489374b82219810d2cb21a54de4a4"
  ),
  .binaryTarget(
    name: "bare-zlib.1.4.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/bare-zlib.1.4.2.xcframework.zip",
    checksum: "5aabfaf39b23943b13f3bf850ca476db3da8eaac3a5c07e025b228824dbeba91"
  ),
  .binaryTarget(
    name: "fs-native-extensions.1.6.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/fs-native-extensions.1.6.0.xcframework.zip",
    checksum: "b27bceab78213924de80b04efea1aa4d5f44c07ab103d16367e8b55c118899c9"
  ),
  .binaryTarget(
    name: "quickbit-native.2.4.9",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/quickbit-native.2.4.9.xcframework.zip",
    checksum: "34e52137df8eb372a3ff33cbbcda6bdf3ec64fd9fa01713d7e98ed6718414650"
  ),
  .binaryTarget(
    name: "rabin-native.2.0.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/rabin-native.2.0.1.xcframework.zip",
    checksum: "7e02d98a84f9e840ff26432e8d86b5e55ca2bc5b0081d01cf6269a1fd83924eb"
  ),
  .binaryTarget(
    name: "rocksdb-native.3.21.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/rocksdb-native.3.21.1.xcframework.zip",
    checksum: "2f98437f9d7a246526eedb3152f4aa752ecb183c005721ffe0bcf8dec6e06236"
  ),
  .binaryTarget(
    name: "simdle-native.1.3.10",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/simdle-native.1.3.10.xcframework.zip",
    checksum: "76ed7f6cd99f96598a8a4b756c7442525e942817922a93c3a393041f66b30bb9"
  ),
  .binaryTarget(
    name: "sodium-native.5.2.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/sodium-native.5.2.2.xcframework.zip",
    checksum: "31e8c39d1112516f95ace5d1b0f0d0e1e469566039132df0624af92e17f20f14"
  ),
  .binaryTarget(
    name: "udx-native.1.22.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/udx-native.1.22.3.xcframework.zip",
    checksum: "c91e6f7df1d3ee42fa4e1bb3b6ffc3772fb9d8b69edef0b4364bfe4b40473a15"
  ),
  .binaryTarget(
    name: "qvac__asr-ggml-darwin-arm64.0.17.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__asr-ggml-darwin-arm64.0.17.0.xcframework.zip",
    checksum: "7213fffcf8b4f3032c9489cd67b5d32b95079bca9a9ac5e77d914066b59a1185"
  ),
  .binaryTarget(
    name: "qvac__audiogen-ggml-darwin-arm64.0.15.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__audiogen-ggml-darwin-arm64.0.15.0.xcframework.zip",
    checksum: "ad4b2db10fa9c38525824bcfe014684ec85789ac57e031496fa6873eef46460e"
  ),
  .binaryTarget(
    name: "qvac__diffusion-cpp-darwin-arm64.0.38.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__diffusion-cpp-darwin-arm64.0.38.3.xcframework.zip",
    checksum: "b725331b65dfe97744b815c5db3436c6fefbc0157942687be61c1ae5d235e7df"
  ),
  .binaryTarget(
    name: "qvac__fabric-darwin-arm64.0.38.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__fabric-darwin-arm64.0.38.0.xcframework.zip",
    checksum: "0feb98067c2c3f7523d3198818ab022b9fbd7c05446a79285edfc4fe77b53b05"
  ),
  .binaryTarget(
    name: "qvac__tts-ggml-darwin-arm64.0.20.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/qvac__tts-ggml-darwin-arm64.0.20.0.xcframework.zip",
    checksum: "b75a41cb558bd78e65bd3fed6278556b2c9dd6fb9da6acd10ab22d4c2794479e"
  ),
  .binaryTarget(
    name: "QvacWorkerAll",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerAll.xcframework.zip",
    checksum: "7b45c12f9113df780cfa21f39701e07b695cfd8510fb52c0373ef32774a2f73e"
  ),
  .binaryTarget(
    name: "QvacWorkerAssistant",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerAssistant.xcframework.zip",
    checksum: "2122c0c2fa557dad05428c83d2c7fdfd38ab14660dced70c717528b17ff29aa7"
  ),
  .binaryTarget(
    name: "QvacWorkerLLM",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerLLM.xcframework.zip",
    checksum: "247d54db8e0b522e2e379f1ea0138cd5ffa734b660788e1299ebdccef7e2ada9"
  ),
  .binaryTarget(
    name: "QvacWorkerSpeech",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerSpeech.xcframework.zip",
    checksum: "4e91207524c509de1c996df53776f31a768b721be05017f6570eecdaa0a89834"
  ),
  .binaryTarget(
    name: "QvacWorkerVision",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerVision.xcframework.zip",
    checksum: "125cf8603021bfed56196487876b794cbeceec4d16a59b272c1c1ed73776c36c"
  ),
  .binaryTarget(
    name: "QvacWorkerMedia",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerMedia.xcframework.zip",
    checksum: "50af15b7484374892947b83cdb0a2aadb6a6a7b3ddd284dcb612f550596fb04f"
  ),
  .binaryTarget(
    name: "QvacWorkerRobotics",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.27.0/QvacWorkerRobotics.xcframework.zip",
    checksum: "49ee0dbf4341ee4e8fa419ac1dad10d9546994fe39f553276eb02a014b1be3c3"
  ),
]
