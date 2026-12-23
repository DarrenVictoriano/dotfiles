import AppKit

let domain = "com.superlogical.rex"
let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../rex/.config/rex").standardizedFileURL
let settingsFile = directory.appendingPathComponent("settings.json")
let themesFile = directory.appendingPathComponent("themes.json")
let shortcutsFile = directory.appendingPathComponent("shortcuts.json")
let appShortcuts = URL.applicationSupportDirectory
    .appendingPathComponent("\(domain)/Shortcuts/shortcuts.json")
let themesKey = "Workspace.customThemes"

// Keep local state and one-time migrations out of the shared UI preferences.
func isPortable(_ key: String) -> Bool {
    switch key {
    case "Workspace.lastFocusedSession", "Workspace.launchKeyboardLayoutID",
         "Workspace.activityGroupingResetToPriority":
        return false
    default:
        return key.hasPrefix("Workspace.")
    }
}

func fail(_ message: String) -> Never {
    fputs("Error: \(message)\n", stderr)
    exit(1)
}

func prettyJSON(_ value: Any) throws -> Data {
    try JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) + Data([10])
}

// Keep Rex's entire shortcut layer, including removals and migration metadata.
func shortcuts(at url: URL) throws -> Data? {
    let data: Data
    do {
        data = try Data(contentsOf: url)
    } catch CocoaError.fileReadNoSuchFile {
        return nil
    }
    guard let document = try JSONSerialization.jsonObject(with: data) as? [String: Any],
          document["version"] as? Int == 1,
          let layer = document["layer"] as? [String: Any], layer["name"] as? String == "settings" else {
        fail("Unrecognized Rex shortcuts in \(url.path)")
    }
    return data
}

// Rex stores its imported themes together as a JSON array inside plist data.
func themes(_ value: Any) throws -> [[String: Any]] {
    guard let data = value as? Data,
          let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
          Set(rows.compactMap { $0["id"] as? String }).count == rows.count else {
        fail("Unrecognized Rex theme format. No settings changed.")
    }
    return rows
}

do {
    let current = UserDefaults.standard.persistentDomain(forName: domain) ?? [:]
    switch CommandLine.arguments.last {
    case "backup":
        var settings = current.filter { isPortable($0.key) }
        guard !settings.isEmpty else { fail("No portable Rex settings found. Backup unchanged.") }
        let imported = try settings.removeValue(forKey: themesKey).map(themes) ?? []
        guard JSONSerialization.isValidJSONObject(settings) else {
            fail("Rex settings contain a value that cannot be saved as JSON. Backup unchanged.")
        }
        let settingsData = try prettyJSON(settings)
        let themesData = try prettyJSON(imported)
        let shortcutData = try shortcuts(at: appShortcuts)
        try themesData.write(to: themesFile, options: .atomic)
        try settingsData.write(to: settingsFile, options: .atomic)
        if let shortcutData {
            try shortcutData.write(to: shortcutsFile, options: .atomic)
            print("Saved GUI shortcuts.")
        } else {
            print("No GUI shortcuts file found. Shortcut backup unchanged.")
        }
        print("Saved \(settings.count) settings and \(imported.count) custom theme(s) to \(directory.path)")

    case "restore":
        guard NSRunningApplication.runningApplications(withBundleIdentifier: domain).isEmpty else {
            fail("Quit Rex and run rex-restore from another terminal.")
        }
        let data = try Data(contentsOf: settingsFile)
        guard var settings = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              settings[themesKey] == nil, settings.keys.allSatisfy(isPortable),
              PropertyListSerialization.propertyList(settings, isValidFor: .binary) else {
            fail("Invalid or unsupported Rex settings in \(settingsFile.path)")
        }
        let imported = try themes(Data(contentsOf: themesFile))
        guard !settings.isEmpty || !imported.isEmpty else { fail("Empty Rex backup.") }
        if !imported.isEmpty {
            let ids = Set(imported.compactMap { $0["id"] as? String })
            let existing = try current[themesKey].map(themes) ?? []
            let local = existing.filter { !ids.contains($0["id"] as! String) }
            settings[themesKey] = try JSONSerialization.data(withJSONObject: imported + local, options: .sortedKeys)
        }
        if let shortcutData = try shortcuts(at: shortcutsFile) {
            try FileManager.default.createDirectory(at: appShortcuts.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            try shortcutData.write(to: appShortcuts, options: .atomic)
            print("Restored GUI shortcuts.")
        }
        CFPreferencesSetMultiple(settings as CFDictionary, nil, domain as CFString,
                                 kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        guard CFPreferencesAppSynchronize(domain as CFString) else { fail("Could not save Rex preferences.") }
        print("Restored \(settings.count) settings. You can now open Rex.")

    default:
        fail("Use _bin/rex-backup or _bin/rex-restore.")
    }
} catch {
    fail(error.localizedDescription)
}
