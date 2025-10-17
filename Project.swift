import ProjectDescription

let project = Project(
    name: "POC-HS-CodeGen",
    targets: [
        .target(
            name: "POC-HS-CodeGen",
            destinations: .visionOS,
            product: .app,
            bundleId: "dev.tuist.POC-HS-CodeGen",
            infoPlist: .default,
            buildableFolders: [
                "POC-HS-CodeGen/Sources",
                "POC-HS-CodeGen/Resources",
            ],
            dependencies: [
                .xcframework(path: "../HandSuite/build/HandSuite.xcframework", status: .required, condition: .when(.all))
            ]
        )
    ]
)
