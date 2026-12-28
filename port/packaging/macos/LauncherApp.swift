import Cocoa
import UniformTypeIdentifiers

class HaloHUDCanvas: NSView {
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let ctx = NSGraphicsContext.current!.cgContext

        let colors = [
            NSColor(calibratedRed: 0.02, green: 0.06, blue: 0.13, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.05, green: 0.14, blue: 0.26, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.01, green: 0.04, blue: 0.09, alpha: 1.0).cgColor
        ] as CFArray
        let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.55, 1.0])!
        ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: bounds.height), end: CGPoint(x: bounds.width, y: 0), options: [])

        ctx.setStrokeColor(NSColor.systemCyan.withAlphaComponent(0.05).cgColor)
        ctx.setLineWidth(1)
        for x in stride(from: 0.0, to: bounds.width, by: 36.0) {
            ctx.move(to: CGPoint(x: x, y: 0)); ctx.addLine(to: CGPoint(x: x, y: bounds.height))
        }
        for y in stride(from: 0.0, to: bounds.height, by: 36.0) {
            ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: bounds.width, y: y))
        }
        ctx.strokePath()

        let center = CGPoint(x: bounds.width - 105, y: bounds.height - 95)
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: 18, color: NSColor.systemCyan.withAlphaComponent(0.55).cgColor)
        ctx.setStrokeColor(NSColor.systemCyan.withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(6)
        ctx.addArc(center: center, radius: 68, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.strokePath()
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.22).cgColor)
        ctx.setLineWidth(1.5)
        ctx.addArc(center: center, radius: 58, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.strokePath()
        ctx.restoreGState()

        ctx.setStrokeColor(NSColor.systemCyan.withAlphaComponent(0.65).cgColor)
        ctx.setLineWidth(2)
        let m: CGFloat = 14, l: CGFloat = 22
        let corners: [(CGPoint, CGPoint, CGPoint)] = [
            (CGPoint(x: m, y: bounds.height - m - l), CGPoint(x: m, y: bounds.height - m), CGPoint(x: m + l, y: bounds.height - m)),
            (CGPoint(x: bounds.width - m - l, y: bounds.height - m), CGPoint(x: bounds.width - m, y: bounds.height - m), CGPoint(x: bounds.width - m, y: bounds.height - m - l)),
            (CGPoint(x: m, y: m + l), CGPoint(x: m, y: m), CGPoint(x: m + l, y: m)),
            (CGPoint(x: bounds.width - m - l, y: m), CGPoint(x: bounds.width - m, y: m), CGPoint(x: bounds.width - m, y: m + l))
        ]
        for (p1, p2, p3) in corners {
            ctx.move(to: p1); ctx.addLine(to: p2); ctx.addLine(to: p3)
        }
        ctx.strokePath()
    }
}

