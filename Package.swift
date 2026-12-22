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
      .target(name: "qvac__asr-ggml-ios.0.19.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__audiogen-ggml-ios.0.17.0", condition: .when(platforms: [.iOS])),
      "qvac__bci-whispercpp.0.22.0",
      "qvac__classification-ggml.0.49.0",
      "qvac__decision-ggml.0.4.1",
      .target(name: "qvac__diffusion-cpp-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__embed-llamacpp.0.66.0",
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.82.0",
      "qvac__ocr-ggml.0.41.0",
      "qvac__translation-nmtcpp.0.34.0",
      .target(name: "qvac__tts-ggml-ios.0.22.0", condition: .when(platforms: [.iOS])),
      "qvac__turbovec-ggml.0.14.0",
      "qvac__vla-ggml.0.45.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.8",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.19.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__audiogen-ggml-darwin-arm64.0.17.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__diffusion-cpp-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__tts-ggml-darwin-arm64.0.22.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerAll"
  ),
  .target(
    name: "QvacWorkerAssistantProfile",
    dependencies: [
      "QvacWorkerAssistant",
      .target(name: "qvac__asr-ggml-ios.0.19.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.82.0",
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.8",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.19.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerAssistant"
  ),
  .target(
    name: "QvacWorkerLLMProfile",
    dependencies: [
      "QvacWorkerLLM",
      "qvac__embed-llamacpp.0.66.0",
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.82.0",
      "qvac__turbovec-ggml.0.14.0",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerLLM"
  ),
  .target(
    name: "QvacWorkerSpeechProfile",
    dependencies: [
      "QvacWorkerSpeech",
      .target(name: "qvac__asr-ggml-ios.0.19.0", condition: .when(platforms: [.iOS])),
      "qvac__bci-whispercpp.0.22.0",
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__translation-nmtcpp.0.34.0",
      .target(name: "qvac__tts-ggml-ios.0.22.0", condition: .when(platforms: [.iOS])),
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.8",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__asr-ggml-darwin-arm64.0.19.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__tts-ggml-darwin-arm64.0.22.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerSpeech"
  ),
  .target(
    name: "QvacWorkerVisionProfile",
    dependencies: [
      "QvacWorkerVision",
      "qvac__classification-ggml.0.49.0",
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__llm-llamacpp.0.82.0",
      "qvac__ocr-ggml.0.41.0",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerVision"
  ),
  .target(
    name: "QvacWorkerMediaProfile",
    dependencies: [
      "QvacWorkerMedia",
      .target(name: "qvac__audiogen-ggml-ios.0.17.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__diffusion-cpp-ios.0.40.0", condition: .when(platforms: [.iOS])),
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "bare-buffer.3.7.4",
      "bare-cpu-info.0.1.2",
      "bare-crypto.1.18.0",
      "bare-dns.2.3.5",
      "bare-ffmpeg.1.7.8",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__audiogen-ggml-darwin-arm64.0.17.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__diffusion-cpp-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerMedia"
  ),
  .target(
    name: "QvacWorkerRoboticsProfile",
    dependencies: [
      "QvacWorkerRobotics",
      .target(name: "qvac__fabric-ios.0.40.0", condition: .when(platforms: [.iOS])),
      "qvac__vla-ggml.0.45.0",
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
      "rocksdb-native.3.21.2",
      "simdle-native.1.3.10",
      "sodium-native.5.3.0",
      "udx-native.1.22.3",
      .target(name: "qvac__fabric-darwin-arm64.0.40.0", condition: .when(platforms: [.macOS])),
    ],
    path: "Profiles/QvacWorkerRobotics"
  ),
  .binaryTarget(
    name: "qvac__asr-ggml-ios.0.19.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__asr-ggml-ios.0.19.0.xcframework.zip",
    checksum: "a8d27206876a1d58ce90d46234673834bece81c44104fe10f7e416e5e831c09b"
  ),
  .binaryTarget(
    name: "qvac__audiogen-ggml-ios.0.17.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__audiogen-ggml-ios.0.17.0.xcframework.zip",
    checksum: "88baee85743732f09c3c8dc36b1e9540ebc57a1119e2e886e0fd29cf03b1fb1e"
  ),
  .binaryTarget(
    name: "qvac__bci-whispercpp.0.22.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__bci-whispercpp.0.22.0.xcframework.zip",
    checksum: "84432f4dff71ba4a3078dab2305dd120633e2e2ff6506478878a15489543b82e"
  ),
  .binaryTarget(
    name: "qvac__classification-ggml.0.49.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__classification-ggml.0.49.0.xcframework.zip",
    checksum: "c36bc6e246f19466853ef5b892541ef7c14a754786c9e4a08101770042a7dcc8"
  ),
  .binaryTarget(
    name: "qvac__decision-ggml.0.4.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__decision-ggml.0.4.1.xcframework.zip",
    checksum: "6dd10800415470a8ad1bec74209ff19a318c824aff34b4b798c18e3f350ae108"
  ),
  .binaryTarget(
    name: "qvac__diffusion-cpp-ios.0.40.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__diffusion-cpp-ios.0.40.0.xcframework.zip",
    checksum: "ff519b466e1b1c636773f754486c6f863c779f7dce048dc288af239ca3402c9b"
  ),
  .binaryTarget(
    name: "qvac__embed-llamacpp.0.66.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__embed-llamacpp.0.66.0.xcframework.zip",
    checksum: "b4352f93c7ce413445e55cd73cbf576dbdfa22685cfa07f527db6f16d94d4445"
  ),
  .binaryTarget(
    name: "qvac__fabric-ios.0.40.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__fabric-ios.0.40.0.xcframework.zip",
    checksum: "6a9afa0173b498db0b1601a43f4f31d69abe817e84f3a3240e5fc02cd4b51fad"
  ),
  .binaryTarget(
    name: "qvac__llm-llamacpp.0.82.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__llm-llamacpp.0.82.0.xcframework.zip",
    checksum: "c7d18fe9b77e3164f4bc52bfd62c548593847d76309cf92e832122a7efc9899f"
  ),
  .binaryTarget(
    name: "qvac__ocr-ggml.0.41.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__ocr-ggml.0.41.0.xcframework.zip",
    checksum: "902cd1f72550e729eddb82ee25265efec9b3a019188e0afb5590381af2e0b092"
  ),
  .binaryTarget(
    name: "qvac__translation-nmtcpp.0.34.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__translation-nmtcpp.0.34.0.xcframework.zip",
    checksum: "d680cbf95ac8c06f03d22ec6356775f6fa46601dcb355679491a147cc3660962"
  ),
  .binaryTarget(
    name: "qvac__tts-ggml-ios.0.22.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__tts-ggml-ios.0.22.0.xcframework.zip",
    checksum: "254e8e4f973da831327f924be2d50e665987bafd8c09d65037700a807b95a10c"
  ),
  .binaryTarget(
    name: "qvac__turbovec-ggml.0.14.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__turbovec-ggml.0.14.0.xcframework.zip",
    checksum: "6a197237f7132145160c9e9d0f801dcddcb0abdbe00283b3da7b693b7cd67957"
  ),
  .binaryTarget(
    name: "qvac__vla-ggml.0.45.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__vla-ggml.0.45.0.xcframework.zip",
    checksum: "74572f764eb6c8173070a0070a139110c043359bf97de8b739bb724a8403d523"
  ),
  .binaryTarget(
    name: "bare-buffer.3.7.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-buffer.3.7.4.xcframework.zip",
    checksum: "496b11649121fa299149296384e282e60bd85e58fcffdf9ff4427530e429c3de"
  ),
  .binaryTarget(
    name: "bare-cpu-info.0.1.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-cpu-info.0.1.2.xcframework.zip",
    checksum: "80023a2bd0886d6ce43d5d90cbccf12801d1f32840c7b8317595320a6e357b0f"
  ),
  .binaryTarget(
    name: "bare-crypto.1.18.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-crypto.1.18.0.xcframework.zip",
    checksum: "3104447fba4a0ed77fc4dff3831b051803693f0124202e54e2815c744cef39d0"
  ),
  .binaryTarget(
    name: "bare-dns.2.3.5",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-dns.2.3.5.xcframework.zip",
    checksum: "022c3848ace470f65b22aaf35a33f8c7d3a3be7b9c26aa2ac0c83f01fc1cf1c2"
  ),
  .binaryTarget(
    name: "bare-ffmpeg.1.7.8",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-ffmpeg.1.7.8.xcframework.zip",
    checksum: "3b0eb98e10cc773da46671ec3513b7853e750a7b22755dbf93e47dd29a694da6"
  ),
  .binaryTarget(
    name: "bare-fs.4.10.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-fs.4.10.0.xcframework.zip",
    checksum: "cc39329e35a670c2d484a8911e40798d479f004af579e1911eaa09be10ce6fdd"
  ),
  .binaryTarget(
    name: "bare-gpu-info.0.1.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-gpu-info.0.1.4.xcframework.zip",
    checksum: "0810eac37700dc5357cd5ccade018febcb62c7001ae986c2c16cc109fc4cb072"
  ),
  .binaryTarget(
    name: "bare-hrtime.2.1.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-hrtime.2.1.2.xcframework.zip",
    checksum: "7baa3bb6d8b9fd95e5e31f9b4c359ffa6a5fb5fd07e512a5642476e1ebc83f2f"
  ),
  .binaryTarget(
    name: "bare-inspect.3.1.11",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-inspect.3.1.11.xcframework.zip",
    checksum: "1561c3f66e51e50051083fb393a933e54ab81a5c59dcfdeb044bc98d8913a0a6"
  ),
  .binaryTarget(
    name: "bare-os.3.9.4",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-os.3.9.4.xcframework.zip",
    checksum: "040029be8b38b4729b9130ea99626e5987312e5cfe0968424b81586839551883"
  ),
  .binaryTarget(
    name: "bare-path.3.1.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-path.3.1.3.xcframework.zip",
    checksum: "27ada388893ea851aacf6849bc1f8db024f49ff247d37ff453cf0037c7d30bc0"
  ),
  .binaryTarget(
    name: "bare-pipe.4.4.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-pipe.4.4.2.xcframework.zip",
    checksum: "68c65b1a7bed150b1b48871990ab0b565b2b271e39a6f3bd95f5623cb673eff8"
  ),
  .binaryTarget(
    name: "bare-tcp.2.6.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-tcp.2.6.1.xcframework.zip",
    checksum: "8e02a2a5e33861c4c6f4ffe2942efcdb43359fd4e90f93cfe32a072853ca3203"
  ),
  .binaryTarget(
    name: "bare-tls.4.2.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-tls.4.2.2.xcframework.zip",
    checksum: "700e8112b5543046641ebac1372ce521fe728c97a738bff06fd43f9ebaea15d9"
  ),
  .binaryTarget(
    name: "bare-type.1.4.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-type.1.4.0.xcframework.zip",
    checksum: "cfacb18190d49006ef103729519ec2a42f3953317350ad2607935d8088a226de"
  ),
  .binaryTarget(
    name: "bare-url.2.7.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-url.2.7.0.xcframework.zip",
    checksum: "17c054bc0e1bfcf48ee514574c05971e27bcdd18ab0a4ca1519e55ca7d2b8c0f"
  ),
  .binaryTarget(
    name: "bare-zlib.1.4.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/bare-zlib.1.4.2.xcframework.zip",
    checksum: "171f2995a6d7ccd500eafae57970f2e0a9a54c1b2e3161b2ea2006e2be75e51f"
  ),
  .binaryTarget(
    name: "fs-native-extensions.1.6.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/fs-native-extensions.1.6.0.xcframework.zip",
    checksum: "72aefab4124760ec09f17ddefe5e2cb7c4ea0e107ab406a67314f643c770d051"
  ),
  .binaryTarget(
    name: "quickbit-native.2.4.9",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/quickbit-native.2.4.9.xcframework.zip",
    checksum: "438770d20822dc62db71bdf7d7261a03e61d21910964fc2ed9472e2c081cc62b"
  ),
  .binaryTarget(
    name: "rabin-native.2.0.1",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/rabin-native.2.0.1.xcframework.zip",
    checksum: "89a176d466a5a57e71bb351ae8988ee712d73e8cc61fdc361a66f22f5cf5a17c"
  ),
  .binaryTarget(
    name: "rocksdb-native.3.21.2",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/rocksdb-native.3.21.2.xcframework.zip",
    checksum: "c7b9159f124ca99867c01f8ac9fede619cfbe86364cb615e53b77a57871eee46"
  ),
  .binaryTarget(
    name: "simdle-native.1.3.10",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/simdle-native.1.3.10.xcframework.zip",
    checksum: "2939896325e558210b65ee24930f5a2844e4693c0501734da40ddf1114821fce"
  ),
  .binaryTarget(
    name: "sodium-native.5.3.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/sodium-native.5.3.0.xcframework.zip",
    checksum: "979e802e37794c5bd6bdb6654e3dc072434362d8f8d2c2afb03f34732b6b9e1c"
  ),
  .binaryTarget(
    name: "udx-native.1.22.3",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/udx-native.1.22.3.xcframework.zip",
    checksum: "036da9d5c7144cc1b04b9ede44869197b7cd65ee536b286aff7796c2573e712b"
  ),
  .binaryTarget(
    name: "qvac__asr-ggml-darwin-arm64.0.19.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__asr-ggml-darwin-arm64.0.19.0.xcframework.zip",
    checksum: "28fcd74cb687dd93a65a4c56958b689ab270ab300f9c9fc54202f186592379f4"
  ),
  .binaryTarget(
    name: "qvac__audiogen-ggml-darwin-arm64.0.17.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__audiogen-ggml-darwin-arm64.0.17.0.xcframework.zip",
    checksum: "334bb1e7619d07108e66b86e331f9055b4338361b695721d667615b9de8a9802"
  ),
  .binaryTarget(
    name: "qvac__diffusion-cpp-darwin-arm64.0.40.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__diffusion-cpp-darwin-arm64.0.40.0.xcframework.zip",
    checksum: "c699c1d7c0cb575ccab73b4b0cf12702522a5f27295c78cd223935b5326edae9"
  ),
  .binaryTarget(
    name: "qvac__fabric-darwin-arm64.0.40.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__fabric-darwin-arm64.0.40.0.xcframework.zip",
    checksum: "6732340f12f32b1e6e090bfda933598a5f8aff2352158f6838d64bfb4eff844e"
  ),
  .binaryTarget(
    name: "qvac__tts-ggml-darwin-arm64.0.22.0",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/qvac__tts-ggml-darwin-arm64.0.22.0.xcframework.zip",
    checksum: "9f4b6c0f225731672cf5ab032d178e4339ff75cff1ee431c8e36e7fbf11abd8e"
  ),
  .binaryTarget(
    name: "QvacWorkerAll",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerAll.xcframework.zip",
    checksum: "6f3f39d305f1917dba5420137376d4947ffb42be4212439cd8bcbe9233fbdfc0"
  ),
  .binaryTarget(
    name: "QvacWorkerAssistant",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerAssistant.xcframework.zip",
    checksum: "2b0945844667ab3ee7ea52386261c40f2a1b32c23e5c7f176292f9fddf37d9a8"
  ),
  .binaryTarget(
    name: "QvacWorkerLLM",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerLLM.xcframework.zip",
    checksum: "374ce93ada46828a4979fc70c7666f586f6499f8fec510d766e27aefc1fad3b6"
  ),
  .binaryTarget(
    name: "QvacWorkerSpeech",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerSpeech.xcframework.zip",
    checksum: "8ae11e9be6a80119875b287011bef1cd6daad836805056f8ddabcff67f44618e"
  ),
  .binaryTarget(
    name: "QvacWorkerVision",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerVision.xcframework.zip",
    checksum: "edb16adc35666ea769fae8c675a3f7dd3c4825cfad41cde1edb675d44c898f14"
  ),
  .binaryTarget(
    name: "QvacWorkerMedia",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerMedia.xcframework.zip",
    checksum: "c51b6beb23fd3632e76b70b3d302851bfc8f8dc5045a522f4f1f479a633a026c"
  ),
  .binaryTarget(
    name: "QvacWorkerRobotics",
    url: "https://github.com/tetherto/qvac/releases/download/sdk-v0.28.0/QvacWorkerRobotics.xcframework.zip",
    checksum: "5f125daeced137fa15e7fa0794409421a8d75d4e4ec1a9703c25fe4ae1ce6385"
  ),
]