class LauncherController: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var window: NSWindow!
    var titleLabel: NSTextField!
    var statusLabel: NSTextField!
    var pathLabel: NSTextField!
    var spinner: NSProgressIndicator!
    var selectBtn: NSButton!
    var playBtn: NSButton!
    var resPopup: NSPopUpButton!
    var fpsPopup: NSPopUpButton!
    var modePopup: NSPopUpButton!
    var discPath: String = ""

    func applicationDidFinishLaunching(_ notification: Notification) {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 440),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "HALO 3 // UNSC TERMINAL"
        window.titlebarAppearsTransparent = true
        window.center()
        window.delegate = self

        let canvas = HaloHUDCanvas(frame: NSRect(x: 0, y: 0, width: 640, height: 440))
        window.contentView = canvas

        let navTag = NSTextField(labelWithString: "// UNSC NAVCOM // INSTALLATION 00 // METAL 3.0")
        navTag.font = NSFont.monospacedSystemFont(ofSize: 10, weight: .bold)
        navTag.textColor = NSColor.systemCyan.withAlphaComponent(0.85)
        navTag.frame = NSRect(x: 36, y: 392, width: 520, height: 16)
        canvas.addSubview(navTag)

        let header = NSTextField(labelWithString: "H A L O  3")
        header.font = NSFont.systemFont(ofSize: 38, weight: .black)
        header.textColor = .white
        header.frame = NSRect(x: 34, y: 344, width: 460, height: 46)
        canvas.addSubview(header)

        let sub = NSTextField(labelWithString: "FINISH THE FIGHT • APPLE SILICON NATIVE ENGINE")
        sub.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .semibold)
        sub.textColor = NSColor(calibratedRed: 0.55, green: 0.85, blue: 1.0, alpha: 0.85)
        sub.frame = NSRect(x: 36, y: 322, width: 460, height: 18)
        canvas.addSubview(sub)

        let divider = NSBox(frame: NSRect(x: 36, y: 310, width: 568, height: 1))
        divider.boxType = .custom
        divider.borderColor = NSColor.systemCyan.withAlphaComponent(0.35)
        canvas.addSubview(divider)

        let card = NSBox()
        card.boxType = .custom
        card.fillColor = NSColor(calibratedRed: 0.03, green: 0.09, blue: 0.18, alpha: 0.78)
        card.borderColor = NSColor.systemCyan.withAlphaComponent(0.45)
        card.borderWidth = 1.2
        card.cornerRadius = 6
        card.frame = NSRect(x: 36, y: 190, width: 568, height: 106)
        canvas.addSubview(card)

        titleLabel = NSTextField(labelWithString: "INITIALIZING DATA STREAM...")
        titleLabel.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 16, y: 68, width: 375, height: 20)
        card.addSubview(titleLabel)

        pathLabel = NSTextField(labelWithString: "")
        pathLabel.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .regular)
        pathLabel.textColor = NSColor.white.withAlphaComponent(0.65)
        pathLabel.lineBreakMode = .byTruncatingMiddle
        pathLabel.frame = NSRect(x: 16, y: 46, width: 375, height: 18)
        card.addSubview(pathLabel)

        statusLabel = NSTextField(labelWithString: "")
        statusLabel.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .semibold)
        statusLabel.textColor = NSColor.systemGreen
        statusLabel.frame = NSRect(x: 38, y: 15, width: 510, height: 18)
        card.addSubview(statusLabel)

        spinner = NSProgressIndicator(frame: NSRect(x: 16, y: 16, width: 16, height: 16))
        spinner.style = .spinning
        spinner.controlSize = .small
        spinner.isDisplayedWhenStopped = false
        card.addSubview(spinner)

        selectBtn = NSButton(title: "LOAD ISO / DISC", target: self, action: #selector(pickDisc))
        selectBtn.bezelStyle = .rounded
        selectBtn.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .bold)
        selectBtn.frame = NSRect(x: 404, y: 54, width: 148, height: 32)
        card.addSubview(selectBtn)

        for (i, text) in ["// RESOLUTION", "// FRAME RATE", "// VIEWPORT"].enumerated() {
            let lbl = NSTextField(labelWithString: text)
            lbl.font = NSFont.monospacedSystemFont(ofSize: 10, weight: .bold)
            lbl.textColor = NSColor.systemCyan.withAlphaComponent(0.85)
            lbl.frame = NSRect(x: 36 + i * 195, y: 152, width: 175, height: 16)
            canvas.addSubview(lbl)
        }

        resPopup = NSPopUpButton(frame: NSRect(x: 36, y: 118, width: 178, height: 28), pullsDown: false)
        resPopup.addItems(withTitles: ["1280x720", "1920x1080", "2560x1440", "3840x2160"])
        resPopup.selectItem(withTitle: "1920x1080")
        canvas.addSubview(resPopup)

        fpsPopup = NSPopUpButton(frame: NSRect(x: 231, y: 118, width: 178, height: 28), pullsDown: false)
        fpsPopup.addItems(withTitles: ["60 FPS", "120 FPS", "144 FPS", "240 FPS", "Uncapped"])
        fpsPopup.selectItem(withTitle: "120 FPS")
        canvas.addSubview(fpsPopup)

        modePopup = NSPopUpButton(frame: NSRect(x: 426, y: 118, width: 178, height: 28), pullsDown: false)
        modePopup.addItems(withTitles: ["Windowed", "Borderless", "Fullscreen"])
        modePopup.selectItem(withTitle: "Windowed")
        canvas.addSubview(modePopup)

        let folderBtn = NSButton(title: "DATA & SAVES", target: self, action: #selector(openSaves))
        folderBtn.bezelStyle = .rounded
        folderBtn.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .bold)
        folderBtn.frame = NSRect(x: 36, y: 38, width: 220, height: 44)
        canvas.addSubview(folderBtn)

        playBtn = NSButton(title: "▶  ENGAGE // PLAY HALO 3", target: self, action: #selector(launchGame))
        playBtn.bezelStyle = .rounded
        playBtn.bezelColor = NSColor.systemCyan
        playBtn.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .black)
        playBtn.keyEquivalent = "\r"
        playBtn.frame = NSRect(x: 272, y: 38, width: 332, height: 44)
        canvas.addSubview(playBtn)

        checkSetup()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func engineBinPath() -> String {
        let appSup = FileManager.default.homeDirectoryForCurrentUser.path + "/Library/Application Support/Halo3/halo3-bin"
        if FileManager.default.fileExists(atPath: appSup) { return appSup }
        if let macosDir = Bundle.main.executableURL?.deletingLastPathComponent().path {
            let bundled = macosDir + "/halo3-bin"
            if FileManager.default.fileExists(atPath: bundled) { return bundled }
        }
        return appSup
    }

    func sourceRepoPath() -> String {
        if let res = Bundle.main.resourcePath {
            let bundledSrc = res + "/halo3-src"
            if FileManager.default.fileExists(atPath: bundledSrc + "/port/build/CMakeLists.txt") {
                let linkPath = "/tmp/halo3-src"
                try? FileManager.default.removeItem(atPath: linkPath)
                try? FileManager.default.createSymbolicLink(atPath: linkPath, withDestinationPath: bundledSrc)
                return linkPath
            }
        }
        return FileManager.default.homeDirectoryForCurrentUser.path + "/halo-3"
    }

    func checkSetup() {
        let dir = FileManager.default.homeDirectoryForCurrentUser.path + "/halo3-disc"
        let fm = FileManager.default
        let ok = fm.fileExists(atPath: dir + "/maps/mainmenu.map")
            && fm.fileExists(atPath: dir + "/halo3_shaders_xenos.pack")
            && fm.fileExists(atPath: dir + "/halo3_shaders_metal.archive")
            && fm.fileExists(atPath: engineBinPath())
        if ok {
            discPath = dir
            titleLabel.stringValue = "STATUS: ENGINE & METAL SHADERS ONLINE"
            pathLabel.stringValue = dir
            statusLabel.stringValue = "● READY — Xenos ABI 5 & Metal 3.0 Pipeline Verified"
            statusLabel.textColor = .systemGreen
            playBtn.isEnabled = true
        } else {
            titleLabel.stringValue = "STATUS: FIRST-TIME SETUP REQUIRED"
            pathLabel.stringValue = "Select halo3.iso to extract disc & compile native engine"
            statusLabel.stringValue = "▲ AWAITING XBOX 360 HALO 3 ISO"
            statusLabel.textColor = .systemOrange
            playBtn.isEnabled = false
        }
    }

    @objc func pickDisc() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowedContentTypes = [UTType(filenameExtension: "iso") ?? .data, .folder]
        if panel.runModal() == .OK, let url = panel.url { processInput(url: url) }
    }

    func processInput(url: URL) {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let repo = sourceRepoPath()
        let outDir = home + "/halo3-disc"
        let appSup = home + "/Library/Application Support/Halo3"
        let buildDir = appSup + "/build-macos"
        let binOut = appSup + "/halo3-bin"
        let logFile = appSup + "/setup.log"
        let envPrefix = "export PATH=/opt/homebrew/opt/llvm/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin; "

        selectBtn.isEnabled = false
        playBtn.isEnabled = false
        spinner.startAnimation(nil)
        statusLabel.textColor = .systemCyan

        DispatchQueue.global(qos: .userInitiated).async {
            try? FileManager.default.createDirectory(atPath: appSup, withIntermediateDirectories: true)
            try? "".write(toFile: logFile, atomically: true, encoding: .utf8)

            func fail(_ step: String) {
                DispatchQueue.main.async {
                    self.spinner.stopAnimation(nil)
                    self.selectBtn.isEnabled = true
                    self.statusLabel.textColor = .systemRed
                    self.statusLabel.stringValue = "✖ FAILED AT " + step + " (see setup.log)"
                }
            }

            self.setStatus("1/5 VERIFYING HOMEBREW & COMPILERS...")
            let brewCheck = self.runShell(envPrefix + "command -v brew >/dev/null 2>&1 || exit 1; brew install llvm lld cmake ninja odin spirv-cross openssl@3 >> \"\(logFile)\" 2>&1; python3 -m pip install --break-system-packages pillow fonttools >> \"\(logFile)\" 2>&1 || true")
            if brewCheck != 0 {
                fail("STEP 1: INSTALL HOMEBREW FIRST (brew.sh)")
                return
            }

            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                self.setStatus("2/5 COPYING EXTRACTED DISC FOLDER...")
                if url.path != outDir {
                    try? FileManager.default.removeItem(atPath: outDir)
                    do {
                        try FileManager.default.copyItem(atPath: url.path, toPath: outDir)
                    } catch {
                        fail("STEP 2: COPY DISC FOLDER")
                        return
                    }
                }
            } else {
                self.setStatus("2/5 EXTRACTING XBOX 360 ISO (~20s)...")
                try? FileManager.default.removeItem(atPath: outDir)
                let rc = self.runShell(envPrefix + "odin build \"\(repo)/port/tools/xiso\" -o:speed -out:/tmp/h3_xiso >> \"\(logFile)\" 2>&1 && /tmp/h3_xiso extract \"\(url.path)\" \"\(outDir)\" >> \"\(logFile)\" 2>&1")
                if rc != 0 || !FileManager.default.fileExists(atPath: outDir + "/default.xex") {
                    fail("STEP 2: ISO EXTRACTION")
                    return
                }
            }

            self.setStatus("3/5 DECRYPTING DEFAULT.XEX -> DEFAULT.PE...")
            let peRc = self.runShell(envPrefix + "odin build \"\(repo)/port/tools/xex2pe\" -o:speed -out:/tmp/h3_xex2pe >> \"\(logFile)\" 2>&1 && /tmp/h3_xex2pe \"\(outDir)/default.xex\" \"\(outDir)/default.pe\" >> \"\(logFile)\" 2>&1")
            if peRc != 0 || !FileManager.default.fileExists(atPath: outDir + "/default.pe") {
                fail("STEP 3: XEX DECRYPTION")
                return
            }

            self.setStatus("4/5 TRANSLATING XENOS SHADERS TO METAL 3.0...")
            let shRc = self.runShell(envPrefix + "odin build \"\(repo)/port/tools/shaderpack\" -o:speed -out:/tmp/h3_shaderpack >> \"\(logFile)\" 2>&1 && /tmp/h3_shaderpack --xenos --xenos-abi 5 --all --executable \"\(outDir)/default.pe\" --maps-dir \"\(outDir)/maps\" --out \"\(outDir)/halo3_shaders_xenos.pack\" >> \"\(logFile)\" 2>&1 && rm -rf \"\(outDir)/halo3_shaders_metal.archive\" && python3 \"\(repo)/port/tools/metal/shaders.py\" --pack \"\(outDir)/halo3_shaders_xenos.pack\" --msl-archive \"\(outDir)/halo3_shaders_metal.archive\" >> \"\(logFile)\" 2>&1")
            if shRc != 0 || !FileManager.default.fileExists(atPath: outDir + "/halo3_shaders_metal.archive") {
                fail("STEP 4: METAL SHADER GENERATION")
                return
            }

            if !FileManager.default.fileExists(atPath: binOut) {
                self.setStatus("5/5 COMPILING NATIVE APPLE SILICON ENGINE (2-4 MIN)...")
                let buildRc = self.runShell(envPrefix + "cmake -S \"\(repo)/port/build\" -B \"\(buildDir)\" -G Ninja --toolchain \"\(repo)/port/build/toolchains/aarch64-apple-darwin.cmake\" -DCMAKE_BUILD_TYPE=Release -DHALO3_RETAIL_PE=\"\(outDir)/default.pe\" >> \"\(logFile)\" 2>&1 && ninja -C \"\(buildDir)\" halo3 >> \"\(logFile)\" 2>&1 && cp \"\(buildDir)/halo3\" \"\(binOut)\" && chmod +x \"\(binOut)\"")
                if buildRc != 0 || !FileManager.default.fileExists(atPath: binOut) {
                    fail("STEP 5: ENGINE COMPILATION")
                    return
                }
            }

            DispatchQueue.main.async {
                self.spinner.stopAnimation(nil)
                self.selectBtn.isEnabled = true
                self.checkSetup()
            }
        }
    }

    func setStatus(_ msg: String) { DispatchQueue.main.async { self.statusLabel.stringValue = msg } }

    func runShell(_ cmd: String) -> Int32 {
        let task = Process()
        task.launchPath = "/bin/bash"
        task.arguments = ["-c", cmd]
        task.launch()
        task.waitUntilExit()
        return task.terminationStatus
    }

    @objc func openSaves() {
        let appSup = FileManager.default.homeDirectoryForCurrentUser.path + "/Library/Application Support/Halo3"
        try? FileManager.default.createDirectory(atPath: appSup, withIntermediateDirectories: true)
        NSWorkspace.shared.open(URL(fileURLWithPath: appSup))
    }

    @objc func launchGame() {
        let appSup = FileManager.default.homeDirectoryForCurrentUser.path + "/Library/Application Support/Halo3"
        try? FileManager.default.createDirectory(atPath: appSup, withIntermediateDirectories: true)
        let iniPath = appSup + "/halo3.ini"
        let res = resPopup.titleOfSelectedItem ?? "1920x1080"
        let fpsTitle = fpsPopup.titleOfSelectedItem ?? "120 FPS"
        let fps = fpsTitle == "Uncapped" ? "0" : fpsTitle.replacingOccurrences(of: " FPS", with: "")
        let mode = (modePopup.titleOfSelectedItem ?? "Windowed").lowercased()
        var content = (try? String(contentsOfFile: iniPath, encoding: .utf8)) ?? ""
        for (k, v) in [("resolution", res), ("fps_limit", fps), ("window_mode", mode)] {
            if !content.contains("[display]") {
                content += "\n[display]\n" + k + " = " + v + "\n"
            } else if let r = content.range(of: "(?m)^\\s*" + k + "\\s*=.*$", options: .regularExpression) {
                content.replaceSubrange(r, with: k + " = \(v)")
            } else if let s = content.range(of: "[display]") {
                content.insert(contentsOf: "\n" + k + " = \(v)", at: s.upperBound)
            }
        }
        try? content.write(toFile: iniPath, atomically: true, encoding: .utf8)

        let task = Process()
        task.executableURL = URL(fileURLWithPath: engineBinPath())
        var env = ProcessInfo.processInfo.environment
        env["HALO3_DATA"] = appSup
        env["HALO3_DISC"] = discPath
        env["HALO3_SHADER_PACK"] = discPath + "/halo3_shaders_xenos.pack"
        env["HALO3_METAL_MSL_ARCHIVE"] = discPath + "/halo3_shaders_metal.archive"
        if FileManager.default.fileExists(atPath: "/opt/homebrew/etc/openssl@3/cert.pem") { env["SSL_CERT_FILE"] = "/opt/homebrew/etc/openssl@3/cert.pem" }
        task.environment = env
        try? task.run()
        NSApplication.shared.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = LauncherController()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
